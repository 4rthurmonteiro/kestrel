import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

String _fixture(String name) => File('test/fixtures/app_store_connect/$name').readAsStringSync();

class _StaticTokens implements AccessTokenProvider {
  @override
  Future<Secret> token() async => const Secret('jwt');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const byAppleId = {'111': 'cards'};

  group('report parsing', () {
    test('discovery: impressions and product page views by source, with totals', () {
      final rows = AppStoreConnectReports.parseDiscovery(_fixture('discovery.tsv'), byAppleId);
      StoreMetricRecord at(String country, String source) =>
          rows.firstWhere((r) => r.country == country && r.source == source);
      expect(at('us', 'search').impressions, 900);
      expect(at('us', 'search').pageViews, 120, reason: 'unique devices');
      expect(at('us', 'browse').impressions, 100);
      expect(at('us', '').impressions, 1000);
      expect(at('us', '').pageViews, 120, reason: 'store sheet views are not product page views');
      expect(at('br', 'web_referrer').pageViews, 20);
      expect(rows.every((r) => r.appId == 'cards'), isTrue, reason: 'other apps are ignored');
    });

    test('downloads: first-time only', () {
      final rows = AppStoreConnectReports.parseDownloads(_fixture('downloads.tsv'), byAppleId);
      expect(rows.firstWhere((r) => r.country == 'us' && r.source == '').downloads, 36);
      expect(rows.firstWhere((r) => r.country == 'br' && r.source == 'web_referrer').downloads, 4);
      expect(rows.every((r) => r.impressions == null && r.pageViews == null), isTrue);
    });

    test('sales: units, gross and proceeds per kind, refunds net out, IAP linked by SKU', () {
      final sales = _fixture('sales.tsv');
      final skus = AppStoreConnectReports.learnSkus(sales, byAppleId);
      expect(skus, {'CARDS-SKU': 'cards'});
      final rows = AppStoreConnectReports.parseSales(sales, byAppleId, skus);
      RevenueRecord at(String country, RevenueKind kind) =>
          rows.firstWhere((r) => r.country == country && r.kind == kind);
      final usApp = at('us', RevenueKind.app);
      expect(usApp.day, '2026-12-01');
      expect(usApp.units, 2, reason: '3 sold, 1 refunded, updates ignored');
      expect(usApp.grossMicros, 5980000);
      expect(usApp.proceedsMicros, 4180000);
      expect(usApp.proceedsType, MetricType.official);
      expect(at('br', RevenueKind.app).currency, 'BRL');
      expect(at('us', RevenueKind.subscription).grossMicros, 9980000);
      expect(at('us', RevenueKind.inApp).units, 5);
      expect(rows, hasLength(4));
    });

    test('subscriptions: active counts and events', () {
      final active = AppStoreConnectReports.parseActiveSubscriptions(
        _fixture('subscription.tsv'),
        '2026-12-01',
        byAppleId,
      );
      expect(active.single.activePaid, 153);
      expect(active.single.activeTrial, 20);
      final events = AppStoreConnectReports.parseSubscriptionEvents(_fixture('subscription_event.tsv'), byAppleId);
      final e = events.single;
      expect((e.newPaid, e.newTrial, e.trialConverted, e.cancelled), (4, 6, 2, 1));
    });

    test('a missing column fails clearly', () {
      expect(
        () => AppStoreConnectReports.parseDownloads('Date\tTerritory\n2026-12-01\tUS\n', byAppleId),
        throwsA(isA<ReportFormatException>().having((e) => '$e', 'message', contains('App Apple Identifier'))),
      );
    });

    test('product types', () {
      expect(AppStoreConnectReports.kindOf('1F'), RevenueKind.app);
      expect(AppStoreConnectReports.kindOf('F1'), RevenueKind.app);
      expect(AppStoreConnectReports.kindOf('7'), isNull);
      expect(AppStoreConnectReports.kindOf('3T'), isNull);
      expect(AppStoreConnectReports.kindOf('IAY'), RevenueKind.subscription);
      expect(AppStoreConnectReports.kindOf('FI1'), RevenueKind.inApp);
    });
  });

