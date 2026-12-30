import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_dialog.dart';
import 'app_model.dart';
import 'connections_section.dart';

/// Edits kestrel.yaml: apps, countries and report currency.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.model, this.databasePath});

  final AppModel model;
  final String? databasePath;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  AppModel get _model => widget.model;

  late final _countries = TextEditingController(text: _model.config.countries.join(', '));
  late final _currency = TextEditingController(text: _model.config.reportCurrency);
  late final _website = TextEditingController(text: _model.config.website?.searchConsoleProperty);
  String? _error;

  @override
  void dispose() {
    _countries.dispose();
    _currency.dispose();
    _website.dispose();
    super.dispose();
  }

  Future<bool> _update(KestrelConfig Function(KestrelConfig) change) async {
    try {
      await _model.updateConfig(change);
      if (mounted) setState(() => _error = null);
      return true;
    } on Object catch (e) {
      if (mounted) setState(() => _error = describeError(e));
      return false;
    }
  }

  Future<void> _saveGeneral() async {
    final countries = {
      for (final c in _countries.text.toLowerCase().split(RegExp(r'[\s,]+')))
        if (c.isNotEmpty) c,
    }.toList();
    final currency = _currency.text.trim().toUpperCase();
    final website = _website.text.trim();
    final saved = await _update(
      (c) => c.copyWith(
        countries: countries,
        reportCurrency: currency,
        website: WebsiteConfig(
          searchConsoleProperty: website.isEmpty ? null : website,
          sitemap: c.website?.sitemap,
          draftsDir: c.website?.draftsDir,
          draftTemplate: c.website?.draftTemplate,
          postsDirs: c.website?.postsDirs ?? const [],
        ),
      ),
    );
    if (!saved || !mounted) return;
    _countries.text = _model.config.countries.join(', ');
    _currency.text = _model.config.reportCurrency;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  void _edit([AppConfig? app]) => showDialog<void>(
    context: context,
    builder: (_) => AppDialog(model: _model, app: app),
  );

  Future<void> _remove(AppConfig app) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${app.name}?'),
        content: const Text('Kestrel stops tracking it. The history already saved is kept.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed ?? false) {
      await _update(
        (c) => c.copyWith(
          apps: [
            for (final a in c.apps)
              if (a.id != app.id) a,
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: _model,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Expanded(child: Text('Apps', style: theme.textTheme.titleMedium)),
                FilledButton.icon(onPressed: _edit, icon: const Icon(Icons.add), label: const Text('Add app')),
              ],
            ),
            const SizedBox(height: 8),
            if (_model.config.apps.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('No apps yet. Add your first app, then research its keywords on the Keywords page.'),
              ),
            for (final app in _model.config.apps)
              ListTile(
                title: Text(app.name),
                subtitle: Text(
                  [
                    if (app.onAppStore) 'App Store ${app.appStoreId}',
                    if (app.onGooglePlay) 'Google Play ${app.playPackage}',
                    '${app.seeds.length} starting, ${app.track.length} tracked',
                  ].join(' · '),
                ),
                onTap: () => _edit(app),
                trailing: IconButton(
                  tooltip: 'Remove ${app.name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _remove(app),
                ),
              ),
            const Divider(height: 40),
            Text('General', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: 300,
                  child: TextField(
                    key: const Key('countries'),
                    controller: _countries,
                    decoration: const InputDecoration(
                      labelText: 'Countries',
                      helperText: 'Two-letter codes, like br, us',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: TextField(
                    key: const Key('currency'),
                    controller: _currency,
                    decoration: const InputDecoration(
                      labelText: 'Report currency',
                      helperText: 'Like BRL or USD',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 360,
                  child: TextField(
                    key: const Key('website'),
                    controller: _website,
                    decoration: const InputDecoration(
                      labelText: 'Website in Search Console, optional',
                      helperText: 'Like sc-domain:example.com or https://example.com/',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonal(onPressed: _saveGeneral, child: const Text('Save')),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ),
            const Divider(height: 40),
            ConnectionsSection(model: _model),
            const SizedBox(height: 32),
            Text(
              ['Settings: ${_model.configPath}', if (widget.databasePath case final path?) 'Data: $path'].join('\n'),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
