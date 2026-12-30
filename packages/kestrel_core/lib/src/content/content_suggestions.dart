import 'dart:convert';
import 'dart:math';

import 'package:meta/meta.dart';

import '../model.dart';
import '../reports/keyword_report.dart' show ReportFormat, csvCell;
import '../research/keyword_research.dart' show matchesAnySeed;
import '../storage/database.dart';
import '../storage/history.dart';
import '../sources/google_trends/google_trends_source.dart';
import '../website/search_console_report.dart';
import 'content_topics.dart';

/// What a suggestion asks for.
enum ContentKind {
  /// The site already ranks on page one but few people click: rewrite the
  /// page's title and description, and answer the query better.
  improvePage,

  /// A query the site barely ranks for, or a keyword it has no page for:
  /// write a dedicated post.
  newPost;

  String get label => switch (this) {
    improvePage => 'Improve page',
    newPost => 'New post',
  };

  String get key => switch (this) {
    improvePage => 'improve_page',
    newPost => 'new_post',
  };
}

/// One piece of content worth writing or rewriting, and why. See
/// docs/METRICS.md, section 7.
@immutable
class ContentSuggestion {
  const ContentSuggestion({
    required this.kind,
    required this.keyword,
    required this.country,
    required this.score,
    required this.reason,
    required this.source,
    this.page,
    this.search,
    this.popularity,
    this.variants = const [],
    this.trend,
  });

  final ContentKind kind;
  final String keyword;

  /// Two letters, or null when the data covers every country.
  final String? country;

  /// 0 to 100, higher first. Derived, see docs/METRICS.md.
  final int score;

  /// One sentence with the numbers behind the suggestion.
  final String reason;

  /// Where the numbers came from.
  final String source;

  /// The page to improve, or the page that ranks today.
  final String? page;
  final QueryPerformance? search;

  /// Kestrel's estimated Google popularity, for keyword gaps.
  final int? popularity;

  /// Other keywords the same page would answer, best score first.
  final List<String> variants;

  /// Where searches are heading, when Google Trends was asked. Shown to help
  /// choose; it does not change [score].
  final KeywordTrend? trend;

  ContentSuggestion copyWith({
    ContentKind? kind,
    String? reason,
    String? page,
    List<String>? variants,
    KeywordTrend? trend,
  }) => ContentSuggestion(
    kind: kind ?? this.kind,
    keyword: keyword,
    country: country,
    score: score,
    reason: reason ?? this.reason,
    source: source,
    page: page ?? this.page,
    search: search,
    popularity: popularity,
    variants: variants ?? this.variants,
    trend: trend ?? this.trend,
  );

  Map<String, Object?> toJson() => {
    'kind': kind.key,
    'keyword': keyword,
    'country': country,
    'score': score,
    'reason': reason,
    'source': source,
    'page': page,
    'search_console': search?.toJson(),
    'popularity': popularity,
    'variants': variants,
    if (trend != null) 'trend': trend!.toJson(),
  };
}

/// Builds content suggestions from data Kestrel already has: Search Console
/// content opportunities and Google keywords the website gets no
/// impressions for. Reads the database only.
class ContentPlanner {
  const ContentPlanner(this.db);

  final KestrelDatabase db;

  /// Google keyword gaps need at least this opportunity.
  static const minGapOpportunity = 30;

  /// Score of a Search Console opportunity: 25 points per tenfold
  /// impressions, so 10,000 impressions in 28 days score 100.
  static int searchScore(int impressions) => (25 * log(max(impressions, 1)) / ln10).round().clamp(0, 100);

