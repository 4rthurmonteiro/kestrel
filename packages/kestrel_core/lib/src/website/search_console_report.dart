import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../model.dart';
import '../reports/keyword_report.dart' show ReportFormat, csvCell;
import '../storage/database.dart';

/// How one search query did over a period, summed over pages, countries
/// and days. See docs/METRICS.md, section 6.
@immutable
class QueryPerformance {
  const QueryPerformance({
    required this.query,
    required this.impressions,
    required this.clicks,
    required this.position,
    required this.topPage,
    required this.contentOpportunity,
  });

  final String query;
  final int impressions;
  final int clicks;

  /// Impression-weighted average of Search Console's daily positions.
  final double position;

  /// The page with the most clicks, then impressions, for this query.
  final String topPage;

  /// Seen in search often, clicked rarely: a page worth writing or
  /// rewriting for this query.
  final bool contentOpportunity;

  double get ctr => impressions == 0 ? 0 : clicks / impressions;

  Map<String, Object?> toJson() => {
    'query': query,
    'impressions': impressions,
    'clicks': clicks,
    'ctr': _round(ctr, 4),
    'position': _round(position, 1),
    'top_page': topPage,
    'content_opportunity': contentOpportunity,
  };
}

double _round(double v, int digits) => double.parse(v.toStringAsFixed(digits));

/// The website's Search Console queries over a period, most impressions
/// first.
@immutable
class SearchConsoleReport {
  const SearchConsoleReport({
    required this.property,
    required this.from,
    required this.to,
    required this.country,
    required this.queries,
    required this.minImpressions,
    required this.generatedAt,
  });

  /// Queries need at least this many impressions in the period to be
  /// content opportunities.
  static const defaultMinImpressions = 50;

  final String property;
  final String from;
  final String to;

  /// Two letters, or null for every country.
  final String? country;
  final List<QueryPerformance> queries;
  final int minImpressions;
  final DateTime generatedAt;

  int get impressions => queries.fold(0, (s, q) => s + q.impressions);
  int get clicks => queries.fold(0, (s, q) => s + q.clicks);
  double get ctr => impressions == 0 ? 0 : clicks / impressions;
  Iterable<QueryPerformance> get opportunities => queries.where((q) => q.contentOpportunity);

  /// Lowercase query to its performance.
  Map<String, QueryPerformance> get byQuery => {for (final q in queries) q.query.toLowerCase(): q};

  /// The last day with Search Console data for [property], or null.
  static Future<String?> latestDay(KestrelDatabase db, String property) async {
    final max = db.searchQueries.day.max();
    final row =
        await (db.selectOnly(db.searchQueries)
              ..addColumns([max])
              ..where(db.searchQueries.property.equals(property)))
            .getSingle();
    return row.read(max);
  }

  /// Properties with stored data, sorted.
  static Future<List<String>> properties(KestrelDatabase db) async {
    final p = db.searchQueries.property;
    final rows =
        await (db.selectOnly(db.searchQueries, distinct: true)
              ..addColumns([p])
              ..orderBy([OrderingTerm.asc(p)]))
            .get();
    return [for (final r in rows) r.read(p)!];
  }

  /// Countries with stored data for [property], sorted. Unknown is left out.
  static Future<List<String>> countries(KestrelDatabase db, String property) async {
    final c = db.searchQueries.country;
    final rows =
        await (db.selectOnly(db.searchQueries, distinct: true)
              ..addColumns([c])
              ..where(db.searchQueries.property.equals(property) & c.equals('').not())
              ..orderBy([OrderingTerm.asc(c)]))
            .get();
    return [for (final r in rows) r.read(c)!];
  }

  /// The last [days] days with data in [country], or null when nothing is
  /// stored for [property]. Search Console data comes days late, so the
  /// period ends on the last stored day, not yesterday.
  static Future<SearchConsoleReport?> recent(
    KestrelDatabase db,
    String property, {
    String? country,
    int days = 28,
    DateTime? now,
  }) async {
    final last = await latestDay(db, property);
    if (last == null) return null;
    final from = dayKey(DateTime.parse(last).subtract(Duration(days: days - 1)));
    return build(db, property, from: from, to: last, country: country, now: now);
  }

