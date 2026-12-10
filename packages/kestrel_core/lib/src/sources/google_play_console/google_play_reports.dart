import 'dart:convert';

import 'package:archive/archive.dart';

import '../../model.dart';
import '../../performance/records.dart';
import '../../performance/reviews.dart';

/// Parsers for the monthly report files Google Play Console exports to the
/// developer's Cloud Storage bucket. Columns are read by name. See
/// https://support.google.com/googleplay/android-developer/answer/6135870
abstract final class GooglePlayReports {
  static const source = 'Google Play Console';

  /// Statistics files are UTF-16 with a byte order mark; sales files are
  /// UTF-8. This reads both.
  static String decode(List<int> bytes) {
    if (bytes.length >= 2 && bytes[0] == 0xff && bytes[1] == 0xfe) return _utf16(bytes.sublist(2), little: true);
    if (bytes.length >= 2 && bytes[0] == 0xfe && bytes[1] == 0xff) return _utf16(bytes.sublist(2), little: false);
    return utf8.decode(bytes, allowMalformed: true).replaceFirst('﻿', '');
  }

  static String _utf16(List<int> b, {required bool little}) {
    final units = <int>[
      for (var i = 0; i + 1 < b.length; i += 2) little ? b[i] | (b[i + 1] << 8) : (b[i] << 8) | b[i + 1],
    ];
    return String.fromCharCodes(units);
  }

  /// The CSV inside a zipped sales report.
  static String unzipFirst(List<int> zipBytes) {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final file = archive.files.firstWhere(
      (f) => f.isFile && f.name.toLowerCase().endsWith('.csv'),
      orElse: () => throw ReportFormatException(source, 'Sales', 'the zip file has no CSV'),
    );
    return decode(file.content);
  }

  static String _column(ReportTable t, List<String> names) => names.firstWhere(
    t.has,
    orElse: () => throw ReportFormatException(t.source, t.report, 'no "${names.first}" column'),
  );

  static String _country(String code) => RegExp(r'^[A-Za-z]{2}$').hasMatch(code) ? code.toLowerCase() : 'zz';

  /// Traffic sources in the report, to Kestrel's source keys.
  static String sourceKey(String name) => switch (name.toLowerCase()) {
    'google play search' => 'search',
    'google play explore' => 'browse',
    'third-party referrals' => 'web_referrer',
    '' => 'unavailable',
    _ => name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_'),
  };

  /// Store listing visitors (page views) and acquisitions (downloads) per
  /// day and country, from `store_performance_<package>_<month>_country.csv`.
  static List<StoreMetricRecord> parseStorePerformanceByCountry(String csv, String appId) {
    final t = ReportTable.parse(
      csv,
      source: source,
      report: 'Store performance',
      separator: ',',
      required: const ['Date', 'Store listing acquisitions', 'Store listing visitors'],
    );
    final country = _column(t, const ['Country/region', 'Country / region', 'Country']);
    return [
      for (final row in t.rows)
        StoreMetricRecord(
          appId: appId,
          channel: Channel.googlePlay,
          day: t.cell(row, 'Date'),
          country: _country(t.cell(row, country)),
          pageViews: t.intCell(row, 'Store listing visitors'),
          downloads: t.intCell(row, 'Store listing acquisitions'),
        ),
    ];
  }

  /// The same per traffic source, over all countries (country `zz`), from
  /// `store_performance_<package>_<month>_traffic_source.csv`.
  static List<StoreMetricRecord> parseStorePerformanceBySource(String csv, String appId) {
    final t = ReportTable.parse(
      csv,
      source: source,
      report: 'Store performance by traffic source',
      separator: ',',
      required: const ['Date', 'Traffic source', 'Store listing acquisitions', 'Store listing visitors'],
    );
    final records = [
      for (final row in t.rows)
        StoreMetricRecord(
          appId: appId,
          channel: Channel.googlePlay,
          day: t.cell(row, 'Date'),
          country: 'zz',
          source: sourceKey(t.cell(row, 'Traffic source')),
          pageViews: t.intCell(row, 'Store listing visitors'),
          downloads: t.intCell(row, 'Store listing acquisitions'),
        ),
    ];
    // Search terms and UTM values split a source into several rows.
    int? add(int? a, int? b) => a == null && b == null ? null : (a ?? 0) + (b ?? 0);
    return sumByKey(
      records,
      (r) => '${r.day}|${r.source}',
      (a, b) => StoreMetricRecord(
        appId: a.appId,
        channel: a.channel,
        day: a.day,
        country: a.country,
        source: a.source,
        pageViews: add(a.pageViews, b.pageViews),
        downloads: add(a.downloads, b.downloads),
      ),
    );
  }

  /// New user installs per day and country, from
  /// `installs_<package>_<month>_country.csv`.
  static List<StoreMetricRecord> parseInstallsByCountry(String csv, String appId) {
    final t = ReportTable.parse(csv, source: source, report: 'Installs', separator: ',', required: const ['Date']);
    final country = _column(t, const ['Country', 'Country/region']);
    final installs = _column(t, const ['Daily User Installs', 'Install events']);
    return [
      for (final row in t.rows)
        StoreMetricRecord(
          appId: appId,
          channel: Channel.googlePlay,
          day: t.cell(row, 'Date'),
          country: _country(t.cell(row, country)),
          installs: t.intCell(row, installs),
        ),
    ];
  }