  /// Suggestions for [country] (every country when null), best first.
  /// [property] is the website's Search Console property, if any.
  ///
  /// Keywords that [existing] posts already answer are not suggested as new
  /// posts: with Search Console data they become a page to improve, without
  /// it they are left out. With [group], keywords one page would answer
  /// become one suggestion, with the others as its variants.
  Future<List<ContentSuggestion>> suggest({
    String? property,
    String? country,
    int limit = 20,
    List<ExistingPost> existing = const [],
    bool group = true,
  }) async {
    final suggestions = <ContentSuggestion>[];
    final website = property == null ? null : await SearchConsoleReport.recent(db, property, country: country);
    final searched = <String>{};

    if (website != null) {
      for (final q in website.queries) {
        searched.add(q.query.toLowerCase());
        if (!q.contentOpportunity) continue;
        final onPageOne = q.position <= 10.5;
        suggestions.add(
          ContentSuggestion(
            kind: onPageOne ? ContentKind.improvePage : ContentKind.newPost,
            keyword: q.query,
            country: country,
            score: searchScore(q.impressions),
            page: q.topPage,
            search: q,
            source: 'Google Search Console, ${website.from} to ${website.to}',
            reason: onPageOne
                ? '${q.impressions} impressions at position ${q.position.toStringAsFixed(1)} but CTR '
                      '${formatCtr(q.ctr)}, under half the site CTR of ${formatCtr(website.ctr)}: '
                      'the page shows up and is not chosen.'
                : '${q.impressions} impressions at position ${q.position.toStringAsFixed(1)} with '
                      '${q.clicks} clicks: a post written for this query could reach page one.',
          ),
        );
      }
    }

    final irrelevant = await _irrelevantKeywords();
    final overview = await db.keywordOverview();
    for (final k in overview) {
      if (k.channel != Channel.google || (country != null && k.country != country)) continue;
      final opportunity = k.opportunity;
      if (opportunity == null || opportunity < minGapOpportunity) continue;
      final key = k.keyword.toLowerCase();
      if (irrelevant.contains(key) || searched.contains(key)) continue;
      suggestions.add(
        ContentSuggestion(
          kind: ContentKind.newPost,
          keyword: k.keyword,
          country: k.country,
          score: opportunity,
          popularity: k.popularity,
          source: 'Google autocomplete (estimated), ${k.snapshotDay}',
          reason: website == null
              ? 'Google popularity ~${k.popularity} (estimated) and opportunity $opportunity.'
              : 'Google popularity ~${k.popularity} (estimated) and the website has no Search Console '
                    'impressions for it in ${website.from} to ${website.to}.',
        ),
      );
    }

    // One suggestion per keyword and country: the best one.
    final best = <(String, String?), ContentSuggestion>{};
    for (final s in suggestions) {
      final key = (s.keyword.toLowerCase(), s.country);
      if ((best[key]?.score ?? -1) < s.score) best[key] = s;
    }
    final ranked = <ContentSuggestion>[];
    for (final s in best.values) {
      final post = s.kind == ContentKind.improvePage
          ? null
          : existing.where((e) => sameTopic(e.keyword, s.keyword)).firstOrNull;
      if (post == null) {
        ranked.add(s);
      } else if (s.search case final search?) {
        ranked.add(
          s.copyWith(
            kind: ContentKind.improvePage,
            reason:
                '${search.impressions} impressions at position ${search.position.toStringAsFixed(1)} with '
                '${search.clicks} clicks, and ${post.path} is already about it: improve that post.',
          ),
        );
      }
    }
    ranked.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : a.keyword.compareTo(b.keyword);
    });
    return (group ? _group(ranked) : ranked).take(limit).toList();
  }

  /// Joins each new post to the best one on the same topic and country.
  /// Pages to improve stay apart, since each is about its own page.
  static List<ContentSuggestion> _group(List<ContentSuggestion> ranked) {
    final groups = <(ContentSuggestion, List<String>)>[];
    for (final s in ranked) {
      final home = s.kind == ContentKind.improvePage
          ? null
          : groups
                .where(
                  (g) =>
                      g.$1.kind == ContentKind.newPost &&
                      g.$1.country == s.country &&
                      sameTopic(g.$1.keyword, s.keyword),
                )
                .firstOrNull;
      home == null ? groups.add((s, [])) : home.$2.add(s.keyword);
    }
    return [for (final (s, variants) in groups) variants.isEmpty ? s : s.copyWith(variants: variants)];
  }

  /// Keywords some app marked irrelevant, lowercase.
  Future<Set<String>> _irrelevantKeywords() async {
    final rows = await (db.select(
      db.keywordRelevances,
    )..where((r) => r.relevance.equalsValue(Relevance.irrelevant))).get();
    return {for (final r in rows) r.keyword.toLowerCase()};
  }

  /// Keywords and website queries that contain every word of [keyword], or
  /// that the same page would answer, most impressions first, then by name. [keyword] itself is left out.
  Future<List<String>> related(String keyword, {String? property, String? country, int limit = 8}) async {
    final found = <String, int>{};
    final website = property == null ? null : await SearchConsoleReport.recent(db, property, country: country);
    for (final q in website?.queries ?? const <QueryPerformance>[]) {
      found[q.query] = q.impressions;
    }
    for (final k in await db.keywordOverview()) {
      if (country != null && k.country != country) continue;
      found.putIfAbsent(k.keyword, () => 0);
    }
    final self = keyword.toLowerCase().trim();
    final matches =
        found.entries
            .where(
              (e) => e.key.toLowerCase() != self && (matchesAnySeed(e.key, [keyword]) || sameTopic(e.key, keyword)),
            )
            .toList()
          ..sort((a, b) {
            final byImpressions = b.value.compareTo(a.value);
            return byImpressions != 0 ? byImpressions : a.key.compareTo(b.key);
          });
    return matches.take(limit).map((e) => e.key).toList();
  }
}

