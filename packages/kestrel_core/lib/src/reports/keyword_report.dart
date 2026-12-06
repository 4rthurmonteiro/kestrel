import 'dart:convert';

import '../model.dart';
import '../research/keyword_research.dart';
import '../website/search_console_report.dart';

/// Output formats for keyword research.
enum ReportFormat { terminal, html, csv, json }

/// Renders a research report. Every format labels estimated values and
/// names where each number came from.
String renderKeywordReport(ResearchReport report, ReportFormat format) => switch (format) {
  ReportFormat.terminal => _terminal(report),
  ReportFormat.html => _html(report),
  ReportFormat.csv => _csv(report),
  ReportFormat.json => const JsonEncoder.withIndent('  ').convert(report.toJson()),
};

String _relevanceText(KeywordResult r) =>
    r.relevance?.name ?? (r.suggestedRelevance == null ? '' : '${r.suggestedRelevance!.name}?');

String _mark(MetricType type) => type == MetricType.estimated ? '*' : '';

// ---------------------------------------------------------------- terminal

String _terminal(ResearchReport report) {
  final out = StringBuffer();
  final request = report.request;
  out.writeln(
    'Keyword research: ${request.seeds.join(', ')}'
    '${request.app == null ? '' : ' for ${request.app!.name}'}'
    ' (${request.countries.map((c) => c.toUpperCase()).join(', ')})',
  );
  out.writeln();
  if (report.results.isEmpty) {
    out.writeln('No keywords found.');
  } else {
    final web = _hasWebsite(report);
    final volume = _hasVolume(report);
    final header = [
      'Opp',
      'Pop',
      'Diff',
      'Keyword',
      'Channel',
      'Country',
      'Relevance',
      if (web) ...['Web impr.', 'CTR', 'Pos.', ''],
      if (volume) 'Searches/mo',
      'Top result',
    ];
    final rows = [
      for (final r in report.results)
        [
          '${r.opportunity.value}',
          '${r.popularity.value}${_mark(r.popularity.type)}',
          r.difficulty == null ? '-' : '${r.difficulty!.value}${_mark(r.difficulty!.type)}',
          r.keyword,
          r.channel.label,
          r.country.toUpperCase(),
          _relevanceText(r),
          if (web) ...[
            r.search == null ? '' : '${r.search!.impressions}',
            r.search == null ? '' : formatCtr(r.search!.ctr),
            r.search == null ? '' : r.search!.position.toStringAsFixed(1),
            r.search?.contentOpportunity ?? false ? '!' : '',
          ],
          if (volume) r.searchVolume == null ? '' : '${r.searchVolume}',
          r.topResults.isEmpty ? '' : _truncate(r.topResults.first.title, 32),
        ],
    ];
    final widths = [
      for (var c = 0; c < header.length; c++)
        [header[c], ...rows.map((row) => row[c])].map((s) => s.runes.length).reduce((a, b) => a > b ? a : b),
    ];
    final numeric = {
      0,
      1,
      2,
      if (web) ...{7, 8, 9},
      if (volume) header.length - 2,
    };
    String line(List<String> cells) => [
      for (var c = 0; c < cells.length; c++)
        numeric.contains(c) ? cells[c].padLeft(widths[c]) : cells[c].padRight(widths[c]),
    ].join('  ').trimRight();
    out.writeln(line(header));
    out.writeln(line([for (final w in widths) '-' * w]));
    for (final row in rows) {
      out.writeln(line(row));
    }
  }
  out.writeln();
  out.writeln('* estimated by Kestrel. Opp = popularity × (100 − difficulty) / 100. See docs/METRICS.md.');
  final official = _officialSources(report);
  if (official.isNotEmpty) out.writeln('Pop without * is official: ${official.join('; ')}.');
  out.writeln('Relevance with ? is a suggestion. Set it with `kestrel keywords relevance set`.');
  if (_hasWebsite(report)) out.writeln(_websiteNote);
  if (report.hiddenIrrelevant > 0) {
    out.writeln('${report.hiddenIrrelevant} keyword(s) marked irrelevant are hidden.');
  }
  if (report.errors.isNotEmpty) {
    out.writeln();
    out.writeln('Skipped because of errors:');
    for (final e in report.errors) {
      out.writeln('  - $e');
    }
  }
  return out.toString();
}

