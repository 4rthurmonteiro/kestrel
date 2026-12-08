import 'package:material_ui/material_ui.dart';

import 'app_model.dart';

/// The running job with its progress, then how it ended.
class JobBar extends StatelessWidget {
  const JobBar({super.key, required this.model});

  final AppModel model;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final job = model.job;
      final outcome = model.outcome;
      if (job == null && outcome == null) return const SizedBox.shrink();
      final colors = Theme.of(context).colorScheme;
      final failed = outcome?.failed ?? false;
      return Material(
        color: failed ? colors.errorContainer : colors.surfaceContainerHigh,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (job != null) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      job == null
                          ? outcome!.message
                          : model.cancelling
                          ? '$job: stopping...'
                          : model.progress.isEmpty
                          ? job
                          : '$job: ${model.progress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (job != null)
                    TextButton(onPressed: model.cancelling ? null : model.cancelJob, child: const Text('Cancel'))
                  else ...[
                    if (outcome!.errors.isNotEmpty || outcome.notes.isNotEmpty)
                      TextButton(
                        onPressed: () => _showDetails(context, outcome),
                        child: Text(outcome.errors.isEmpty ? 'Details' : 'Problems (${outcome.errors.length})'),
                      ),
                    IconButton(tooltip: 'Dismiss', icon: const Icon(Icons.close), onPressed: model.dismissOutcome),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  static void _showDetails(BuildContext context, JobOutcome outcome) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(outcome.errors.isEmpty ? 'Details' : 'Problems'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(child: SelectableText([...outcome.errors, ...outcome.notes].join('\n\n'))),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ),
  );
}
