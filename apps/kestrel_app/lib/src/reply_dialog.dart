import 'package:flutter/services.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_model.dart';

/// Writes and sends the developer's reply to [review]. Without a reply yet,
/// it opens with a draft from Apple Intelligence to review and edit.
class ReplyDialog extends StatefulWidget {
  const ReplyDialog({super.key, required this.model, required this.app, required this.review});

  final AppModel model;

  /// The reviewed app, with its description for the draft.
  final AppConfig app;
  final ReviewRow review;

  @override
  State<ReplyDialog> createState() => _ReplyDialogState();
}

class _ReplyDialogState extends State<ReplyDialog> {
  late final _text = TextEditingController(text: widget.review.reply);
  bool _drafting = false;
  bool _sending = false;

  /// Why there is no draft, when Apple Intelligence cannot help.
  String? _unavailable;
  String? _error;

  int get _limit => ReviewReplies.limitFor(widget.review.channel);

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    _checkDrafter();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _checkDrafter() async {
    final reason = await widget.model.replyDrafter.unavailableReason();
    if (!mounted) return;
    setState(() => _unavailable = reason);
    if (reason == null && _text.text.trim().isEmpty) await _draft();
  }

  Future<void> _draft() async {
    setState(() {
      _drafting = true;
      _error = null;
    });
    try {
      final draft = await widget.model.replyDrafter.draft(ReviewReplies.draftPrompt(widget.app, widget.review));
      if (mounted) _text.text = draft;
    } on Object catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
    if (mounted) setState(() => _drafting = false);
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.model.replyToReview(widget.review, _text.text);
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = describeError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final r = widget.review;
    final length = _text.text.trim().length;
    final canSend = !_sending && !_drafting && length > 0 && length <= _limit;
    final about = widget.app.about ?? '';
    return AlertDialog(
      title: Text(r.reply == null ? 'Reply to a review' : 'Edit your reply'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  '${r.rating} of 5 stars',
                  r.channel.label,
                  if (r.country case final c?) c.toUpperCase(),
                  if (r.language case final l?) 'in $l',
                  r.day,
                ].join(' · '),
                style: muted,
              ),
              if (r.title case final t? when t.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(t, style: theme.textTheme.titleSmall),
              ],
              if (r.body case final b? when b.isNotEmpty) ...[const SizedBox(height: 4), Text(b)],
              const SizedBox(height: 16),
              TextField(
                key: const Key('reply-text'),
                controller: _text,
                enabled: !_drafting && !_sending,
                minLines: 4,
                maxLines: 10,
                maxLength: _limit,
                maxLengthEnforcement: MaxLengthEnforcement.none,
                decoration: InputDecoration(
                  labelText: 'Your reply',
                  hintText: _drafting ? 'Apple Intelligence is writing a draft…' : null,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_drafting) const LinearProgressIndicator(),
              if (_unavailable case final reason?)
                Text(reason, style: muted)
              else if (about.isEmpty)
                Text(
                  'Drafts are better when Kestrel knows the app: open the app in Settings and fill in About.',
                  style: muted,
                ),
              if (_error case final e?) ...[
                const SizedBox(height: 8),
                Text(e, style: TextStyle(color: theme.colorScheme.error)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (_unavailable == null)
          TextButton.icon(
            key: const Key('reply-draft'),
            onPressed: _drafting || _sending ? null : _draft,
            icon: const Icon(Icons.auto_awesome),
            label: Text(_text.text.trim().isEmpty ? 'Draft' : 'New draft'),
          ),
        TextButton(onPressed: _sending ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(
          key: const Key('reply-send'),
          onPressed: canSend ? _send : null,
          child: Text(_sending ? 'Sending…' : 'Send to ${r.channel.label}'),
        ),
      ],
    );
  }
}
