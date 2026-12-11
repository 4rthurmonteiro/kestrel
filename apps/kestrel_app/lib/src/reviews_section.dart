import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

/// Customer reviews of an app for the period, newest first.
class ReviewsSection extends StatefulWidget {
  const ReviewsSection({super.key, required this.reviews, required this.everything, this.onReply, this.onIssue});

  /// The reviews of the period and country chosen.
  final List<ReviewRow> reviews;

  /// Every review saved, of any period and country.
  final List<ReviewRow> everything;

  /// Opens the reply to a review. No reply buttons when null.
  final void Function(ReviewRow review)? onReply;

  /// Opens a GitHub issue with a review's feedback. No issue buttons when
  /// null.
  final void Function(ReviewRow review)? onIssue;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  static const _limit = 10;

  bool _all = false;

  /// Whether reviews outside the period and country show too.
  bool _everything = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final reviews = _everything ? widget.everything : widget.reviews;
    final total = widget.everything.length;
    final average = reviews.isEmpty ? 0 : reviews.fold(0, (sum, r) => sum + r.rating) / reviews.length;
    final others = total - reviews.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reviews', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          total == 0
              ? 'No reviews yet. Press Sync to look for them.'
              : [
                  reviews.isEmpty
                      ? 'No reviews for this period and country.'
                      : '${average.toStringAsFixed(1)} stars on average in ${_count(reviews.length)}.',
                  if (others > 0) '${_count(others)} outside this period or country.',
                ].join(' '),
          style: muted,
        ),
        if (total > widget.reviews.length)
          TextButton(
            onPressed: () => setState(() => _everything = !_everything),
            child: Text(_everything ? 'Only this period and country' : 'Show reviews of any date and country'),
          ),
        for (final r in _all ? reviews : reviews.take(_limit)) _review(context, r),
        if (!_all && reviews.length > _limit)
          TextButton(onPressed: () => setState(() => _all = true), child: Text('Show all ${reviews.length}')),
      ],
    );
  }

  static String _count(int n) => n == 1 ? '1 review' : '$n reviews';

  Widget _review(BuildContext context, ReviewRow r) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final title = r.title ?? '';
    final body = r.body ?? '';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      child: Card.outlined(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    label: '${r.rating} of 5 stars',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          Icon(
                            i <= r.rating ? Icons.star : Icons.star_border,
                            size: 18,
                            color: theme.colorScheme.tertiary,
                          ),
                      ],
                    ),
                  ),
                  Text(
                    [
                      r.channel.label,
                      if (r.country case final c?) c.toUpperCase(),
                      if (r.language case final l?) 'in $l',
                      r.day,
                      ?r.author,
                      if (r.version case final v?) 'version $v',
                    ].join(' · '),
                    style: muted,
                  ),
                ],
              ),
              if (title.isNotEmpty) ...[const SizedBox(height: 8), Text(title, style: theme.textTheme.titleSmall)],
              if (body.isNotEmpty) ...[const SizedBox(height: 4), Text(body)],
              if (r.reply case final reply?) ...[
                const SizedBox(height: 8),
                Text('Your reply: $reply', style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
              ],
              if ((widget.onReply != null && ReviewReplies.canReply(r)) ||
                  (widget.onIssue != null && (title.isNotEmpty || body.isNotEmpty)))
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    spacing: 4,
                    children: [
                      if (widget.onIssue case final onIssue? when title.isNotEmpty || body.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => onIssue(r),
                          icon: const Icon(Icons.bug_report_outlined),
                          label: const Text('Open an issue'),
                        ),
                      if (widget.onReply case final onReply? when ReviewReplies.canReply(r))
                        TextButton.icon(
                          onPressed: () => onReply(r),
                          icon: Icon(r.reply == null ? Icons.reply : Icons.edit_outlined),
                          label: Text(r.reply == null ? 'Reply' : 'Edit reply'),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
