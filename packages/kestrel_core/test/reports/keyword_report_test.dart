import 'dart:convert';

import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

ResearchReport _report({List<ResearchError> errors = const []}) => ResearchReport(
  generatedAt: DateTime.utc(2026, 12, 6, 12),
  request: const ResearchRequest(seeds: ['card game'], countries: ['br', 'us']),
  hiddenIrrelevant: 2,
  errors: errors,
  results: const [
    KeywordResult(
      keyword: 'card game',
      country: 'br',
      channel: Channel.appStore,
      popularity: Metric(76, MetricType.estimated, 'App Store autocomplete depth'),
      difficulty: Metric(35, MetricType.estimated, 'top 10 App Store results'),
      opportunity: Metric(49, MetricType.derived, 'popularity × (100 − difficulty) / 100'),
      depth: AutocompleteDepth(depth: 3, position: 1, length: 9),
      suggestedRelevance: Relevance.core,
      topResults: [StoreApp(id: '1', title: '=HYPERLINK("http://evil") <script>alert(1)</script>, "quoted"')],
    ),
    KeywordResult(
      keyword: 'jogo de cartas',
      country: 'br',
      channel: Channel.google,
      popularity: Metric(40, MetricType.estimated, 'Google autocomplete depth'),
      difficulty: null,
      opportunity: Metric(40, MetricType.derived, 'popularity (no difficulty on this channel)'),
      depth: AutocompleteDepth(depth: 6, position: 0, length: 14),
      relevance: Relevance.related,
    ),
  ],
);

void main() {
  test('terminal: aligned table, estimate markers and legend', () {
    final text = renderKeywordReport(
      _report(
        errors: const [ResearchError(country: 'us', channel: Channel.googlePlay, message: 'HTTP 429')],
      ),
      ReportFormat.terminal,
    );
    final lines = text.split('\n');
    final header = lines.firstWhere((l) => l.contains('Opp'));
    final row = lines.firstWhere((l) => l.contains('card game') && l.contains('App Store'));
    expect(row.indexOf('card game'), header.indexOf('Keyword'));
    expect(row, contains('76*'));
    expect(row, contains('core?'));
    expect(lines.firstWhere((l) => l.contains('jogo de cartas')), contains(' - '));
    expect(text, contains('* estimated'));
    expect(text, contains('2 keyword(s) marked irrelevant are hidden'));
    expect(text, contains('Google Play US: HTTP 429'));
  });

  test('csv: one row per result, quoted, with sources and no formulas', () {
    final csv = renderKeywordReport(_report(), ReportFormat.csv);
    final lines = csv.split('\r\n');
    expect(lines.first, startsWith('keyword,country,channel,popularity,popularity_type'));
    expect(lines, hasLength(4)); // header, 2 rows, trailing empty
    expect(lines[1], startsWith('card game,br,appStore,76,estimated,App Store autocomplete depth,,,35,estimated'));
    expect(lines[1], contains('"\'=HYPERLINK(""http://evil"")'));
    expect(lines[2], contains(',,,')); // no difficulty on Google
  });

  test('json: complete and machine readable', () {
    final json = jsonDecode(renderKeywordReport(_report(), ReportFormat.json)) as Map<String, Object?>;
    final results = json['results'] as List;
    expect(results, hasLength(2));
    final first = results.first as Map;
    expect(first['popularity'], {'value': 76, 'type': 'estimated', 'source': 'App Store autocomplete depth'});
    expect(first['suggested_relevance'], 'core');
    expect((results.last as Map)['difficulty'], isNull);
    expect(json['hidden_irrelevant'], 2);
  });

  test('html: self-contained, escaped and labeled', () {
    final html = renderKeywordReport(_report(), ReportFormat.html);
    expect(html, startsWith('<!DOCTYPE html>'));
    expect(html, isNot(contains('<script>alert')));
    expect(html, contains('&lt;script&gt;alert(1)&lt;&#47;script&gt;'));
    expect(html, contains('76<sup>*</sup>'));
    expect(html, contains('title="estimated: App Store autocomplete depth"'));
    expect(html, isNot(contains('src="http'))); // no external resources
  });
}
