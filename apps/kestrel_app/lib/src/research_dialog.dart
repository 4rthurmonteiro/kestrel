import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_model.dart';
import 'form_text.dart';

/// Asks what to research for [app], then starts it.
class ResearchDialog extends StatefulWidget {
  const ResearchDialog({super.key, required this.model, required this.app});

  final AppModel model;
  final AppConfig app;

  @override
  State<ResearchDialog> createState() => _ResearchDialogState();
}

class _ResearchDialogState extends State<ResearchDialog> {
  late final _seeds = TextEditingController(text: widget.app.seeds.join('\n'));
  late final _countries = {...widget.model.config.countries};
  late final _channels = {
    if (widget.app.onAppStore) Channel.appStore,
    if (widget.app.onGooglePlay) Channel.googlePlay,
    Channel.google,
  };
  int _limit = 20;

  @override
  void dispose() {
    _seeds.dispose();
    super.dispose();
  }

  void _start() {
    final model = widget.model;
    Navigator.pop(context);
    model.research(
      app: widget.app,
      seeds: splitKeywords(_seeds.text),
      countries: [
        for (final c in model.config.countries)
          if (_countries.contains(c)) c,
      ],
      channels: [
        for (final c in Channel.values)
          if (_channels.contains(c)) c,
      ],
      limit: _limit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ready = splitKeywords(_seeds.text).isNotEmpty && _countries.isNotEmpty && _channels.isNotEmpty;
    return AlertDialog(
      title: Text('Research keywords for ${widget.app.name}'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              TextField(
                key: const Key('research-seeds'),
                controller: _seeds,
                minLines: 3,
                maxLines: 6,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Starting keywords',
                  helperText: 'One per line',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              _chips(widget.model.config.countries, _countries, (c) => c.toUpperCase()),
              const SizedBox(height: 8),
              _chips(Channel.values, _channels, (c) => c.label),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: Text('Keywords per country and channel')),
                  DropdownButton<int>(
                    value: _limit,
                    items: [
                      for (final n in const [5, 10, 20, 50]) DropdownMenuItem(value: n, child: Text('$n')),
                    ],
                    onChanged: (v) => setState(() => _limit = v!),
                  ),
                ],
              ),
              Text('More keywords take longer, up to several minutes.', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: ready ? _start : null, child: const Text('Start')),
      ],
    );
  }

  Widget _chips<T>(List<T> all, Set<T> selected, String Function(T) label) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in all)
        FilterChip(
          label: Text(label(v)),
          selected: selected.contains(v),
          onSelected: (on) => setState(() => on ? selected.add(v) : selected.remove(v)),
        ),
    ],
  );
}
