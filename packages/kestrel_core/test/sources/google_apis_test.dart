import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

// Synthetic responses in the shapes Google documents for the AdMob API
// (networkReport:generate) and the GA4 Data API (runReport). Replace them
// with recorded ones once accounts are connected.

class _StaticTokens implements AccessTokenProvider {
  @override
  Future<Secret> token() async => const Secret('ya29');
}

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late KestrelDatabase db;
  setUp(() => db = KestrelDatabase.memory());
  tearDown(() => db.close());

  const app = AppConfig(
    id: 'cards',
    name: 'Cards',
    model: BusinessModel.free,
    monetization: {Monetization.ads},
    playPackage: 'com.example.cards',
    admobAppIds: ['ca-app-pub-1111~2222'],
    ga4Property: '123456',
  );

  group('AdMob', () {
    final report = [
      {
        'header': {
          'dateRange': {
            'startDate': {'year': 2026, 'month': 12, 'day': 1},
            'endDate': {'year': 2026, 'month': 12, 'day': 2},
          },
          'localizationSettings': {'currencyCode': 'BRL'},
        },
      },
      {
        'row': {
          'dimensionValues': {
            'DATE': {'value': '20261201'},
            'APP': {'value': 'ca-app-pub-1111~2222', 'displayLabel': 'Cards'},
            'COUNTRY': {'value': 'BR'},
          },
          'metricValues': {
            'ESTIMATED_EARNINGS': {'microsValue': '1520000'},
            'IMPRESSIONS': {'integerValue': '830'},
          },
        },
      },
      {
        'row': {
          'dimensionValues': {
            'DATE': {'value': '20261201'},
            'APP': {'value': 'ca-app-pub-9999~0000'},
            'COUNTRY': {'value': 'US'},
          },
          'metricValues': {
            'ESTIMATED_EARNINGS': {'microsValue': '5'},
            'IMPRESSIONS': {'integerValue': '1'},
          },
        },
      },
      {
        'footer': {'matchingRowCount': '2'},
      },
    ];

    test('stores earnings in the account currency and impressions', () async {
      await db.syncApps(const [app]);
      late Map<String, Object?> sent;
      final sync = AdMobSync(
        publisherId: 'pub-1111',
        tokens: _StaticTokens(),
        client: KestrelHttpClient(
          sleep: (_) async {},
          inner: MockClient((r) async {
            expect(r.url.path, '/v1/accounts/pub-1111/networkReport:generate');
            sent = jsonDecode(r.body) as Map<String, Object?>;
            return _json(report);
          }),
        ),
      );
      final result = await sync.run(db, const SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-02'));
      expect(result.rows, 1, reason: 'other apps are ignored');
      final spec = sent['reportSpec']! as Map;
      expect((spec['dateRange'] as Map)['endDate'], {'year': 2026, 'month': 12, 'day': 2});
      final row = await db.select(db.adRevenues).getSingle();
      expect(
        (row.day, row.country, row.earningsMicros, row.currency, row.impressions),
        ('2026-12-01', 'br', 1520000, 'BRL', 830),
      );
    });

    test('permission errors keep Google\'s message and say what to do', () async {
      final sync = AdMobSync(
        publisherId: 'pub-1111',
        tokens: _StaticTokens(),
        client: KestrelHttpClient(
          sleep: (_) async {},
          inner: MockClient(
            (_) async => _json({
              'error': {
                'code': 403,
                'message': 'Request had insufficient authentication scopes.',
                'status': 'PERMISSION_DENIED',
              },
            }, 403),
          ),
        ),
      );
      await expectLater(
        sync.run(db, const SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-01')),
        throwsA(
          isA<SourceException>().having(
            (e) => '$e',
            'message',
            allOf(contains('insufficient authentication scopes'), contains('kestrel auth admob')),
          ),
        ),
      );
    });
  });

  group('GA4', () {
    Map<String, Object?> report(List<(List<String>, List<String>)> rows) => {
      'rows': [
        for (final (dims, metrics) in rows)
          {
            'dimensionValues': [
              for (final d in dims) {'value': d},
            ],
            'metricValues': [
              for (final m in metrics) {'value': m},
            ],
          },
      ],
    };

    test('active users, retention cohorts and first-open sources', () async {
      await db.syncApps(const [app]);
      final bodies = <Map<String, Object?>>[];
      final sync = Ga4Sync(
        clock: () => DateTime(2026, 12, 9, 10),
        tokens: _StaticTokens(),
        client: KestrelHttpClient(
          sleep: (_) async {},
          inner: MockClient((r) async {
            expect(r.url.path, '/v1beta/properties/123456:runReport');
            final body = jsonDecode(r.body) as Map<String, Object?>;
            bodies.add(body);
            if (body.containsKey('cohortSpec')) {
              final cohorts = ((body['cohortSpec']! as Map)['cohorts']! as List)
                  .map((c) => (c as Map)['name'])
                  .toList();
              return _json(
                report([
                  if (cohorts.contains('2026-12-01')) ...[
                    (['2026-12-01', '0000'], ['200', '200']),
                    (['2026-12-01', '0001'], ['80', '200']),
                    (['2026-12-01', '0007'], ['30', '200']),
                  ],
                ]),
              );
            }
            final dims = (body['dimensions']! as List).map((d) => (d as Map)['name']).toList();
            if (dims.length == 1) {
              return _json(
                report([
                  (['20261201'], ['1200', '5000', '15000']),
                  (['20261202'], ['1100', '5100', '15100']),
                ]),
              );
            }
            if (dims.length == 3) {
              return _json({
                ...report([
                  (['20261201', 'Android', 'launch'], ['40', '12.5']),
                  (['20261201', 'Android', '(organic)'], ['400', '90']),
                  (['20261201', 'iOS', 'launch'], ['9', '3']),
                ]),
                'metadata': {'currencyCode': 'BRL'},
              });
            }
            return _json(
              report([
                (['20261201', 'google-play', 'organic', '(organic)'], ['150']),
                (['20261201', 'newsletter', 'email', 'launch'], ['12']),
              ]),
            );
          }),
        ),
      );
      final result = await sync.run(db, const SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-02'));
      expect(result.rows, greaterThan(0));

      final campaign = await db.select(db.campaignResults).getSingle();
      expect(
        (campaign.campaign, campaign.channel, campaign.downloads, campaign.revenueMicros, campaign.currency),
        ('launch', Channel.googlePlay, 40, 12500000, 'BRL'),
        reason: 'Android only, placeholders skipped',
      );

      final engagement = await (db.select(db.engagements)..orderBy([(e) => OrderingTerm.asc(e.day)])).get();
      expect(engagement.map((e) => (e.day, e.dau, e.wau, e.mau)), [
        ('2026-12-01', 1200, 5000, 15000),
        ('2026-12-02', 1100, 5100, 15100),
      ]);

      final retention = await db.select(db.retentions).getSingle();
      expect((retention.cohortDay, retention.cohortSize, retention.day1, retention.day7), ('2026-12-01', 200, 80, 30));
      expect(retention.day30, isNull, reason: 'day 30 is not over yet on 2026-12-09');

      final cohortRequests = bodies.where((b) => b.containsKey('cohortSpec')).toList();
      expect(cohortRequests, hasLength(3), reason: '32 cohort days, 12 per request');
      expect(
        cohortRequests.every(
          (b) => ((b['cohortSpec']! as Map)['cohorts']! as List).length <= Ga4Sync.cohortsPerRequest,
        ),
        isTrue,
      );

      final acquisitions = await db.select(db.acquisitions).get();
      expect(
        acquisitions.map((a) => (a.source, a.campaign, a.firstOpens)),
        containsAll([('newsletter', 'launch', 12)]),
      );
      final filter = bodies.lastWhere((b) => b.containsKey('dimensionFilter'))['dimensionFilter']! as Map;
      expect(((filter['filter'] as Map)['stringFilter'] as Map)['value'], 'first_open');
    });
  });
}