  /// Google's service fee is 15% on subscriptions and on the first US$1M of
  /// yearly earnings, 30% above. Proceeds use 15% and are labeled
  /// estimated; the monthly earnings report has the exact figure.
  static const estimatedFeeRate = 0.15;

  /// Orders from `salesreport_<month>.zip`, summed per app, day, country,
  /// kind and currency. Refunded orders count as negative units.
  /// Current reports name the app's package `Package ID`; older ones
  /// `Product ID`.
  static List<RevenueRecord> parseSales(String csv, Map<String, String> appIdsByPackage) {
    final t = ReportTable.parse(
      csv,
      source: source,
      report: 'Sales',
      separator: ',',
      required: const [
        'Order Charged Date',
        'Financial Status',
        'Product Type',
        'Currency of Sale',
        'Item Price',
        'Country of Buyer',
      ],
    );
    final package = _column(t, const ['Package ID', 'Product ID']);
    final records = <RevenueRecord>[];
    for (final row in t.rows) {
      final appId = appIdsByPackage[t.cell(row, package)];
      if (appId == null) continue;
      final status = t.cell(row, 'Financial Status').toLowerCase();
      final sign = status.contains('refund') ? -1 : (status == 'charged' ? 1 : 0);
      if (sign == 0) continue;
      final type = t.cell(row, 'Product Type').toLowerCase();
      final kind = type.contains('sub')
          ? RevenueKind.subscription
          : type.contains('inapp')
          ? RevenueKind.inApp
          : RevenueKind.app;
      final gross = sign * t.microsCell(row, 'Item Price');
      final currency = t.cell(row, 'Currency of Sale');
      records.add(
        RevenueRecord(
          appId: appId,
          channel: Channel.googlePlay,
          day: t.cell(row, 'Order Charged Date'),
          country: _country(t.cell(row, 'Country of Buyer')),
          kind: kind,
          currency: currency,
          units: sign,
          grossMicros: gross,
          proceedsMicros: (gross * (1 - estimatedFeeRate)).round(),
          proceedsCurrency: currency,
          proceedsType: MetricType.estimated,
        ),
      );
    }
    return sumByKey(records, (r) => r.key, (a, b) => a + b);
  }

  /// Reviews from `reviews_<package>_<month>.csv`.
  static List<ReviewRecord> parseReviews(String csv, String appId) {
    const submitted = 'Review Submit Date and Time';
    const updated = 'Review Last Update Date and Time';
    final t = ReportTable.parse(
      csv,
      source: source,
      report: 'Reviews',
      separator: ',',
      required: const [submitted, 'Star Rating'],
    );
    final records = <ReviewRecord>[];
    for (final row in t.rows) {
      String? text(String column) {
        final value = t.cell(row, column);
        return value.isEmpty ? null : value;
      }

      final rating = t.intCell(row, 'Star Rating');
      final day = RegExp(r'^\d{4}-\d{2}-\d{2}')
          .stringMatch(t.cell(row, updated).isEmpty ? t.cell(row, submitted) : t.cell(row, updated));
      if (rating < 1 || rating > 5 || day == null) continue;
      // Reviews with only stars have no link. When and on what device they
      // were submitted tells them apart.
      final link = Uri.tryParse(t.cell(row, 'Review Link'));
      final id = RegExp(r'reviewid=([^&#]+)', caseSensitive: false).firstMatch('$link')?.group(1);
      records.add(
        ReviewRecord(
          appId: appId,
          channel: Channel.googlePlay,
          id:
              id ??
              [
                t.cell(row, submitted),
                t.cell(row, 'Review Submit Millis Since Epoch'),
                t.cell(row, 'Device'),
              ].join('|'),
          day: day,
          rating: rating,
          title: text('Review Title'),
          body: text('Review Text'),
          language: text('Reviewer Language'),
          version: text('App Version Name'),
          reply: text('Developer Reply Text'),
        ),
      );
    }
    return records;
  }

  /// New, cancelled and active subscriptions per day and country, from
  /// `subscriptions_<package>_<product>_<month>_country.csv`.
  static List<SubscriptionRecord> parseSubscriptions(String csv, String appId) {
    final t = ReportTable.parse(
      csv,
      source: source,
      report: 'Subscriptions',
      separator: ',',
      required: const ['Date', 'Country', 'New Subscriptions', 'Cancelled Subscriptions', 'Active Subscriptions'],
    );
    final records = [
      for (final row in t.rows)
        SubscriptionRecord(
          appId: appId,
          channel: Channel.googlePlay,
          day: t.cell(row, 'Date'),
          country: _country(t.cell(row, 'Country')),
          newPaid: t.intCell(row, 'New Subscriptions'),
          cancelled: t.intCell(row, 'Cancelled Subscriptions'),
          activePaid: t.intCell(row, 'Active Subscriptions'),
        ),
    ];
    return sumByKey(records, (r) => r.key, (a, b) => a + b);
  }
}