  group('sync', () {
    late KestrelDatabase db;
    setUp(() => db = KestrelDatabase.memory());
    tearDown(() => db.close());

    const app = AppConfig(
      id: 'cards',
      name: 'Cards',
      model: BusinessModel.free,
      monetization: {Monetization.subscription},
      appStoreId: '111',
    );

    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

    Future<(AppStoreConnectSync, List<http.Request>)> build({bool hasRequest = true, bool reviews = true}) async {
      final requests = <http.Request>[];
      final client = KestrelHttpClient(
        sleep: (_) async {},
        inner: MockClient((r) async {
          requests.add(r);
          final path = r.url.path;
          if (r.url.host == 'segments.example.com') {
            final name = '${r.url.pathSegments.last.replaceAll('.gz', '')}.tsv';
            return http.Response.bytes(gzip.encode(utf8.encode(_fixture(name))), 200);
          }
          if (path == '/v1/apps/111/analyticsReportRequests') {
            return json({
              'data': hasRequest
                  ? [
                      {'id': 'req1', 'type': 'analyticsReportRequests'},
                    ]
                  : [],
            });
          }
          if (path == '/v1/analyticsReportRequests' && r.method == 'POST') {
            return json({
              'data': {'id': 'req2'},
            }, 201);
          }
          if (path == '/v1/analyticsReportRequests/req1/reports') {
            final category = r.url.queryParameters['filter[category]'];
            return json({
              'data': [
                if (category == 'APP_STORE_ENGAGEMENT') ...[
                  {
                    'id': 'rep-disc',
                    'attributes': {'name': AppStoreConnectReports.discoveryReport},
                  },
                  {
                    'id': 'rep-discd',
                    'attributes': {'name': AppStoreConnectReports.discoveryDetailedReport},
                  },
                ],
                if (category == 'COMMERCE') ...[
                  {
                    'id': 'rep-down',
                    'attributes': {'name': AppStoreConnectReports.downloadsReport},
                  },
                  {
                    'id': 'rep-downd',
                    'attributes': {'name': AppStoreConnectReports.downloadsDetailedReport},
                  },
                ],
              ],
            });
          }
          if (path.startsWith('/v1/analyticsReports/')) {
            final id = path.split('/')[3];
            return json({
              'data': [
                {
                  'id': '$id-i1',
                  'attributes': {'processingDate': '2026-12-02'},
                },
              ],
              'links': {'self': 'x'},
            });
          }
          if (path.endsWith('/segments')) {
            final files = path.contains('discd')
                ? ['discovery_detailed']
                : path.contains('downd')
                ? ['downloads_detailed', 'downloads_detailed_2']
                : path.contains('disc')
                ? ['discovery']
                : ['downloads'];
            return json({
              'data': [
                for (final f in files)
                  {
                    'id': f,
                    'attributes': {'url': 'https://segments.example.com/$f.gz'},
                  },
              ],
            });
          }
          if (path == '/v1/apps/111/customerReviews') {
            if (!reviews) {
              return json({
                'errors': [
                  {'detail': 'not allowed'},
                ],
              }, 403);
            }
            final second = r.url.queryParameters.containsKey('cursor');
            return json({
              'data': [
                {
                  'id': second ? 'r2' : 'r1',
                  'type': 'customerReviews',
                  'attributes': {
                    'rating': second ? 2 : 5,
                    'title': 'Title',
                    'body': 'Body',
                    'reviewerNickname': 'Ana',
                    'createdDate': '2026-12-01T20:00:00-07:00',
                    'territory': 'BRA',
                  },
                  'relationships': {
                    'response': second
                        ? <String, Object?>{}
                        : {
                            'data': {'type': 'customerReviewResponses', 'id': 'a1'},
                          },
                  },
                },
              ],
              if (!second)
                'included': [
                  {
                    'id': 'a1',
                    'type': 'customerReviewResponses',
                    'attributes': {'responseBody': 'Thanks'},
                  },
                ],
              'links': {if (!second) 'next': '${r.url}&cursor=x'},
            });
          }
          if (path == '/v1/salesReports') {
            final type = r.url.queryParameters['filter[reportType]'];
            if (r.url.queryParameters['filter[reportDate]'] != '2026-12-01') {
              return json({
                'errors': [
                  {'status': '404', 'detail': 'no report'},
                ],
              }, 404);
            }
            final file = switch (type) {
              'SALES' => 'sales.tsv',
              'SUBSCRIPTION' => 'subscription.tsv',
              _ => 'subscription_event.tsv',
            };
            return http.Response.bytes(gzip.encode(utf8.encode(_fixture(file))), 200);
          }
          return json({
            'errors': [
              {'status': '404', 'detail': 'unexpected ${r.method} $path'},
            ],
          }, 404);
        }),
      );
      return (AppStoreConnectSync(AppStoreConnectClient(client, _StaticTokens()), vendorNumber: '8000'), requests);
    }

    test('imports analytics, sales and subscriptions, and skips imported instances', () async {
      await db.syncApps(const [app]);
      final (sync, requests) = await build();
      const window = SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-02');
      final result = await sync.run(db, window);
      expect(result.notes, isEmpty);

      final us = await (db.select(
        db.storeMetrics,
      )..where((m) => m.country.equals('us') & m.source.equals(''))).getSingle();
      expect((us.impressions, us.pageViews, us.downloads), (1000, 120, 36), reason: 'two reports fill one row');
      expect(await db.select(db.revenues).get(), hasLength(4));
      final subs = await db.select(db.subscriptionMetrics).getSingle();
      expect((subs.activePaid, subs.newPaid, subs.cancelled), (153, 4, 1));

      final segmentDownloads = requests.where((r) => r.url.host == 'segments.example.com').length;
      expect(segmentDownloads, 2);
      expect(
        requests
            .where((r) => r.url.host == 'segments.example.com')
            .every((r) => !r.headers.containsKey('authorization')),
        isTrue,
        reason: 'pre-signed URLs get no token',
      );
      await sync.run(db, window);
      expect(requests.where((r) => r.url.host == 'segments.example.com').length, segmentDownloads);
    });

    test('imports reviews with answers, and goes on without access to them', () async {
      await db.syncApps(const [app]);
      const window = SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-01');
      final (denied, _) = await build(reviews: false);
      expect((await denied.run(db, window)).notes.single, contains('Reviews of cards skipped: HTTP 403'));
      expect(await db.select(db.revenues).get(), isNotEmpty);

      final (sync, _) = await build();
      await sync.run(db, window);
      await sync.run(db, window);
      final rows = await db.reviewsOf('cards');
      expect([for (final r in rows) (r.reviewId, r.rating, r.reply)], [('r1', 5, 'Thanks'), ('r2', 2, null)]);
      expect((rows.first.day, rows.first.country, rows.first.author), ('2026-12-02', 'br', 'Ana'));
    });

    test('apps with campaigns also import campaign results from detailed reports', () async {
      await db.syncApps(const [app]);
      await db.saveCampaign(appId: 'cards', name: 'launch', source: 'newsletter', medium: 'email');
      final (sync, requests) = await build();
      await sync.run(db, const SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-02'));
      final row = await db.select(db.campaignResults).getSingle();
      expect(
        (row.campaign, row.channel, row.day, row.pageViews, row.downloads),
        ('launch', Channel.appStore, '2026-12-01', 60, 9),
        reason: 'unique page views summed over countries, first-time downloads summed over two segments',
      );
      expect(requests.where((r) => r.url.host == 'segments.example.com').length, 5);
    });

    test('creates the report request on first run and says when data will come', () async {
      await db.syncApps(const [app]);
      final (sync, requests) = await build(hasRequest: false);
      final result = await sync.run(db, const SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-01'));
      expect(requests.any((r) => r.method == 'POST'), isTrue);
      expect(result.notes.single, contains('1 to 2 days'));
    });

    test('without a vendor number, sales are skipped with a note', () async {
      await db.syncApps(const [app]);
      final (sync, _) = await build();
      final noVendor = AppStoreConnectSync(sync.api);
      final result = await noVendor.run(db, const SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-01'));
      expect(result.notes.single, contains('vendor_number'));
    });

    test('API errors carry Apple\'s detail and a hint', () async {
      final client = KestrelHttpClient(
        sleep: (_) async {},
        inner: MockClient(
          (_) async => json({
            'errors': [
              {
                'status': '401',
                'title': 'NOT_AUTHORIZED',
                'detail': 'Provide a properly configured and signed bearer token',
              },
            ],
          }, 401),
        ),
      );
      final api = AppStoreConnectClient(client, _StaticTokens());
      await expectLater(
        api.ongoingReportRequest('111'),
        throwsA(
          isA<AppStoreConnectException>().having(
            (e) => '$e',
            'message',
            allOf(contains('signed bearer token'), contains('issuer_id')),
          ),
        ),
      );
    });
  });
}
