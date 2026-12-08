import 'package:material_ui/material_ui.dart';

import 'app_model.dart';

/// Downloads performance data for a chosen period.
class SyncButton extends StatelessWidget {
  const SyncButton({super.key, required this.model});

  final AppModel model;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => MenuAnchor(
      menuChildren: [
        for (final days in const [7, 30, 90])
          MenuItemButton(onPressed: () => model.sync(days), child: Text('Last $days days')),
      ],
      builder: (context, menu, _) => FilledButton.icon(
        onPressed: model.job == null ? () => menu.isOpen ? menu.close() : menu.open() : null,
        icon: const Icon(Icons.sync),
        label: const Text('Sync'),
      ),
    ),
  );
}
