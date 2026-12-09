import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../config/config.dart';
import '../model.dart';
import '../storage/database.dart';

/// One value per day, for charts. Days without data are absent, not zero.
@immutable
class DailySeries {
  const DailySeries(this.key, this.label, this.points, {required this.type, required this.source, this.money = false});

  final String key;
  final String label;
  final List<({String day, double value})> points;
  final MetricType type;
  final String source;

  /// Values are in the report currency.
  final bool money;

  bool get isEmpty => points.isEmpty;
}

/// Read helpers for the desktop performance dashboard.
extension PerformanceQueries on KestrelDatabase {
  /// An [AppConfig] for a stored app. Monetization is not stored, so report
  /// sections appear when their data exists.
  AppConfig appConfigOf(AppRow row) => AppConfig(
    id: row.id,
    name: row.name,
    model: BusinessModel.values.asNameMap()[row.model] ?? BusinessModel.free,
    appStoreId: row.appStoreId,
    playPackage: row.playPackage,
  );

  /// The currency the last `kestrel sync` converted to, or null before any.
  Future<String?> storedReportCurrency() async {
    final rows = await customSelect(
      'SELECT report_currency FROM revenues WHERE report_currency IS NOT NULL '
      'UNION ALL SELECT report_currency FROM ad_revenues WHERE report_currency IS NOT NULL '
      'LIMIT 1',
      readsFrom: {revenues, adRevenues},
    ).get();
    return rows.firstOrNull?.read<String>('report_currency');
  }

  /// Countries with any performance data for [appId], sorted.
  Future<List<String>> performanceCountries(String appId) async {
    final rows = await customSelect(
      'SELECT country FROM store_metrics WHERE app_id = ?1 '
      'UNION SELECT country FROM revenues WHERE app_id = ?1 '
      'UNION SELECT country FROM ad_revenues WHERE app_id = ?1 '
      'UNION SELECT country FROM reviews WHERE app_id = ?1 AND country IS NOT NULL '
      'ORDER BY country',
      variables: [Variable.withString(appId)],
      readsFrom: {storeMetrics, revenues, adRevenues, reviews},
    ).get();
    return [for (final r in rows) r.read<String>('country')];
  }

  /// Daily series for [app] between [from] and [to]. Money is in
  /// [reportCurrency]; rows not converted to it are left out, as in the
  /// report.
  Future<List<DailySeries>> dailySeries(
    AppConfig app, {
    required String from,
    required String to,
    required String reportCurrency,
    Set<String> countries = const {},
  }) async {
    final scope = countries.isEmpty ? '' : ' AND country IN (${countries.map((_) => '?').join(', ')})';
    final vars = [
      Variable.withString(app.id),
      Variable.withString(from),
      Variable.withString(to),
      for (final c in countries) Variable.withString(c),
    ];

    Future<List<({String day, double value})>> query(
      String sql,
      Set<ResultSetImplementation> tables, [
      List<Variable> extra = const [],
      bool byCountry = true,
    ]) async {
      final variables = byCountry ? [...vars, ...extra] : vars.take(3).toList();
      final rows = await customSelect(sql, variables: variables, readsFrom: tables).get();
      return [
        for (final r in rows)
          if (r.data['v'] case final num v) (day: r.read<String>('day'), value: v.toDouble()),
      ];
    }

    const range = 'app_id = ? AND day BETWEEN ? AND ?';
    final currency = Variable.withString(reportCurrency);
    return [
      DailySeries(
        'downloads',
        'Downloads',
        await query(
          'SELECT day, SUM(downloads) AS v FROM store_metrics WHERE $range AND source = \'\'$scope '
          'GROUP BY day ORDER BY day',
          {storeMetrics},
        ),
        type: MetricType.official,
        source: 'App Store Connect, Google Play Console',
      ),
      DailySeries(
        'store_revenue',
        'Store revenue (gross)',
        await query(
          'SELECT day, SUM(gross_converted_micros) / 1e6 AS v FROM revenues '
          'WHERE $range$scope AND report_currency = ? GROUP BY day ORDER BY day',
          {revenues},
          [currency],
        ),
        type: MetricType.official,
        source: 'store sales reports',
        money: true,
      ),
      DailySeries(
        'ad_revenue',
        'Ad revenue',
        await query(
          'SELECT day, SUM(earnings_converted_micros) / 1e6 AS v FROM ad_revenues '
          'WHERE $range$scope AND report_currency = ? GROUP BY day ORDER BY day',
          {adRevenues},
          [currency],
        ),
        type: MetricType.official,
        source: 'AdMob estimated earnings',
        money: true,
      ),
      DailySeries(
        'dau',
        'Daily active users',
        // GA4 figures are not split by country.
        await query('SELECT day, dau AS v FROM engagements WHERE $range ORDER BY day', {engagements}, const [], false),
        type: MetricType.official,
        source: 'Google Analytics (Firebase)',
      ),
    ];
  }
}
