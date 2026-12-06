import 'package:drift/drift.dart' hide isNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late KestrelDatabase db;
  setUp(() => db = KestrelDatabase.memory());
  tearDown(() => db.close());

  const paid = AppConfig(
    id: 'paid',
    name: 'Paid Game',
    model: BusinessModel.paid,
    appStoreId: '1',
    playPackage: 'com.example.paid',
  );
  const free = AppConfig(
    id: 'free',
    name: 'Free Game',
    model: BusinessModel.free,
    monetization: {Monetization.ads, Monetization.subscription},
    playPackage: 'com.example.free',
    admobAppIds: ['ca-app-pub-1~2'],
    ga4Property: '123',
  );

  Future<void> revenue(
    String app,
    Channel channel,
    String country,
    RevenueKind kind,
    int units,
    int gross,
    int? proceeds,
    MetricType type,
  ) => db
      .into(db.revenues)
      .insert(
        RevenuesCompanion.insert(
          appId: app,
          channel: channel,
          day: '2026-12-01',
          country: country,
          kind: kind,
          currency: 'USD',
          units: Value(units),
          grossMicros: gross,
          proceedsMicros: Value(proceeds),
          proceedsCurrency: const Value('USD'),
          proceedsType: Value(type),
          reportCurrency: const Value('BRL'),
          grossConvertedMicros: Value(gross * 5),
          proceedsConvertedMicros: Value(proceeds == null ? null : proceeds * 5),
        ),
      );

  group('paid app', () {
    setUp(() async {
      await db.syncApps(const [paid]);
      await db.saveStoreMetrics(const [
        StoreMetricRecord(
          appId: 'paid',
          channel: Channel.appStore,
          day: '2026-12-01',
          country: 'br',
          impressions: 1000,
          pageViews: 200,
          downloads: 10,
        ),
        StoreMetricRecord(
          appId: 'paid',
          channel: Channel.appStore,
          day: '2026-12-01',
          country: 'us',
          impressions: 500,
          pageViews: 100,
          downloads: 5,
        ),
        // A per-source row must not be counted twice.
        StoreMetricRecord(
          appId: 'paid',
          channel: Channel.appStore,
          day: '2026-12-01',
          country: 'br',
          source: 'search',
          pageViews: 150,
        ),
        StoreMetricRecord(
          appId: 'paid',
          channel: Channel.googlePlay,
          day: '2026-12-01',
          country: 'br',
          pageViews: 100,
          downloads: 5,
          installs: 7,
        ),
      ]);
      await revenue('paid', Channel.appStore, 'br', RevenueKind.app, 10, 20000000, 14000000, MetricType.official);
      await revenue('paid', Channel.googlePlay, 'br', RevenueKind.app, 5, 10000000, 8500000, MetricType.estimated);
    });

    test('sums the funnel, sales and conversion', () async {
      final r = await PerformanceReport.build(db, paid, from: '2026-12-01', to: '2026-12-07', reportCurrency: 'BRL');
      expect(r.sections.map((s) => s.title), ['App Store funnel', 'Google Play funnel', 'Sales', 'Totals']);
      final appStore = r.section('App Store funnel')!;
      expect(appStore['impressions']!.value, 1500);
      expect(appStore['page_views']!.value, 300);
      expect(appStore['conversion']!.value, closeTo(0.05, 1e-9));
      expect(appStore['conversion']!.type, MetricType.derived);
      expect(r.section('Google Play funnel')!['installs']!.value, 7);

      final sales = r.section('Sales')!;
      expect(sales['units']!.value, 15);
      expect(sales['gross_revenue']!.value, 150);
      expect(sales['net_revenue']!.value, closeTo(112.5, 1e-9));
      expect(sales['net_revenue']!.type, MetricType.estimated, reason: 'Google Play fees are estimated');
      expect(sales['purchase_conversion']!.value, closeTo(15 / 400, 1e-9));
      expect(r.section('Totals')!['revenue_per_install']!.type, MetricType.estimated);
      expect(r.notes, isEmpty);
    });

    test('filters by country', () async {
      final r = await PerformanceReport.build(
        db,
        paid,
        from: '2026-12-01',
        to: '2026-12-07',
        reportCurrency: 'BRL',
        countries: {'us'},
      );
      expect(r.section('App Store funnel')!['downloads']!.value, 5);
      expect(r.section('Google Play funnel')!['downloads']!.value, isNull);
      expect(r.section('Sales')!['units']!.value, isNull);
    });

    test('leaves rows in another currency out and says so', () async {
      final r = await PerformanceReport.build(db, paid, from: '2026-12-01', to: '2026-12-07', reportCurrency: 'EUR');
      expect(r.section('Sales')!['gross_revenue']!.value, isNull);
      expect(r.notes.single, contains('2 revenue row(s) have no EUR amount'));
    });

    test('renders every format with sources and estimate marks', () async {
      final r = await PerformanceReport.build(
        db,
        paid,
        from: '2026-12-01',
        to: '2026-12-07',
        reportCurrency: 'BRL',
        now: DateTime.utc(2026, 12, 8),
      );
      final terminal = renderPerformanceReport(r, ReportFormat.terminal);
      expect(terminal, contains('Paid Game'));
      expect(terminal, contains('App Store Connect analytics'));
      expect(terminal, contains('~'));
      final csv = renderPerformanceReport(r, ReportFormat.csv);
      expect(csv.split('\r\n').first, 'section,key,label,value,unit,currency,type,source,note');
      expect(csv, contains('Sales,net_revenue,'));
      expect(csv, contains(',estimated,'));
      expect(renderPerformanceReport(r, ReportFormat.html), contains('<table'));
      expect(renderPerformanceReport(r, ReportFormat.json), contains('"type": "derived"'));
    });
  });

  group('free app', () {
    setUp(() async {
      await db.syncApps(const [free]);
      for (final (day, dau) in [('2026-12-01', 100), ('2026-12-02', 300)]) {
        await db
            .into(db.engagements)
            .insert(
              EngagementsCompanion.insert(
                appId: 'free',
                day: day,
                dau: Value(dau),
                wau: Value(dau * 3),
                mau: Value(dau * 9),
              ),
            );
      }
      await db
          .into(db.adRevenues)
          .insert(
            AdRevenuesCompanion.insert(
              appId: 'free',
              day: '2026-12-01',
              country: 'br',
              earningsMicros: 4000000,
              currency: 'USD',
              impressions: const Value(2000),
              reportCurrency: const Value('BRL'),
              earningsConvertedMicros: const Value(20000000),
            ),
          );
      await db.saveSubscriptions(const [
        SubscriptionRecord(
          appId: 'free',
          channel: Channel.googlePlay,
          day: '2026-12-01',
          country: 'br',
          activePaid: 100,
          newPaid: 4,
          newTrial: 10,
          trialConverted: 3,
          cancelled: 5,
        ),
        SubscriptionRecord(
          appId: 'free',
          channel: Channel.googlePlay,
          day: '2026-12-02',
          country: 'br',
          activePaid: 99,
        ),
      ]);
      await db
          .into(db.retentions)
          .insert(
            RetentionsCompanion.insert(
              appId: 'free',
              cohortDay: '2026-12-01',
              cohortSize: 50,
              day1: const Value(20),
              day7: const Value(10),
            ),
          );
      await revenue(
        'free',
        Channel.googlePlay,
        'br',
        RevenueKind.subscription,
        4,
        8000000,
        6800000,
        MetricType.estimated,
      );
    });

    test('reports ads, subscriptions and engagement', () async {
      final r = await PerformanceReport.build(db, free, from: '2026-12-01', to: '2026-12-07', reportCurrency: 'BRL');
      expect(r.section('Sales'), isNull, reason: 'free apps have no paid sales section');
      final ads = r.section('Ads')!;
      expect(ads['ad_revenue']!.value, 20);
      expect(ads['ecpm']!.value, closeTo(10, 1e-9));
      expect(ads['ad_arpdau']!.value, closeTo(0.05, 1e-9));

      final subs = r.section('Subscriptions')!;
      expect(subs['new_subscriptions']!.value, 4);
      expect(subs['trial_conversion']!.value, closeTo(0.3, 1e-9));
      expect(subs['trial_conversion']!.type, MetricType.estimated);
      expect(subs['active_subscriptions']!.value, 99);
      expect(subs['churn']!.value, closeTo(0.05, 1e-9));
      expect(subs['subscription_revenue']!.value, 40);

      final e = r.section('Engagement')!;
      expect(e['dau']!.value, 200);
      expect(e['mau']!.value, 2700, reason: 'the last day');
      expect(e['retention_d1']!.value, closeTo(0.4, 1e-9));
      expect(e['retention_d30']!.value, isNull, reason: 'not complete yet');
      expect(e['arpdau']!.value, closeTo(60 / 400, 1e-9));
      expect(r.section('Totals')!['total_revenue']!.value, 60);
    });

    test('daily series for charts, filtered by country except engagement', () async {
      final series = await db.dailySeries(
        free,
        from: '2026-12-01',
        to: '2026-12-07',
        reportCurrency: 'BRL',
        countries: {'us'},
      );
      final byKey = {for (final s in series) s.key: s};
      expect(byKey['ad_revenue']!.isEmpty, isTrue);
      expect(byKey['dau']!.points.map((p) => p.value), [100, 300]);
      final all = await db.dailySeries(free, from: '2026-12-01', to: '2026-12-07', reportCurrency: 'BRL');
      expect(all.firstWhere((s) => s.key == 'ad_revenue').points.single, (day: '2026-12-01', value: 20.0));
      expect(await db.storedReportCurrency(), 'BRL');
      expect(await db.performanceCountries('free'), ['br']);
      final stored = await db.storedApps();
      expect(db.appConfigOf(stored.single).model, BusinessModel.free);
    });

    test('marks estimated values when formatting', () {
      const f = Figure('x', 'X', 0.3, FigureUnit.percent, MetricType.estimated, 's');
      expect(formatFigure(f, 'BRL'), startsWith('~'));
      const none = Figure('x', 'X', null, FigureUnit.money, MetricType.official, 's');
      expect(formatFigure(none, 'BRL'), '-');
    });
  });

  group('sync job', () {
    test('one failing service does not stop the others, then converts', () async {
      await db.syncApps(const [paid]);
      final client = KestrelHttpClient(
        inner: MockClient(
          (r) async => http.Response(
            'KEY,FREQ,CURRENCY,CURRENCY_DENOM,EXR_TYPE,EXR_SUFFIX,TIME_PERIOD,OBS_VALUE\n'
            'EXR.D.BRL.EUR.SP00.A,D,BRL,EUR,SP00,A,2026-12-01,6.0\n'
            'EXR.D.USD.EUR.SP00.A,D,USD,EUR,SP00,A,2026-12-01,1.2\n',
            200,
          ),
        ),
      );
      final job = PerformanceSyncJob(
        db: db,
        syncs: ConfiguredSyncs(
          [
            _FakeSync('Broken', (db) => throw SourceException('Broken', 'no access')),
            _FakeSync('Works', (db) async {
              await db.saveRevenue(const [
                RevenueRecord(
                  appId: 'paid',
                  channel: Channel.appStore,
                  day: '2026-12-01',
                  country: 'us',
                  kind: RevenueKind.app,
                  currency: 'USD',
                  units: 1,
                  grossMicros: 1200000,
                ),
              ]);
            }),
          ],
          const [SkippedService('AdMob', 'missing admob.refresh_token')],
        ),
        converter: CurrencyConverter(db: db, source: EcbRateSource(client)),
        reportCurrency: 'BRL',
      );
      final report = await job.run(SyncWindow(apps: const [paid], from: '2026-12-01', to: '2026-12-01'));
      expect(report.outcomes.map((o) => (o.name, o.ok)), [('Broken', false), ('Works', true)]);
      expect(report.allFailed, isFalse);
      expect(report.skipped.single.service, 'AdMob');
      expect(report.unconverted, 0);
      final row = await db.select(db.revenues).getSingle();
      expect(row.grossConvertedMicros, 6000000);
    });

    test('with no service to run, nothing is fetched to convert', () async {
      final client = KestrelHttpClient(inner: MockClient((r) async => fail('asked ${r.url}')));
      final report = await PerformanceSyncJob(
        db: db,
        syncs: ConfiguredSyncs(const [], const [SkippedService('AdMob', 'missing admob.refresh_token')]),
        converter: CurrencyConverter(db: db, source: EcbRateSource(client)),
        reportCurrency: 'BRL',
      ).run(const SyncWindow(apps: [], from: '2026-12-01', to: '2026-12-01'));
      expect(report.outcomes, isEmpty);
      expect(report.skipped, hasLength(1));
    });

    test('normalizes bucket names', () {
      expect(ConfiguredSyncs.bucketName('gs://pubsite_prod_rev_1/'), 'pubsite_prod_rev_1');
      expect(ConfiguredSyncs.bucketName(' pubsite_prod_rev_1 '), 'pubsite_prod_rev_1');
    });
  });
}

class _FakeSync implements PerformanceSync {
  _FakeSync(this.name, this.body);

  @override
  final String name;
  final Future<void> Function(KestrelDatabase) body;

  @override
  Future<SyncResult> run(KestrelDatabase db, SyncWindow window, {void Function(String)? onProgress}) async {
    await body(db);
    return SyncResult(name, rows: 1);
  }
}
