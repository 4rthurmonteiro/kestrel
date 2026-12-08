import 'dart:convert';

import 'package:drift/drift.dart';

import '../http/kestrel_http_client.dart';
import '../model.dart';
import '../sources/source.dart';
import '../storage/database.dart';

/// Daily euro reference rates from the European Central Bank.
///
/// Chosen because it is free, needs no account, publishes once per working
/// day around 16:00 CET, and is what most accounting uses. It covers about 30
/// currencies; amounts in other currencies keep their original value and are
/// reported as not converted. See docs/METRICS.md, section Revenue.
class EcbRateSource {
  EcbRateSource(this.client) {
    client.setRateLimit(host, const Duration(milliseconds: 500));
  }

  static const name = 'ECB';
  static const host = 'data-api.ecb.europa.eu';

  /// Currencies with an ECB reference rate, besides EUR itself.
  static const currencies = {
    'AUD', 'BGN', 'BRL', 'CAD', 'CHF', 'CNY', 'CZK', 'DKK', 'GBP', 'HKD', 'HUF', 'IDR', 'ILS', 'INR', 'ISK', //
    'JPY', 'KRW', 'MXN', 'MYR', 'NOK', 'NZD', 'PHP', 'PLN', 'RON', 'SEK', 'SGD', 'THB', 'TRY', 'USD', 'ZAR',
  };

  final KestrelHttpClient client;

  /// Rates per day and currency, units of currency per euro. Days without
  /// publication (weekends, TARGET holidays) are absent.
  Future<Map<String, Map<String, double>>> fetch(Set<String> wanted, String from, String to) async {
    final list = wanted.where(currencies.contains).toList()..sort();
    if (list.isEmpty) return const {};
    final url = Uri.https(host, '/service/data/EXR/D.${list.join('+')}.EUR.SP00.A', {
      'startPeriod': from,
      'endPeriod': to,
      'format': 'csvdata',
      'detail': 'dataonly',
    });
    // Published rates never change, so a day's answer can be cached long.
    final response = await client.getCached(url, cacheFor: const Duration(hours: 12));
    // The ECB answers 404 when the range has no publication yet.
    if (response.statusCode == 404) return const {};
    if (response.statusCode != 200) throw SourceHttpException(name, response.statusCode);
    return parseCsv(utf8.decode(response.bodyBytes));
  }

  static Map<String, Map<String, double>> parseCsv(String csv) {
    final lines = const LineSplitter().convert(csv).where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) return const {};
    final header = lines.first.split(',');
    final c = header.indexOf('CURRENCY');
    final d = header.indexOf('TIME_PERIOD');
    final v = header.indexOf('OBS_VALUE');
    if (c < 0 || d < 0 || v < 0) {
      throw SourceFormatException(name, 'rate file has no CURRENCY, TIME_PERIOD or OBS_VALUE');
    }
    final rates = <String, Map<String, double>>{};
    for (final line in lines.skip(1)) {
      final cells = line.split(',');
      if (cells.length <= v) continue;
      final value = double.tryParse(cells[v]);
      if (value == null || value <= 0) continue;
      (rates[cells[d]] ??= {})[cells[c]] = value;
    }
    return rates;
  }
}

/// Converts stored amounts to the report currency with the rate of the
/// transaction day, or the last earlier publication within [maxGap].
class CurrencyConverter {
  CurrencyConverter({required this.db, required this.source, this.maxGap = const Duration(days: 7)});

  final KestrelDatabase db;
  final EcbRateSource source;
  final Duration maxGap;

  /// Makes sure rates for [currencies] cover [from] to [to], fetching only
  /// what is missing. Returns how many rates were added.
  Future<int> ensureRates(Set<String> currencies, String from, String to) async {
    final needed = currencies.where(EcbRateSource.currencies.contains).toSet();
    if (needed.isEmpty) return 0;
    final start = dayKey(DateTime.parse(from).subtract(maxGap));
    // Fetch from the earliest day any needed currency is missing, so one
    // request fills every gap.
    String? fetchFrom;
    for (final c in needed) {
      final days =
          await (db.selectOnly(db.exchangeRates)
                ..addColumns([db.exchangeRates.day])
                ..where(db.exchangeRates.currency.equals(c) & db.exchangeRates.day.isBiggerOrEqualValue(start))
                ..orderBy([OrderingTerm.asc(db.exchangeRates.day)]))
              .map((r) => r.read(db.exchangeRates.day)!)
              .get();
      final candidate = _firstMissing(days, start, from);
      if (fetchFrom == null || candidate.compareTo(fetchFrom) < 0) fetchFrom = candidate;
    }
    if (fetchFrom == null || fetchFrom.compareTo(to) > 0) return 0;
    final rates = await source.fetch(needed, fetchFrom, to);
    var added = 0;
    await db.batch((b) {
      for (final day in rates.entries) {
        for (final rate in day.value.entries) {
          b.insert(
            db.exchangeRates,
            ExchangeRatesCompanion.insert(day: day.key, currency: rate.key, perEuro: rate.value),
            mode: InsertMode.insertOrReplace,
          );
          added++;
        }
      }
    });
    return added;
  }