  /// Sums the stored rows from [from] to [to], in [country] when set.
  static Future<SearchConsoleReport> build(
    KestrelDatabase db,
    String property, {
    required String from,
    required String to,
    String? country,
    int minImpressions = defaultMinImpressions,
    DateTime? now,
  }) async {
    final select = db.select(db.searchQueries)
      ..where((q) => q.property.equals(property) & q.day.isBetweenValues(from, to));
    if (country != null) select.where((q) => q.country.equals(country));
    final rows = await select.get();

    final byQuery = <String, List<SearchQueryRow>>{};
    for (final r in rows) {
      (byQuery[r.query] ??= []).add(r);
    }
    var siteImpressions = 0;
    var siteClicks = 0;
    for (final r in rows) {
      siteImpressions += r.impressions;
      siteClicks += r.clicks;
    }
    final siteCtr = siteImpressions == 0 ? 0.0 : siteClicks / siteImpressions;

    final queries = <QueryPerformance>[];
    for (final MapEntry(key: query, value: list) in byQuery.entries) {
      var impressions = 0;
      var clicks = 0;
      var weighted = 0.0;
      final pages = <String, (int, int)>{};
      for (final r in list) {
        impressions += r.impressions;
        clicks += r.clicks;
        weighted += r.position * r.impressions;
        final (c, i) = pages[r.page] ?? (0, 0);
        pages[r.page] = (c + r.clicks, i + r.impressions);
      }
      final topPage =
          (pages.entries.toList()..sort((a, b) {
                final byClicks = b.value.$1.compareTo(a.value.$1);
                return byClicks != 0 ? byClicks : b.value.$2.compareTo(a.value.$2);
              }))
              .first
              .key;
      queries.add(
        QueryPerformance(
          query: query,
          impressions: impressions,
          clicks: clicks,
          position: impressions == 0 ? list.first.position : weighted / impressions,
          topPage: topPage,
          contentOpportunity: isContentOpportunity(
            impressions: impressions,
            clicks: clicks,
            siteCtr: siteCtr,
            minImpressions: minImpressions,
          ),
        ),
      );
    }
    queries.sort((a, b) {
      final byImpressions = b.impressions.compareTo(a.impressions);
      return byImpressions != 0 ? byImpressions : a.query.compareTo(b.query);
    });
    return SearchConsoleReport(
      property: property,
      from: from,
      to: to,
      country: country,
      queries: queries,
      minImpressions: minImpressions,
      generatedAt: now ?? DateTime.now(),
    );
  }

  /// At least [minImpressions] impressions, and no clicks or a CTR under
  /// half the site's CTR over the same queries.
  static bool isContentOpportunity({
    required int impressions,
    required int clicks,
    required double siteCtr,
    int minImpressions = defaultMinImpressions,
  }) {
    if (impressions < minImpressions) return false;
    return clicks == 0 || clicks / impressions < siteCtr / 2;
  }

  Map<String, Object?> toJson() => {
    'property': property,
    'from': from,
    'to': to,
    'country': country,
    'generated_at': generatedAt.toUtc().toIso8601String(),
    'source': 'Google Search Console',
    'type': 'official',
    'totals': {'impressions': impressions, 'clicks': clicks, 'ctr': _round(ctr, 4)},
    'content_opportunity_rule':
        'at least $minImpressions impressions, and no clicks or a CTR under half the site CTR '
        '(${(ctr * 100).toStringAsFixed(2)}%)',
    'queries': [for (final q in queries) q.toJson()],
  };
}

/// Percent with one decimal, like `2.5%`.
String formatCtr(double ctr) => '${(ctr * 100).toStringAsFixed(1)}%';

/// Renders the website report. Rows marked `!` are content opportunities.
String renderSearchConsoleReport(SearchConsoleReport report, ReportFormat format, {bool onlyOpportunities = false}) {
  final queries = onlyOpportunities ? report.opportunities.toList() : report.queries;
  return switch (format) {
    ReportFormat.terminal => _terminal(report, queries),
    ReportFormat.csv => _csv(queries),
    ReportFormat.html => _html(report, queries),
    ReportFormat.json => const JsonEncoder.withIndent('  ').convert({
      ...report.toJson(),
      'queries': [for (final q in queries) q.toJson()],
    }),
  };
}

String _scope(SearchConsoleReport r) =>
    '${r.property}, ${r.from} to ${r.to}${r.country == null ? '' : ', ${r.country!.toUpperCase()}'}';

String _rule(SearchConsoleReport r) =>
    '! content opportunity: at least ${r.minImpressions} impressions, and no clicks or a CTR under half '
    'the site CTR (${formatCtr(r.ctr)}).';

