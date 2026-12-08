import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_model.dart';
import 'connections.dart';

/// Opens [url] in the browser. No shell is involved.
Future<void> openInBrowser(Uri url) async {
  final (command, arguments) = Platform.isMacOS
      ? ('open', ['$url'])
      : Platform.isWindows
      ? ('rundll32', ['url.dll,FileProtocolHandler', '$url'])
      : ('xdg-open', ['$url']);
  final result = await Process.run(command, arguments);
  if (result.exitCode != 0) throw AuthException('Could not open the browser.');
}

/// Saves the credentials of one service, and signs in when it needs to.
///
/// Values already saved are never shown, only replaced.
class ConnectionDialog extends StatefulWidget {
  const ConnectionDialog({super.key, required this.model, required this.connection, required this.savedKeys});

  final AppModel model;
  final Connection connection;

  /// The credential keys that have a value.
  final Set<String> savedKeys;

  @override
  State<ConnectionDialog> createState() => _ConnectionDialogState();
}

class _ConnectionDialogState extends State<ConnectionDialog> {
  Connection get _connection => widget.connection;

  late final _controllers = {for (final f in _connection.fields) f: TextEditingController()};
  late final _saved = {...widget.savedKeys};
  final _cancelled = Completer<void>();
  String? _error;
  bool _busy = false;
  bool _waiting = false;

  bool get _signedIn => _saved.contains('${_connection.service}.refresh_token');

  @override
  void dispose() {
    if (!_cancelled.isCompleted) _cancelled.complete();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _choose(ConnectionField field) async {
    final extension = field.file!;
    final file = await openFile(
      acceptedTypeGroups: [
        if (extension.isNotEmpty) XTypeGroup(label: extension, extensions: [extension]),
      ],
    );
    if (file != null && mounted) setState(() => _controllers[field]!.text = file.path);
  }

  Future<void> _save({required bool signIn}) async {
    final missing = [
      for (final f in _connection.fields)
        if (!f.optional && _controllers[f]!.text.trim().isEmpty && !_saved.contains(_connection.keyOf(f))) f.label,
    ];
    if (missing.isNotEmpty) return setState(() => _error = 'Fill in: ${missing.join(', ')}.');
    for (final f in _connection.fields.where((f) => f.file != null)) {
      final path = _controllers[f]!.text.trim();
      if (path.isNotEmpty && !File(expandHome(path)).existsSync()) {
        return setState(() => _error = 'There is no file at $path.');
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final store = widget.model.jobs.credentials;
    try {
      for (final MapEntry(key: field, value: controller) in _controllers.entries) {
        final value = controller.text.trim();
        if (value.isEmpty) continue;
        await store.write(_connection.keyOf(field), Secret(value));
        _saved.add(_connection.keyOf(field));
      }
      if (signIn) {
        if (mounted) setState(() => _waiting = true);
        await _connection.signIn!.run(
          store,
          widget.model.jobs.client,
          onUrl: openInBrowser,
          cancelled: _cancelled.future,
        );
      }
      if (mounted) Navigator.pop(context);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _waiting = false;
        _error = '$e';
      });
    }
  }

  Future<void> _disconnect() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Disconnect ${_connection.label}?'),
        content: const Text('Its credentials are deleted from this computer. Data already synced is kept.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Disconnect')),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    try {
      final store = widget.model.jobs.credentials;
      for (final key in await store.keys()) {
        if (key.startsWith('${_connection.service}.')) await store.delete(key);
      }
      if (mounted) Navigator.pop(context);
    } on Object catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final signIn = _connection.signIn != null;
    return AlertDialog(
      title: Text(_connection.label),
      content: SizedBox(
        width: 560,
        child: SelectionArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, step) in _connection.steps.indexed) _step(i + 1, step),
                Text('Official guides', style: theme.textTheme.titleSmall),
                Wrap(children: [for (final MapEntry(:key, :value) in _connection.docs.entries) _link(key, value)]),
                const SizedBox(height: 8),
                for (final f in _connection.fields) _field(f),
                if (_waiting)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Waiting for you to allow access in the browser...'),
                  ),
                if (_error != null) Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                if (widget.savedKeys.any((k) => k.startsWith('${_connection.service}.')))
                  TextButton(onPressed: _busy ? null : _disconnect, child: const Text('Disconnect')),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        // Once signed in, other values can change without doing it again.
        if (signIn && _signedIn)
          TextButton(onPressed: _busy ? null : () => _save(signIn: true), child: const Text('Sign in again')),
        FilledButton(
          onPressed: _busy ? null : () => _save(signIn: signIn && !_signedIn),
          child: Text(signIn && !_signedIn ? 'Save and sign in with Google' : 'Save'),
        ),
      ],
    );
  }

  Widget _step(int number, SetupStep step) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 24, child: Text('$number.')),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(step.text), if (step.url case final url?) _link(step.link ?? url, url)],
          ),
        ),
      ],
    ),
  );

  Widget _link(String label, String url) => Tooltip(
    message: url,
    child: TextButton.icon(
      onPressed: () => _open(url),
      icon: const Icon(Icons.open_in_new, size: 16),
      label: Text(label),
    ),
  );

  Future<void> _open(String url) async {
    try {
      await openInBrowser(Uri.parse(url));
    } on Object catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Widget _field(ConnectionField field) {
    final saved = _saved.contains(_connection.keyOf(field));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        key: Key(_connection.keyOf(field)),
        controller: _controllers[field],
        obscureText: field.secret,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(
          labelText: field.label,
          helperText: saved
              ? 'Saved. Leave empty to keep it.'
              : field.optional
              ? 'Optional'
              : null,
          border: const OutlineInputBorder(),
          suffixIcon: field.file == null
              ? null
              : IconButton(
                  tooltip: 'Choose file',
                  icon: const Icon(Icons.folder_open),
                  onPressed: () => _choose(field),
                ),
        ),
      ),
    );
  }
}
