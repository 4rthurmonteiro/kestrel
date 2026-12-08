import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_model.dart';
import 'form_text.dart';

/// Adds an app to the config, or edits [app].
class AppDialog extends StatefulWidget {
  const AppDialog({super.key, required this.model, this.app});

  final AppModel model;
  final AppConfig? app;

  @override
  State<AppDialog> createState() => _AppDialogState();
}

class _AppDialogState extends State<AppDialog> {
  late final _name = TextEditingController(text: widget.app?.name);
  late final _appStore = TextEditingController(text: widget.app?.appStoreId);
  late final _play = TextEditingController(text: widget.app?.playPackage);
  late final _seeds = TextEditingController(text: widget.app?.seeds.join('\n'));
  late final _track = TextEditingController(text: widget.app?.track.join('\n'));
  late BusinessModel _model = widget.app?.model ?? BusinessModel.free;
  late final _monetization = {...?widget.app?.monetization};
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _appStore, _play, _seeds, _track]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final old = widget.app;
    final name = _name.text.trim();
    final id = old?.id ?? appIdFrom(name);
    final appStoreId = appStoreIdFrom(_appStore.text);
    final playPackage = playPackageFrom(_play.text);
    if (id.isEmpty) return setState(() => _error = 'Give the app a name with letters or digits.');
    final app = AppConfig(
      id: id,
      name: name,
      model: _model,
      monetization: _model == BusinessModel.free ? _monetization : const {},
      appStoreId: appStoreId.isEmpty ? null : appStoreId,
      playPackage: playPackage.isEmpty ? null : playPackage,
      seeds: splitKeywords(_seeds.text),
      track: splitKeywords(_track.text),
      // Not on this form yet.
      appStoreSku: old?.appStoreSku,
      admobAppIds: old?.admobAppIds ?? const [],
      ga4Property: old?.ga4Property,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.model.updateConfig((c) {
        final exists = old != null && c.appById(id) != null;
        return c.copyWith(apps: exists ? [for (final a in c.apps) a.id == id ? app : a] : [...c.apps, app]);
      });
      if (mounted) Navigator.pop(context);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = describeError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.app == null ? 'Add app' : 'Edit ${widget.app!.name}'),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _field('app-name', _name, 'Name'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in BusinessModel.values)
                  ChoiceChip(
                    label: Text(m == BusinessModel.paid ? 'Paid' : 'Free'),
                    selected: _model == m,
                    onSelected: (_) => setState(() => _model = m),
                  ),
                if (_model == BusinessModel.free)
                  for (final m in Monetization.values)
                    FilterChip(
                      label: Text(m == Monetization.ads ? 'Ads' : 'Subscription'),
                      selected: _monetization.contains(m),
                      onSelected: (on) => setState(() => on ? _monetization.add(m) : _monetization.remove(m)),
                    ),
              ],
            ),
            const SizedBox(height: 8),
            _field('app-store', _appStore, 'App Store link or id', helper: 'Fill in at least one store'),
            _field('app-play', _play, 'Google Play link or package name'),
            _field('app-seeds', _seeds, 'Starting keywords for research', lines: 3, helper: 'One per line'),
            _field('app-track', _track, 'Keywords to track rankings for', lines: 3, helper: 'One per line'),
            if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _saving ? null : _save, child: const Text('Save')),
    ],
  );

  Widget _field(String key, TextEditingController controller, String label, {int lines = 1, String? helper}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: TextField(
      key: Key(key),
      controller: controller,
      minLines: lines,
      maxLines: lines == 1 ? 1 : 6,
      decoration: InputDecoration(labelText: label, helperText: helper, border: const OutlineInputBorder()),
    ),
  );
}
