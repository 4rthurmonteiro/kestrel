import '../config/config.dart';
import '../storage/database.dart';

/// A GitHub issue made from a review's feedback.
abstract final class ReviewIssues {
  /// `owner/repo` from a GitHub URL, an SSH remote or `owner/repo` itself.
  /// Null when [text] names no repository.
  static String? repoFrom(String text) {
    final match = RegExp(
      r'^(?:(?:https?://)?(?:www\.)?github\.com[/:]|git@github\.com:)?([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+?)(?:\.git)?/?(?:[?#].*)?$',
    ).firstMatch(text.trim());
    return match == null ? null : '${match.group(1)}/${match.group(2)}';
  }

  /// GitHub's new issue page for [app]'s repository, filled in with
  /// [review]: the developer reviews it and submits. Null when the app has
  /// no repository.
  static Uri? newIssueUrl(AppConfig app, ReviewRow review) {
    final repo = app.githubRepo;
    if (repo == null) return null;
    final text = [review.title, review.body].whereType<String>().where((t) => t.trim().isNotEmpty).join(': ');
    final summary = text.isEmpty ? 'rating only' : _shorten(text.replaceAll(RegExp(r'\s+'), ' '), 70);
    final stars = '${'★' * review.rating}${'☆' * (5 - review.rating)}';
    final body = [
      '**$stars** · ${review.channel.label} · ${review.day}'
          '${review.country == null ? '' : ' · ${review.country!.toUpperCase()}'}'
          '${review.language == null ? '' : ' · in ${review.language}'}'
          '${review.version == null ? '' : ' · version ${review.version}'}'
          '${review.author == null ? '' : ' · ${review.author}'}',
      if (review.title case final t? when t.trim().isNotEmpty) '### ${t.trim()}',
      if (review.body case final b? when b.trim().isNotEmpty)
        b.trim().split('\n').map((l) => '> $l').join('\n')
      else
        '_The reviewer left only the rating._',
      if (review.reply case final r?) '**Our reply:** $r',
      '_From a customer review of ${app.name}, opened with Kestrel._',
    ].join('\n\n');
    return Uri.https('github.com', '/$repo/issues/new', {
      'title': '${review.rating}★ ${review.channel.label} review: $summary',
      'body': _shorten(body, 6000),
    });
  }

  static String _shorten(String s, int max) => s.length <= max ? s : '${s.substring(0, max - 1).trimRight()}…';
}