/// Renders suggestions in the same formats as other reports.
String renderContentSuggestions(List<ContentSuggestion> suggestions, ReportFormat format) => switch (format) {
  ReportFormat.terminal => _terminal(suggestions),
  ReportFormat.csv => _csv(suggestions),
  ReportFormat.html => _html(suggestions),
  ReportFormat.json => const JsonEncoder.withIndent('  ').convert([for (final s in suggestions) s.toJson()]),
};

const _footer =
    'Suggestions come from your own data and are for you to judge. '
    '"kestrel content draft <keyword>" saves a draft to review; Kestrel never publishes.';

String _terminal(List<ContentSuggestion> suggestions) {
  final out = StringBuffer();
  if (suggestions.isEmpty) {
    out
      ..writeln('No content suggestions yet.')
      ..writeln(
        'They come from Search Console data (kestrel sync with a website in kestrel.yaml) and from '
        'Google keyword research (kestrel keywords research --channel google).',
      );
    return out.toString();
  }
  for (final (i, s) in suggestions.indexed) {
    out
      ..writeln(
        '${'${i + 1}'.padLeft(2)}. [${s.score}] ${s.kind.label}: ${s.keyword}'
        '${s.country == null ? '' : ' (${s.country!.toUpperCase()})'}',
      )
      ..writeln('    ${s.reason}');
    if (s.page != null) out.writeln('    Page: ${s.page}');
    if (s.variants.isNotEmpty) out.writeln('    Also answers: ${s.variants.join(', ')}');
    if (s.trend case final trend?) {
      out.writeln('    Trend: ${trend.summary} (last 13 weeks against the 13 before, Google Trends)');
      if (trend.rising.isNotEmpty) out.writeln('    Rising searches: ${trend.rising.take(5).join(', ')}');
    }
    out.writeln('    Source: ${s.source}');
  }
  out
    ..writeln()
    ..writeln('Score: 0 to 100, see docs/METRICS.md. $_footer');
  return out.toString();
}

String _csv(List<ContentSuggestion> suggestions) {
  final out = StringBuffer('score,kind,keyword,country,page,reason,source,variants,trend\r\n');
  for (final s in suggestions) {
    out.write(
      '${['${s.score}', s.kind.key, s.keyword, s.country ?? '', s.page ?? '', s.reason, s.source, s.variants.join('; '), s.trend?.summary ?? ''].map(csvCell).join(',')}\r\n',
    );
  }
  return out.toString();
}

String _html(List<ContentSuggestion> suggestions) {
  const e = HtmlEscape();
  final rows = StringBuffer();
  for (final s in suggestions) {
    rows.writeln(
      '<tr><td class="num">${s.score}</td><td>${e.convert(s.kind.label)}</td>'
      '<td>${e.convert(s.keyword)}</td><td>${e.convert(s.country?.toUpperCase() ?? '')}</td>'
      '<td>${e.convert(s.reason)}<br><small>${e.convert(s.source)}</small>'
      '${s.variants.isEmpty ? '' : '<br><small>Also answers: ${e.convert(s.variants.join(', '))}</small>'}'
      '${s.trend == null ? '' : '<br><small>Google Trends: ${e.convert(s.trend!.summary)}</small>'}</td>'
      '<td>${s.page == null ? '' : '<a href="${e.convert(s.page!)}">${e.convert(s.page!)}</a>'}</td></tr>',
    );
  }
  return '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Content suggestions</title>
<style>
:root { color-scheme: light dark; --line: #8884; --muted: #888; }
body { font: 14px/1.5 system-ui, sans-serif; margin: 2rem; max-width: 1100px; }
h1 { font-size: 1.4rem; }
table { border-collapse: collapse; width: 100%; }
th, td { padding: .35rem .6rem; border-bottom: 1px solid var(--line); text-align: left; vertical-align: top; }
.num { text-align: right; font-variant-numeric: tabular-nums; }
small, footer { color: var(--muted); }
</style>
</head>
<body>
<h1>Content suggestions</h1>
<table>
<thead><tr><th class="num">Score</th><th>Kind</th><th>Keyword</th><th>Country</th><th>Why</th><th>Page</th></tr></thead>
<tbody>
$rows</tbody>
</table>
<footer><p>${e.convert(_footer)}</p></footer>
</body>
</html>
''';
}