String _terminal(SearchConsoleReport r, List<QueryPerformance> queries) {
  final out = StringBuffer()
    ..writeln('Website search: ${_scope(r)}')
    ..writeln(
      'Totals: ${r.impressions} impressions, ${r.clicks} clicks, CTR ${formatCtr(r.ctr)}, '
      '${r.opportunities.length} content opportunit${r.opportunities.length == 1 ? 'y' : 'ies'}',
    )
    ..writeln();
  if (queries.isEmpty) {
    out.writeln(
      r.queries.isEmpty ? 'No Search Console data for this period. Run kestrel sync.' : 'No queries to show.',
    );
    return out.toString();
  }
  final rows = [
    ['', 'Query', 'Impr.', 'Clicks', 'CTR', 'Pos.', 'Top page'],
    for (final q in queries)
      [
        q.contentOpportunity ? '!' : '',
        q.query,
        '${q.impressions}',
        '${q.clicks}',
        formatCtr(q.ctr),
        q.position.toStringAsFixed(1),
        _path(q.topPage),
      ],
  ];
  final widths = [
    for (var i = 0; i < rows.first.length; i++) rows.map((row) => row[i].runes.length).reduce((a, b) => a > b ? a : b),
  ];
  const numeric = {2, 3, 4, 5};
  for (final row in rows) {
    out.writeln(
      [
        for (var i = 0; i < row.length; i++)
          numeric.contains(i) ? row[i].padLeft(widths[i]) : row[i].padRight(widths[i]),
      ].join('  ').trimRight(),
    );
  }
  out
    ..writeln()
    ..writeln(_rule(r))
    ..writeln('Source: Google Search Console (official). Position is averaged over days and pages, by impressions.')
    ..writeln('Anonymized queries are not reported by Search Console, so totals read lower than its own.');
  return out.toString();
}

/// The path of a page URL, for narrow columns.
String _path(String url) {
  final uri = Uri.tryParse(url);
  return uri == null || uri.path.isEmpty ? url : uri.path;
}

String _csv(List<QueryPerformance> queries) {
  final out = StringBuffer('query,impressions,clicks,ctr,position,top_page,content_opportunity\r\n');
  for (final q in queries) {
    final cells = [
      q.query,
      '${q.impressions}',
      '${q.clicks}',
      q.ctr.toStringAsFixed(4),
      q.position.toStringAsFixed(1),
      q.topPage,
      q.contentOpportunity ? 'yes' : 'no',
    ];
    out.write('${cells.map(csvCell).join(',')}\r\n');
  }
  return out.toString();
}

String _html(SearchConsoleReport r, List<QueryPerformance> queries) {
  const e = HtmlEscape();
  final body = StringBuffer();
  for (final q in queries) {
    body.writeln(
      '<tr${q.contentOpportunity ? ' class="opp"' : ''}>'
      '<td>${q.contentOpportunity ? '!' : ''}</td>'
      '<td>${e.convert(q.query)}</td>'
      '<td class="num" data-v="${q.impressions}">${q.impressions}</td>'
      '<td class="num" data-v="${q.clicks}">${q.clicks}</td>'
      '<td class="num" data-v="${q.ctr}">${formatCtr(q.ctr)}</td>'
      '<td class="num" data-v="${q.position}">${q.position.toStringAsFixed(1)}</td>'
      '<td><a href="${e.convert(q.topPage)}">${e.convert(_path(q.topPage))}</a></td>'
      '</tr>',
    );
  }
  final title = 'Website search: ${r.property}';
  return '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${e.convert(title)}</title>
<style>
:root { color-scheme: light dark; --line: #8884; --muted: #888; }
body { font: 14px/1.5 system-ui, sans-serif; margin: 2rem; max-width: 1100px; }
h1 { font-size: 1.4rem; margin: 0 0 .25rem; }
.muted, footer { color: var(--muted); }
table { border-collapse: collapse; width: 100%; margin-top: 1rem; }
th, td { padding: .35rem .6rem; border-bottom: 1px solid var(--line); text-align: left; }
th { cursor: pointer; user-select: none; white-space: nowrap; }
.num { text-align: right; font-variant-numeric: tabular-nums; }
tr.opp td:first-child { color: #d97706; font-weight: 700; }
footer { margin-top: 1.5rem; font-size: .9em; }
</style>
</head>
<body>
<h1>${e.convert(title)}</h1>
<p class="muted">${e.convert(_scope(r))} · ${r.impressions} impressions, ${r.clicks} clicks, CTR ${formatCtr(r.ctr)} · Generated ${e.convert(r.generatedAt.toUtc().toIso8601String())} by Kestrel</p>
<table id="results">
<thead><tr><th></th><th>Query</th><th class="num">Impressions</th><th class="num">Clicks</th><th class="num">CTR</th><th class="num">Position</th><th>Top page</th></tr></thead>
<tbody>
$body</tbody>
</table>
<footer>
<p>${e.convert(_rule(r))}</p>
<p>Source: Google Search Console (official). Position is averaged over days and pages, by impressions. Anonymized queries are not reported, so totals read lower than in Search Console.</p>
</footer>
<script>
document.querySelectorAll('#results th').forEach((th, col) => th.addEventListener('click', () => {
  const body = document.querySelector('#results tbody');
  const asc = th.dataset.asc !== 'true';
  th.dataset.asc = asc;
  const key = td => td.dataset.v !== undefined ? Number(td.dataset.v) : td.textContent.toLowerCase();
  [...body.rows].sort((a, b) => {
    const x = key(a.cells[col]), y = key(b.cells[col]);
    return (x < y ? -1 : x > y ? 1 : 0) * (asc ? 1 : -1);
  }).forEach(r => body.appendChild(r));
}));
</script>
</body>
</html>
''';
}
