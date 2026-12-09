import 'package:drift/drift.dart' hide isNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('parses the recorded ECB file', () async {
    final source = EcbRateSource(KestrelHttpClient(inner: FixtureClient('test/fixtures/ecb')));
    final rates = await source.fetch({'BRL', 'USD', 'JPY', 'XYZ'}, '2026-11-27', '2026-12-04');
    expect(rates['2026-12-01'], {'BRL': 6.0606, 'JPY': 174.37, 'USD': 1.0907});
    expect(rates.containsKey('2026-11-28'), isFalse, reason: 'no publication on Saturdays');
  });

  test('reports a changed format', () {
    expect(() => EcbRateSource.parseCsv('A,B\n1,2'), throwsA(isA<SourceFormatException>()));
  });

  group('converter', () {
    late KestrelDatabase db;
    late List<Uri> requests;
    late CurrencyConverter converter;

    setUp(() async {
      db = KestrelDatabase.memory();
      requests = [];
      final client = KestrelHttpClient(
        inner: MockClient((r) async {
          requests.add(r.url);
          final from = r.url.queryParameters['startPeriod']!;
          const rows = [
            ('2026-11-27', 'BRL', 6.0), ('2026-11-27', 'USD', 1.1), //
            ('2026-11-30', 'BRL', 6.1), ('2026-11-30', 'USD', 1.2),
          ];
          final body = [
            'KEY,FREQ,CURRENCY,CURRENCY_DENOM,EXR_TYPE,EXR_SUFFIX,TIME_PERIOD,OBS_VALUE',
            for (final (d, c, v) in rows)
              if (d.compareTo(from) >= 0) 'EXR.D.$c.EUR.SP00.A,D,$c,EUR,SP00,A,$d,$v',
          ].join('\n');
          return http.Response(body, 200);
        }),
      );
      converter = CurrencyConverter(db: db, source: EcbRateSource(client));
      await db.syncApps(const [AppConfig(id: 'a', name: 'A', model: BusinessModel.paid, appStoreId: '1')]);
    });
    tearDown(() => db.close());

    test('converts with the day rate, weekend falls back to Friday', () async {
      await converter.ensureRates({'BRL', 'USD'}, '2026-11-27', '2026-11-30');
      // 10 USD on Saturday: Friday's rates, 10 / 1.1 * 6.0 BRL.
      expect(await converter.convert(10000000, 'USD', 'BRL', '2026-11-28'), 54545455);
      expect(await converter.convert(12000000, 'EUR', 'USD', '2026-11-30'), 14400000);
      expect(await converter.convert(1, 'BRL', 'BRL', '2030-01-01'), 1);
      expect(await converter.convert(1000000, 'USD', 'BRL', '2026-12-20'), isNull, reason: 'older than 7 days');
      expect(await converter.convert(1000000, 'SAR', 'BRL', '2026-11-30'), isNull, reason: 'no ECB rate');
    });

    test('fetches only missing days and caches them', () async {
      expect(await converter.ensureRates({'BRL', 'USD'}, '2026-11-27', '2026-11-30'), 4);
      expect(await converter.ensureRates({'BRL', 'USD', 'SAR'}, '2026-11-27', '2026-11-30'), 0);
      expect(requests, hasLength(1), reason: 'the second call has nothing to fetch');
      expect(await converter.ensureRates({'SAR'}, '2026-11-27', '2026-11-30'), 0, reason: 'not an ECB currency');
      expect(requests, hasLength(1));
    });

    Future<void> store(String day) => db.batch((b) {
      for (final c in ['BRL', 'USD']) {
        b.insert(db.exchangeRates, ExchangeRatesCompanion.insert(day: day, currency: c, perEuro: 2));
      }
    });

    test('fetches days before the stored ones, as when a longer period is synced', () async {
      await store('2026-11-30');
      await converter.ensureRates({'BRL', 'USD'}, '2026-11-27', '2026-11-30');
      expect(requests.single.queryParameters['startPeriod'], '2026-11-20');
      expect(await converter.perEuro('BRL', '2026-11-27'), 6.0);
    });

    test('fills a gap between stored days', () async {
      await store('2026-11-02');
      await store('2026-11-30');
      await converter.ensureRates({'BRL', 'USD'}, '2026-11-08', '2026-11-30');
      expect(requests.single.queryParameters['startPeriod'], '2026-11-03');
      expect(await converter.perEuro('BRL', '2026-11-27'), 6.0);
    });

    test('stores converted amounts next to the originals', () async {
      await db
          .into(db.revenues)
          .insert(
            RevenuesCompanion.insert(
              appId: 'a',
              channel: Channel.appStore,
              day: '2026-11-30',
              country: 'us',
              kind: RevenueKind.app,
              currency: 'USD',
              units: const Value(2),
              grossMicros: 2400000,
              proceedsMicros: const Value(1680000),
              proceedsCurrency: const Value('USD'),
            ),
          );
      await db
          .into(db.revenues)
          .insert(
            RevenuesCompanion.insert(
              appId: 'a',
              channel: Channel.appStore,
              day: '2026-11-30',
              country: 'sa',
              kind: RevenueKind.app,
              currency: 'SAR',
              grossMicros: 5000000,
            ),
          );
      await db
          .into(db.adRevenues)
          .insert(
            AdRevenuesCompanion.insert(
              appId: 'a',
              day: '2026-11-30',
              country: 'br',
              earningsMicros: 610000,
              currency: 'BRL',
            ),
          );
      expect(await converter.convertStored('BRL', '2026-11-30', '2026-11-30'), 1, reason: 'SAR stays unconverted');

      final usd = await (db.select(db.revenues)..where((r) => r.currency.equals('USD'))).getSingle();
      expect(usd.grossMicros, 2400000, reason: 'original kept');
      expect(usd.reportCurrency, 'BRL');
      expect(usd.grossConvertedMicros, 12200000); // 2.4 / 1.2 * 6.1
      expect(usd.proceedsConvertedMicros, 8540000);
      final sar = await (db.select(db.revenues)..where((r) => r.currency.equals('SAR'))).getSingle();
      expect(sar.grossConvertedMicros, isNull);
      expect((await db.select(db.adRevenues).getSingle()).earningsConvertedMicros, 610000);
    });
  });
}
