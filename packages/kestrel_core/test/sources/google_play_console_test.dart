import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

List<int> _bytes(String name) => File('test/fixtures/google_play_console/$name').readAsBytesSync();
String _text(String name) => GooglePlayReports.decode(_bytes(name));

class _StaticTokens implements AccessTokenProvider {
  @override
  Future<Secret> token() async => const Secret('ya29');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('parsing', () {
    test('reads UTF-16 statistics files', () {
      expect(_text('installs_country.csv'), startsWith('Date,Package Name'));
      expect(GooglePlayReports.decode(utf8.encode('﻿a,b')), 'a,b');
    });

    test('store performance by country and by source', () {
      final byCountry = GooglePlayReports.parseStorePerformanceByCountry(
        _text('store_performance_country.csv'),
        'cards',
      );
      expect(byCountry, hasLength(3));
      final us = byCountry.first;
      expect((us.day, us.country, us.source, us.pageViews, us.downloads), ('2026-12-01', 'us', '', 400, 40));

      final bySource = GooglePlayReports.parseStorePerformanceBySource(
        _text('store_performance_traffic_source.csv'),
        'cards',
      );
      final search = bySource.firstWhere((r) => r.source == 'search');
      expect((search.country, search.pageViews, search.downloads), ('zz', 300, 25), reason: 'search terms summed');
      expect(bySource.map((r) => r.source), containsAll(['browse', 'web_referrer']));
    });

    test('installs', () {
      final rows = GooglePlayReports.parseInstallsByCountry(_text('installs_country.csv'), 'cards');
      expect(rows.map((r) => (r.country, r.installs)), [('us', 50), ('br', 14)]);
    });

    test('sales: refunds subtract, cancelled orders are ignored, proceeds are estimated', () {
      final rows = GooglePlayReports.parseSales(GooglePlayReports.unzipFirst(_bytes('salesreport.zip')), {
        'com.example.cards': 'cards',
      });
      final usApp = rows.firstWhere((r) => r.country == 'us');
      expect(
        (usApp.kind, usApp.units, usApp.grossMicros, usApp.proceedsMicros),
        (RevenueKind.app, 1, 2990000, 2541500),
      );
      expect(usApp.proceedsType, MetricType.estimated);
      final br = rows.firstWhere((r) => r.country == 'br');
      expect((br.kind, br.currency, br.grossMicros), (RevenueKind.subscription, 'BRL', 14900000));
      expect(rows, hasLength(2), reason: 'other apps are ignored');
    });

    test('sales: current reports name the package Package ID', () {
      const csv =
          'Order Number,Order Charged Date,Order Charged Timestamp,Financial Status,Device Model,Product Title,'
          'Package ID,Product Type,SKU ID,Currency of Sale,Item Price,Taxes Collected,Charged Amount,City of Buyer,'
          'State of Buyer,Postal Code of Buyer,Country of Buyer,Base Plan or Purchase Option ID\n'
          'GPA.1,2026-12-01,1796093111,Charged,a54x,Cards,com.example.cards,Paid app,,USD,1.99,0.00,1.99,,,,US,\n'
          'GPA.2,2026-12-01,1796093112,Refund,a54x,Cards,com.example.cards,Paid app,,USD,1.99,0.00,1.99,,,,US,\n'
          'GPA.3,2026-12-02,1796093113,Charged,a54x,Cards,com.example.cards,Paid app,,BRL,10.99,0.00,10.99,,,,BR,\n';
      final rows = GooglePlayReports.parseSales(csv, {'com.example.cards': 'cards'});
      expect(
        rows.map((r) => (r.day, r.country, r.kind, r.currency, r.units, r.grossMicros)),
        unorderedEquals([
          ('2026-12-01', 'us', RevenueKind.app, 'USD', 0, 0),
          ('2026-12-02', 'br', RevenueKind.app, 'BRL', 1, 10990000),
        ]),
      );
    });

    test('subscriptions', () {
      final rows = GooglePlayReports.parseSubscriptions(_text('subscriptions_country.csv'), 'cards');
      expect(rows.first.activePaid, 80);
      expect(rows.first.newPaid, 3);
      expect(rows.first.newTrial, isNull, reason: 'Google Play does not report trials here');
    });
  });

