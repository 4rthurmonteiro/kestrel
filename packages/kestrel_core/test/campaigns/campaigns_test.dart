import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const both = AppConfig(
    id: 'cards',
    name: 'Cards',
    model: BusinessModel.paid,
    appStoreId: '111',
    playPackage: 'com.example.cards',
  );
  const iosOnly = AppConfig(id: 'ios', name: 'iOS', model: BusinessModel.paid, appStoreId: '222');

  group('links', () {
    test('names follow the App Store campaign token rules', () {
      expect(CampaignLinks.checkName('black-friday_2026.v2'), isNull);
      expect(CampaignLinks.checkName(''), contains('1 to 40'));
      expect(CampaignLinks.checkName('x' * 41), contains('has 41'));
      expect(CampaignLinks.checkName('two words'), contains('letters, digits'));
      expect(CampaignLinks.checkName('-leading'), contains('starting with'));
    });

    test('App Store link has the provider and campaign tokens', () {
      final links = CampaignLinks.forApp(
        both,
        'launch',
        providerToken: '123456',
        source: 'newsletter',
        medium: 'email',
      );
      expect(links.appStore.toString(), 'https://apps.apple.com/app/id111?pt=123456&ct=launch&mt=8');
    });

    test('Google Play link encodes the UTM referrer once more inside the URL', () {
      final links = CampaignLinks.forApp(both, 'launch', providerToken: '123456', source: 'my news', medium: 'email');
      final url = links.googlePlay!;
      expect(url.toString(), startsWith('https://play.google.com/store/apps/details?id=com.example.cards&referrer='));
      expect(url.toString(), contains('utm_source%3Dmy%2Bnews%26utm_medium%3Demail%26utm_campaign%3Dlaunch'));
      // What Google Play hands to the app, and what Firebase reads from it.
      final referrer = Uri.splitQueryString(url.queryParameters['referrer']!);
      expect(referrer, {'utm_source': 'my news', 'utm_medium': 'email', 'utm_campaign': 'launch'});
    });

    test('without a provider token only the Google Play link is made, or it fails clearly', () {
      final links = CampaignLinks.forApp(both, 'launch', source: 's', medium: 'm');
      expect(links.appStore, isNull);
      expect(links.googlePlay, isNotNull);
      expect(
        () => CampaignLinks.forApp(iosOnly, 'launch', source: 's', medium: 'm'),
        throwsA(isA<CampaignException>().having((e) => '$e', 'message', contains('app_store_provider_token'))),
      );
      expect(() => CampaignLinks.forApp(both, 'bad name', source: 's', medium: 'm'), throwsA(isA<CampaignException>()));
    });
  });

  group('storage and report', () {
    late KestrelDatabase db;
    setUp(() async {
      db = KestrelDatabase.memory();
      await db.syncApps(const [both]);
    });
    tearDown(() => db.close());

    test('save, list, replace and delete with results', () async {
      await db.saveCampaign(appId: 'cards', name: 'launch', source: 'newsletter', medium: 'email');
      await db.saveCampaign(appId: 'cards', name: 'launch', source: 'newsletter', medium: 'email', note: 'v2');
      await db.saveCampaignResults(const [
        CampaignResultRecord(
          appId: 'cards',
          campaign: 'launch',
          channel: Channel.appStore,
          day: '2026-12-01',
          pageViews: 5,
        ),
      ]);
      // A second report fills another column of the same row.
      await db.saveCampaignResults(const [
        CampaignResultRecord(
          appId: 'cards',
          campaign: 'launch',
          channel: Channel.appStore,
          day: '2026-12-01',
          downloads: 2,
        ),
      ]);
      final campaigns = await db.storedCampaigns(appId: 'cards');
      expect(campaigns.single.note, 'v2');
      final row = await db.select(db.campaignResults).getSingle();
      expect((row.pageViews, row.downloads), (5, 2));
      expect(await db.deleteCampaign('cards', 'launch'), isTrue);
      expect(await db.select(db.campaignResults).get(), isEmpty);
      expect(await db.deleteCampaign('cards', 'launch'), isFalse);
    });

    Future<void> seed() async {
      await db.saveCampaign(appId: 'cards', name: 'launch', source: 'newsletter', medium: 'email');
      await db.saveCampaign(appId: 'cards', name: 'quiet', source: 'blog', medium: 'post');
      await db.saveStoreMetrics(const [
        StoreMetricRecord(appId: 'cards', channel: Channel.appStore, day: '2026-12-01', country: 'us', downloads: 100),
      ]);
      await db
          .into(db.revenues)
          .insert(
            RevenuesCompanion.insert(
              appId: 'cards',
              channel: Channel.appStore,
              day: '2026-12-01',
              country: 'us',
              kind: RevenueKind.app,
              currency: 'USD',
              units: const Value(100),
              grossMicros: 300000000,
              reportCurrency: const Value('BRL'),
              grossConvertedMicros: const Value(1500000000),
            ),
          );
      await db.saveCampaignResults(const [
        CampaignResultRecord(
          appId: 'cards',
          campaign: 'launch',
          channel: Channel.appStore,
          day: '2026-12-01',
          pageViews: 80,
          downloads: 8,
        ),
        CampaignResultRecord(
          appId: 'cards',
          campaign: 'launch',
          channel: Channel.googlePlay,
          day: '2026-12-01',
          downloads: 20,
          revenueMicros: 4000000,
          currency: 'USD',
        ),
        CampaignResultRecord(
          appId: 'cards',
          campaign: 'ig',
          channel: Channel.appStore,
          day: '2026-12-01',
          downloads: 3,
        ),
      ]);
    }

    test('conversion, estimated App Store revenue and GA4 revenue in the report currency', () async {
      await seed();
      final client = KestrelHttpClient(
        inner: MockClient(
          (_) async => http.Response(
            'KEY,FREQ,CURRENCY,CURRENCY_DENOM,EXR_TYPE,EXR_SUFFIX,TIME_PERIOD,OBS_VALUE\n'
            'EXR.D.BRL.EUR.SP00.A,D,BRL,EUR,SP00,A,2026-12-01,6.0\n'
            'EXR.D.USD.EUR.SP00.A,D,USD,EUR,SP00,A,2026-12-01,1.2\n',
            200,
          ),
        ),
      );
      expect(
        await CurrencyConverter(db: db, source: EcbRateSource(client)).convertStored('BRL', '2026-12-01', '2026-12-01'),
        0,
      );

      final r = await CampaignReport.build(db, both, from: '2026-12-01', to: '2026-12-07', reportCurrency: 'BRL');
      expect(r.campaigns.map((c) => c.name), ['launch', 'ig', 'quiet'], reason: 'most downloads first');
      final launch = r['launch']!;
      expect(launch['conversion']!.value, closeTo(0.1, 1e-9));
      // 1500 BRL over 100 App Store downloads, times 8.
      expect(launch['app_store_revenue']!.value, closeTo(120, 1e-9));
      expect(launch['app_store_revenue']!.type, MetricType.estimated);
      expect(launch['google_play_revenue']!.value, closeTo(20, 1e-9), reason: '4 USD at 1.2 and 6.0 per euro');
      expect(launch['google_play_revenue']!.type, MetricType.official);
      expect(launch['total_revenue']!.value, closeTo(140, 1e-9));
      expect(launch['total_revenue']!.type, MetricType.estimated);
      expect(r['ig']!.campaign, isNull);
      expect(r['quiet']!['downloads']!.value, isNull);
      expect(r.notes.first, contains('marked *'));

      final terminal = renderCampaignReport(r, ReportFormat.terminal);
      expect(terminal, contains('ig *'));
      expect(terminal, contains('~BRL 120.00'));
      expect(terminal, contains('App Store revenue: estimated'));
      expect(renderCampaignReport(r, ReportFormat.csv), contains('launch,yes,app_store_revenue,'));
      expect(renderCampaignReport(r, ReportFormat.html), contains('<td class="num"'));
      expect(renderCampaignReport(r, ReportFormat.json), contains('"saved": false'));
    });

    test('an app without campaigns says how to make one', () async {
      final r = await CampaignReport.build(db, both, from: '2026-12-01', to: '2026-12-07', reportCurrency: 'BRL');
      expect(renderCampaignReport(r, ReportFormat.terminal), contains('kestrel campaign link cards <name>'));
    });
  });
}