bool _hasWebsite(ResearchReport report) => report.results.any((r) => r.search != null);

bool _hasVolume(ResearchReport report) => report.results.any((r) => r.searchVolume != null);

/// The official popularity sources used, without their periods.
List<String> _officialSources(ResearchReport report) => {
  for (final r in report.results)
    if (r.popularity.type == MetricType.official) r.popularity.source.split(',').first,
}.toList();

const _websiteNote =
    'Web impr., CTR and Pos.: your website in Google Search Console (official), over the research period. '
    '! marks a content opportunity: many impressions, few clicks.';

String _truncate(String s, int max) => s.runes.length <= max ? s : '${String.fromCharCodes(s.runes.take(max - 1))}…';

// --------------------------------------------------------------------- csv

const _csvHeader = [
  'keyword',
  'country',
  'channel',
  'popularity',
  'popularity_type',
  'popularity_source',
  'estimated_popularity',
  'monthly_searches',
  'difficulty',
  'difficulty_type',
  'difficulty_source',
  'opportunity',
  'relevance',
  'suggested_relevance',
  'top_result',
  'top_result_id',
  'web_impressions',
  'web_clicks',
  'web_ctr',
  'web_position',
  'web_top_page',
  'content_opportunity',
];

String _csv(ResearchReport report) {
  final out = StringBuffer()
    ..write(_csvHeader.join(','))
    ..write('\r\n');
  for (final r in report.results) {
    final top = r.topResults.isEmpty ? null : r.topResults.first;
    final cells = [
      r.keyword,
      r.country,
      r.channel.name,
      '${r.popularity.value}',
      r.popularity.type.name,
      r.popularity.source,
      r.estimate == null ? '' : '${r.estimate!.value}',
      r.searchVolume == null ? '' : '${r.searchVolume}',
      r.difficulty == null ? '' : '${r.difficulty!.value}',
      r.difficulty?.type.name ?? '',
      r.difficulty?.source ?? '',
      '${r.opportunity.value}',
      r.relevance?.name ?? '',
      r.suggestedRelevance?.name ?? '',
      top?.title ?? '',
      top?.id ?? '',
      ...switch (r.search) {
        null => const ['', '', '', '', '', ''],
        final q => [
          '${q.impressions}',
          '${q.clicks}',
          q.ctr.toStringAsFixed(4),
          q.position.toStringAsFixed(1),
          q.topPage,
          q.contentOpportunity ? 'yes' : 'no',
        ],
      },
    ];
    out
      ..write(cells.map(csvCell).join(','))
      ..write('\r\n');
  }
  return out.toString();
}

/// Quotes a cell per RFC 4180. Text that a spreadsheet would run as a
/// formula (it comes from store listings, which anyone can write) gets a
/// leading apostrophe.
String csvCell(String value) {
  var v = value;
  if (v.isNotEmpty && '=+-@\t\r'.contains(v[0])) v = "'$v";
  if (v.contains(RegExp(r'[",\r\n]'))) v = '"${v.replaceAll('"', '""')}"';
  return v;
}

// -------------------------------------------------------------------- html

