import 'package:material_ui/material_ui.dart';

import 'app_model.dart';
import 'connection_dialog.dart';
import 'connections.dart';

/// Every service, with whether it is connected.
class ConnectionsSection extends StatefulWidget {
  const ConnectionsSection({super.key, required this.model});

  final AppModel model;

  @override
  State<ConnectionsSection> createState() => _ConnectionsSectionState();
}

class _ConnectionsSectionState extends State<ConnectionsSection> {
  Set<String> _keys = const {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final keys = await widget.model.jobs.credentials.keys();
      if (!mounted) return;
      setState(() {
        _keys = keys;
        _error = null;
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _open(Connection connection) async {
    // The file may have been edited since.
    await _load();
    if (!mounted || _error != null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => ConnectionDialog(model: widget.model, connection: connection, savedKeys: _keys),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Connections', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (_error != null) Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        for (final c in connections)
          Builder(
            builder: (context) {
              final connected = c.requiredKeys.every(_keys.contains);
              final started = _keys.any((k) => k.startsWith('${c.service}.'));
              return ListTile(
                key: Key('connection-${c.service}'),
                leading: Icon(
                  connected
                      ? Icons.check_circle
                      : started
                      ? Icons.error_outline
                      : Icons.circle_outlined,
                  color: connected ? theme.colorScheme.primary : null,
                ),
                title: Text(c.label),
                subtitle: Text(c.purpose),
                trailing: Text(
                  connected
                      ? 'Connected'
                      : started
                      ? 'Incomplete'
                      : 'Connect',
                ),
                onTap: () => _open(c),
              );
            },
          ),
        Text(
          'Kept only on this computer, in ${widget.model.jobs.credentials.location}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