  /// The first day to fetch when rates for [days], in order, are stored and
  /// [from] on are needed. Gaps up to [maxGap] are weekends and holidays.
  String _firstMissing(List<String> days, String start, String from) {
    if (days.isEmpty || days.first.compareTo(from) > 0) return start;
    var last = days.first;
    for (final day in days.skip(1)) {
      if (DateTime.parse('${day}T00:00:00Z').difference(DateTime.parse('${last}T00:00:00Z')) > maxGap) break;
      last = day;
    }
    return dayKey(DateTime.parse(last).add(const Duration(days: 1)));
  }

  /// Units of [currency] per euro on [day], or the last earlier rate within
  /// [maxGap]. Null when there is none.
  Future<double?> perEuro(String currency, String day) async {
    if (currency == 'EUR') return 1;
    final earliest = dayKey(DateTime.parse(day).subtract(maxGap));
    final row =
        await (db.select(db.exchangeRates)
              ..where((r) => r.currency.equals(currency) & r.day.isBetweenValues(earliest, day))
              ..orderBy([(r) => OrderingTerm.desc(r.day)])
              ..limit(1))
            .getSingleOrNull();
    return row?.perEuro;
  }

  /// [micros] in [from] converted to [to] at [day]'s rate, or null.
  Future<int?> convert(int micros, String from, String to, String day) async {
    if (from == to) return micros;
    final a = await perEuro(from, day);
    final b = await perEuro(to, day);
    if (a == null || b == null) return null;
    return (micros / a * b).round();
  }

  /// Fills the converted columns of revenue, ad revenue and campaign rows between
  /// [from] and [to] for [reportCurrency]. Returns rows still unconverted
  /// because a rate is missing.
  Future<int> convertStored(String reportCurrency, String from, String to) async {
    final revenues = await (db.select(db.revenues)..where((r) => r.day.isBetweenValues(from, to))).get();
    final ads = await (db.select(db.adRevenues)..where((r) => r.day.isBetweenValues(from, to))).get();
    final campaigns = await (db.select(
      db.campaignResults,
    )..where((r) => r.day.isBetweenValues(from, to) & r.revenueMicros.isNotNull() & r.currency.isNotNull())).get();
    await ensureRates(
      {
        reportCurrency,
        for (final r in revenues) ...[r.currency, ?r.proceedsCurrency],
        for (final a in ads) a.currency,
        for (final c in campaigns) c.currency!,
      },
      from,
      to,
    );
    var missing = 0;
    for (final r in revenues) {
      final gross = await convert(r.grossMicros, r.currency, reportCurrency, r.day);
      final proceeds = r.proceedsMicros == null || r.proceedsCurrency == null
          ? null
          : await convert(r.proceedsMicros!, r.proceedsCurrency!, reportCurrency, r.day);
      if (gross == null) missing++;
      await (db.update(db.revenues)..whereSamePrimaryKey(r)).write(
        RevenuesCompanion(
          reportCurrency: Value(reportCurrency),
          grossConvertedMicros: Value(gross),
          proceedsConvertedMicros: Value(proceeds),
        ),
      );
    }
    for (final a in ads) {
      final earnings = await convert(a.earningsMicros, a.currency, reportCurrency, a.day);
      if (earnings == null) missing++;
      await (db.update(db.adRevenues)..whereSamePrimaryKey(a)).write(
        AdRevenuesCompanion(reportCurrency: Value(reportCurrency), earningsConvertedMicros: Value(earnings)),
      );
    }
    for (final c in campaigns) {
      final revenue = await convert(c.revenueMicros!, c.currency!, reportCurrency, c.day);
      if (revenue == null) missing++;
      await (db.update(db.campaignResults)..whereSamePrimaryKey(c)).write(
        CampaignResultsCompanion(reportCurrency: Value(reportCurrency), revenueConvertedMicros: Value(revenue)),
      );
    }
    return missing;
  }
}