String _html(ResearchReport report) {
  final e = const HtmlEscape();
  final request = report.request;
  final title = 'Keyword research: ${request.seeds.join(', ')}';
  final web = _hasWebsite(report);
  final rows = StringBuffer();
  for (final r in report.results) {
    final top = r.topResults.isEmpty ? null : r.topResults.first;
    final q = r.search;
    final webCells = !web
        ? ''
        : q == null
        ? '<td class="num muted" data-v="-1">-</td><td class="num muted" data-v="-1">-</td>'
              '<td class="num muted" data-v="-1">-</td><td></td>'
        : '<td class="num" data-v="${q.impressions}" title="${q.clicks} clicks">${q.impressions}</td>'
              '<td class="num" data-v="${q.ctr}">${formatCtr(q.ctr)}</td>'
              '<td class="num" data-v="${q.position}">${q.position.toStringAsFixed(1)}</td>'
              '<td class="opp">${q.contentOpportunity ? '!' : ''}</td>';
    String metric(int? value, MetricType? type, String? source) => value == null
        ? '<td class="num muted" data-v="-1">-</td>'
        : '<td class="num" data-v="$value" title="${e.convert('${type!.name}: $source')}">'
              '$value${type == MetricType.estimated ? '<sup>*</sup>' : ''}</td>';
    rows.writeln(
      '<tr>'
      '${metric(r.opportunity.value, r.opportunity.type, r.opportunity.source)}'
      '${metric(r.popularity.value, r.popularity.type, [r.popularity.source, if (r.searchVolume != null) '${r.searchVolume} searches a month', if (r.estimate != null) 'Kestrel estimate ${r.estimate!.value}'].join('; '))}'
      '${metric(r.difficulty?.value, r.difficulty?.type, r.difficulty?.source)}'
      '<td>${e.convert(r.keyword)}</td>'
      '<td>${e.convert(r.channel.label)}</td>'
      '<td>${e.convert(r.country.toUpperCase())}</td>'
      '<td>${e.convert(_relevanceText(r))}</td>'
      '$webCells'
      '<td>${top == null ? '' : e.convert(top.title)}</td>'
      '</tr>',
    );
  }
  final errors = report.errors.isEmpty
      ? ''
      : '<h2>Skipped because of errors</h2><ul>${report.errors.map((x) => '<li>${e.convert('$x')}</li>').join()}</ul>';
  final hidden = report.hiddenIrrelevant == 0
      ? ''
      : '<p>${report.hiddenIrrelevant} keyword(s) marked irrelevant are hidden.</p>';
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
.meta, .muted, footer { color: var(--muted); }
table { border-collapse: collapse; width: 100%; margin-top: 1rem; }
th, td { padding: .35rem .6rem; border-bottom: 1px solid var(--line); text-align: left; }
th { cursor: pointer; user-select: none; white-space: nowrap; }
th[aria-sort="ascending"]::after { content: " ▲"; }
th[aria-sort="descending"]::after { content: " ▼"; }
.num { text-align: right; font-variant-numeric: tabular-nums; }
sup { color: var(--muted); }
.opp { color: #d97706; font-weight: 700; }
footer { margin-top: 1.5rem; font-size: .9em; }
</style>
</head>
<body>
<h1>${e.convert(title)}</h1>
<p class="meta">${e.convert(request.app == null ? '' : '${request.app!.name} · ')}Countries: ${e.convert(request.countries.map((c) => c.toUpperCase()).join(', '))} · Generated ${e.convert(report.generatedAt.toUtc().toIso8601String())} by Kestrel</p>
<table id="results">
<thead><tr><th class="num" aria-sort="descending">Opportunity</th><th class="num">Popularity</th><th class="num">Difficulty</th><th>Keyword</th><th>Channel</th><th>Country</th><th>Relevance</th>${web ? '<th class="num">Web impressions</th><th class="num">CTR</th><th class="num">Position</th><th></th>' : ''}<th>Top result</th></tr></thead>
<tbody>
$rows</tbody>
</table>
$hidden$errors
<footer>
<p><sup>*</sup> Estimated by Kestrel. Hover a number to see where it came from. Opportunity = popularity × (100 − difficulty) / 100; on Google it equals popularity. Formulas: docs/METRICS.md.</p>
<p>Relevance with ? is a suggestion. Keywords you mark irrelevant are hidden.</p>
${web ? '<p>${e.convert(_websiteNote)}</p>' : ''}
</footer>
<script>
document.querySelectorAll('#results th').forEach((th, col) => th.addEventListener('click', () => {
  const body = document.querySelector('#results tbody');
  const asc = th.getAttribute('aria-sort') !== 'ascending';
  document.querySelectorAll('#results th').forEach(h => h.removeAttribute('aria-sort'));
  th.setAttribute('aria-sort', asc ? 'ascending' : 'descending');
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
