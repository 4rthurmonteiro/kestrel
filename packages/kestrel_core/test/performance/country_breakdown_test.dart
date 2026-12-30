import 'package:drift/drift.dart' hide isNull;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const app = AppConfig(id: 'cards', name: 'Cards', model: BusinessModel.paid, appStoreId: '1', playPackage: 'a.b');
  late KestrelDatabase db;

  StoreMetricRecord metric(
    Channel channel,
    String day,
    String country, {
    int? impressions,
    int? pageViews,
    int? downloads,
    String source = '',
  }) => StoreMetricRecord(
    appId: 'cards',
    channel: channel,
    day: day,
    country: country,
    source: source,
    impressions: impressions,
    pageViews: pageViews,
    downloads: downloads,
  );

  RevenueRecord sale(String day, String country, int units) => RevenueRecord(
    appId: 'cards',
    channel: Channel.googlePlay,
    day: day,
    country: country,
    kind: RevenueKind.app,
    currency: 'USD',
    units: units,
    grossMicros: units * 1990000,
  );

  setUp(() async {
    db = KestrelDatabase.memory();
    await db.syncApps(const [app]);
    await db.saveStoreMetrics([
      metric(Channel.appStore, '2026-12-01', 'us', impressions: 300, pageViews: 5, downloads: 1),
      metric(Channel.googlePlay, '2026-12-01', 'us', pageViews: 131, downloads: 10),
      metric(Channel.googlePlay, '2026-12-02', 'id', pageViews: 189, downloads: 2),
      metric(Channel.appStore, '2026-12-02', 'br', impressions: 75, pageViews: 2),
      metric(Channel.appStore, '2026-12-02', 'pt', pageViews: 1),
      metric(Channel.googlePlay, '2026-12-02', 'zz', pageViews: 2146),
      // Traffic sources are not countries.
      metric(Channel.googlePlay, '2026-12-02', 'zz', pageViews: 999, source: 'search'),
      // Outside the period.
      metric(Channel.appStore, '2026-11-01', 'it', pageViews: 50),
    ]);
    await db.saveRevenue([sale('2026-12-01', 'us', 3), sale('2026-12-02', 'kr', 1), sale('2026-12-02', 'br', -1)]);
  });

  tearDown(() => db.close());

  test('sums both stores per country, with sales, most page views first', () async {
    final b = await CountryBreakdown.build(db, 'cards', from: '2026-12-01', to: '2026-12-07');
    expect(b.countries.map((c) => c.code), ['zz', 'id', 'us', 'br', 'pt', 'kr']);
    final us = b.countries.firstWhere((c) => c.code == 'us');
    expect((us.impressions, us.pageViews, us.downloads, us.units), (300, 136, 11, 3));
    expect(us.conversion, closeTo(11 / 136, 1e-9));
    expect((us.name, us.language), ('United States', 'English'));
    expect(b.countries.firstWhere((c) => c.code == 'br').units, -1, reason: 'a refund');
    expect(b.unknown!.pageViews, 2146, reason: 'traffic source rows are left out');
    expect(b.pageViews, 2146 + 189 + 136 + 2 + 1);
  });

  test('groups known countries by language', () async {
    final b = await CountryBreakdown.build(db, 'cards', from: '2026-12-01', to: '2026-12-07');
    final languages = b.languages;
    expect(languages.map((l) => l.language), ['Indonesian', 'English', 'Portuguese', 'Korean']);
    final portuguese = languages.firstWhere((l) => l.language == 'Portuguese');
    expect(portuguese.countries, ['br', 'pt']);
    expect((portuguese.total.pageViews, portuguese.total.units), (3, -1));
  });

  test('says which stores each country comes from, and splits by store', () async {
    final b = await CountryBreakdown.build(db, 'cards', from: '2026-12-01', to: '2026-12-07');
    expect(b.stores, {Channel.appStore, Channel.googlePlay});
    Set<Channel> stores(CountryBreakdown b, String code) => b.countries.firstWhere((c) => c.code == code).stores;
    expect(stores(b, 'us'), {Channel.appStore, Channel.googlePlay});
    expect(stores(b, 'id'), {Channel.googlePlay});
    expect(stores(b, 'br'), {Channel.appStore, Channel.googlePlay}, reason: 'page views here, a refund there');
    final us = b.countries.firstWhere((c) => c.code == 'us');
    expect(us.pageViewsByStore, {Channel.appStore: 5, Channel.googlePlay: 131});
    expect(us.storeShare(Channel.googlePlay), closeTo(131 / 136, 1e-9));
    final english = b.languages.firstWhere((l) => l.language == 'English').total;
    expect(english.pageViewsByStore[Channel.googlePlay], 131);

    final appStore = b.forStore(Channel.appStore);
    expect(appStore.countries.map((c) => c.code), ['us', 'br', 'pt']);
    final usAppStore = appStore.countries.first;
    expect((usAppStore.impressions, usAppStore.pageViews, usAppStore.downloads, usAppStore.units), (300, 5, 1, 0));
    expect(appStore.unknown, isNull);

    final play = b.forStore(Channel.googlePlay);
    expect(play.countries.map((c) => c.code), ['zz', 'id', 'us', 'kr', 'br']);
    expect(play.languages.map((l) => l.language), ['Indonesian', 'English', 'Korean', 'Portuguese']);
    expect(b.forStore(null), same(b));
  });

  test('countries without a name show their code', () {
    expect((const CountryRow(code: 'xk').name, const CountryRow(code: 'xk').language), ('XK', 'Other'));
  });
}