  group('sync from the bucket', () {
    late KestrelDatabase db;
    late List<http.Request> requests;
    late Map<String, (String generation, List<int> body)> bucket;

    const app = AppConfig(
      id: 'cards',
      name: 'Cards',
      model: BusinessModel.free,
      monetization: {Monetization.subscription},
      playPackage: 'com.example.cards',
    );
    const window = SyncWindow(apps: [app], from: '2026-12-01', to: '2026-12-02');

    setUp(() async {
      db = KestrelDatabase.memory();
      await db.syncApps(const [app]);
      requests = [];
      bucket = {
        'stats/store_performance/store_performance_com.example.cards_202612_country.csv': (
          '1',
          _bytes('store_performance_country.csv'),
        ),
        'stats/store_performance/store_performance_com.example.cards_202612_traffic_source.csv': (
          '1',
          _bytes('store_performance_traffic_source.csv'),
        ),
        'stats/store_performance/store_performance_com.example.cards_202611_country.csv': (
          '1',
          _bytes('store_performance_country.csv'),
        ),
        'stats/installs/installs_com.example.cards_202612_country.csv': ('1', _bytes('installs_country.csv')),
        'stats/installs/installs_com.example.cards_202612_overview.csv': ('1', _bytes('installs_country.csv')),
        'sales/salesreport_202612.zip': ('1', _bytes('salesreport.zip')),
        'financial-stats/subscriptions/subscriptions_com.example.cards_pro_monthly_202612_country.csv': (
          '1',
          _bytes('subscriptions_country.csv'),
        ),
        'financial-stats/subscriptions/subscriptions_com.example.cards_pro_yearly_202612_country.csv': (
          '1',
          _bytes('subscriptions_country.csv'),
        ),
      };
    });
    tearDown(() => db.close());

    GooglePlayReportsSync build() => GooglePlayReportsSync(
      bucket: 'pubsite_prod_rev_123',
      tokens: _StaticTokens(),
      client: KestrelHttpClient(
        sleep: (_) async {},
        inner: MockClient((r) async {
          requests.add(r);
          expect(r.headers['authorization'], 'Bearer ya29');
          final segments = r.url.pathSegments;
          if (r.url.queryParameters['alt'] == 'media') {
            expect(r.url.toString(), matches(RegExp(r'/o/[a-z-]+%2F')), reason: 'object name encoded once');
            final name = r.url.pathSegments.last;
            return http.Response.bytes(bucket[name]!.$2, 200);
          }
          if (segments.last == 'o') {
            final prefix = r.url.queryParameters['prefix']!;
            return http.Response(
              jsonEncode({
                'items': [
                  for (final e in bucket.entries)
                    if (e.key.startsWith(prefix)) {'name': e.key, 'generation': e.value.$1},
                ],
              }),
              200,
            );
          }
          return http.Response('nope', 404);
        }),
      ),
    );

    int downloads() => requests.where((r) => r.url.queryParameters['alt'] == 'media').length;

    test('imports the window\'s months and skips unchanged files', () async {
      final sync = build();
      final first = await sync.run(db, window);
      expect(first.rows, greaterThan(0));
      expect(downloads(), 6, reason: 'not November, not the overview file');

      final us = await (db.select(
        db.storeMetrics,
      )..where((m) => m.day.equals('2026-12-01') & m.country.equals('us') & m.source.equals(''))).getSingle();
      expect((us.pageViews, us.downloads, us.installs), (400, 40, 50));
      final subs = await (db.select(db.subscriptionMetrics)..where((s) => s.country.equals('us'))).getSingle();
      expect(subs.activePaid, 160, reason: 'two products summed');
      expect(await db.select(db.revenues).get(), hasLength(2));

      final second = await sync.run(db, window);
      expect(downloads(), 6, reason: 'nothing changed');
      expect(second.notes.single, contains('No new or changed'));

      // A rewritten subscription file brings back both products' files.
      final key = bucket.keys.firstWhere((k) => k.contains('pro_monthly'));
      bucket[key] = ('2', bucket[key]!.$2);
      await sync.run(db, window);
      expect(downloads(), 8);
      final again = await (db.select(db.subscriptionMetrics)..where((s) => s.country.equals('us'))).getSingle();
      expect(again.activePaid, 160);
    });

    test('imports reviews, with and without text', () async {
      bucket['reviews/reviews_com.example.cards_202612.csv'] = (
        '1',
        utf8.encode(
          'Package Name,App Version Name,Reviewer Language,Device,Review Submit Date and Time,'
          'Review Submit Millis Since Epoch,Review Last Update Date and Time,Star Rating,Review Title,Review Text,'
          'Developer Reply Text,Review Link\n'
          'com.example.cards,1.2,pt,pixel,2026-12-01T10:00:00Z,1,2026-12-02T10:00:00Z,4,,"Muito bom, mesmo",Valeu,'
          'https://play.google.com/console/app/user-feedback/review-details?reviewId=abc&corpus=x\n'
          'com.example.cards,,en,moto,2026-12-01T11:00:00Z,2,,1,,,,\n',
        ),
      );
      await build().run(db, window);
      final rows = await db.reviewsOf('cards');
      expect(rows, hasLength(2));
      final written = rows.first;
      expect((written.reviewId, written.day, written.rating), ('abc', '2026-12-02', 4));
      expect(
        (written.body, written.reply, written.version, written.language),
        ('Muito bom, mesmo', 'Valeu', '1.2', 'pt'),
      );
      expect((rows.last.rating, rows.last.body), (1, null));
    });

    test('access errors explain what to check', () async {
      final sync = GooglePlayReportsSync(
        bucket: 'pubsite_prod_rev_123',
        tokens: _StaticTokens(),
        client: KestrelHttpClient(sleep: (_) async {}, inner: MockClient((_) async => http.Response('', 403))),
      );
      await expectLater(
        sync.run(db, window),
        throwsA(isA<SourceException>().having((e) => '$e', 'message', contains('Users and permissions'))),
      );
    });
  });
}
