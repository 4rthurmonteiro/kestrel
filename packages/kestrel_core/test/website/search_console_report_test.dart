import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

const _property = 'sc-domain:example.com';

SearchQueryRecord _row(
  String day,
  String query,
  String page,
  String country,
  int impressions,
  int clicks,
  double position,
) => SearchQueryRecord(
  day: day,
  query: query,
  page: page,
  country: country,
  impressions: impressions,
  clicks: clicks,
  position: position,
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late KestrelDatabase db;
  setUp(() async {
    db = KestrelDatabase.memory();
    await SearchConsoleSync.save(db, _property, '2026-12-01', '2026-12-03', [
      _row('2026-12-01', 'card game rules', 'https://example.com/rules', 'br', 300, 2, 9),
      _row('2026-12-01', 'card game rules', 'https://example.com/', 'br', 100, 0, 15),
      _row('2026-12-02', 'card game rules', 'https://example.com/rules', 'us', 100, 1, 11),
      _row('2026-12-01', 'kestrel cards', 'https://example.com/', 'br', 120, 40, 1),
      _row('2026-12-03', 'solitaire tips', 'https://example.com/blog/solitaire', 'br', 10, 0, 22),
      _row('2026-11-01', 'old', 'https://example.com/', 'br', 999, 0, 5),
    ]);
  });
  tearDown(() => db.close());

  Future<SearchConsoleReport> build({String? country}) => SearchConsoleReport.build(
    db,
    _property,
    from: '2026-12-01',
    to: '2026-12-03',
    country: country,
    now: DateTime.utc(2026, 12, 6),
  );

  test('sums per query, weights position by impressions, finds the top page', () async {
    final report = await build();
    expect(report.queries.map((q) => q.query), ['card game rules', 'kestrel cards', 'solitaire tips']);
    final rules = report.queries.first;
    expect((rules.impressions, rules.clicks), (500, 3));
    expect(rules.position, closeTo((300 * 9 + 100 * 15 + 100 * 11) / 500, 1e-9));
    expect(rules.topPage, 'https://example.com/rules');
    expect((report.impressions, report.clicks), (630, 43));
  });

  test('content opportunities: enough impressions, CTR under half the site CTR', () async {
    final report = await build();
    // Site CTR 43 / 630 = 6.8%. Rules: 0.6%. Solitaire: no clicks, too few impressions.
    expect(report.opportunities.map((q) => q.query), ['card game rules']);
    expect(
      SearchConsoleReport.isContentOpportunity(impressions: 50, clicks: 0, siteCtr: 0),
      isTrue,
      reason: 'no clicks at all counts',
    );
    expect(SearchConsoleReport.isContentOpportunity(impressions: 49, clicks: 0, siteCtr: 0.1), isFalse);
    expect(SearchConsoleReport.isContentOpportunity(impressions: 100, clicks: 5, siteCtr: 0.08), isFalse);
  });

  test('country filter and latest day', () async {
    final us = await build(country: 'us');
    expect(us.queries.single.impressions, 100);
    expect(await SearchConsoleReport.latestDay(db, _property), '2026-12-03');
    expect(await SearchConsoleReport.latestDay(db, 'sc-domain:other.com'), isNull);
    final recent = await SearchConsoleReport.recent(db, _property, days: 2, country: 'br');
    expect((recent!.from, recent.to), ('2026-12-02', '2026-12-03'));
    expect(recent.queries.single.query, 'solitaire tips');
    expect(await SearchConsoleReport.recent(db, 'sc-domain:other.com'), isNull);
    expect(await SearchConsoleReport.properties(db), [_property]);
    expect(await SearchConsoleReport.countries(db, _property), ['br', 'us']);
  });

  test('renders every format, marks opportunities and names the source', () async {
    final report = await build();
    final terminal = renderSearchConsoleReport(report, ReportFormat.terminal);
    expect(terminal, contains('Totals: 630 impressions, 43 clicks, CTR 6.8%, 1 content opportunity'));
    expect(terminal, contains('Google Search Console (official)'));
    final line = terminal.split('\n').firstWhere((l) => l.contains('card game rules'));
    expect(line, startsWith('!'));
    expect(line, contains('/rules'));

    final csv = renderSearchConsoleReport(report, ReportFormat.csv).split('\r\n');
    expect(csv.first, 'query,impressions,clicks,ctr,position,top_page,content_opportunity');
    expect(csv[1], 'card game rules,500,3,0.0060,10.6,https://example.com/rules,yes');

    final only = renderSearchConsoleReport(report, ReportFormat.csv, onlyOpportunities: true).split('\r\n');
    expect(only, hasLength(3), reason: 'header, one row, trailing empty');

    expect(renderSearchConsoleReport(report, ReportFormat.html), contains('<tr class="opp">'));
    expect(renderSearchConsoleReport(report, ReportFormat.json), contains('"content_opportunity": true'));
  });

  test('an empty period says to sync', () async {
    final report = await SearchConsoleReport.build(db, _property, from: '2027-01-01', to: '2027-01-02');
    expect(renderSearchConsoleReport(report, ReportFormat.terminal), contains('Run kestrel sync'));
  });
}
