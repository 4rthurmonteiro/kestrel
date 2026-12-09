import '../../campaigns/campaigns.dart';
import '../../model.dart';
import '../../performance/records.dart';
import '../../performance/reviews.dart';
import '../google_apis/country_codes.dart';

/// Parsers for App Store Connect report files. Columns are read by name, so
/// new or reordered columns do not break them; a missing column throws
/// [ReportFormatException]. Column names follow Apple's documentation:
/// https://developer.apple.com/help/app-store-connect/reference/
abstract final class AppStoreConnectReports {
  static const source = 'App Store Connect';

  static const discoveryReport = 'App Store Discovery and Engagement Standard';
  static const downloadsReport = 'App Downloads Standard';

  /// Detailed reports add Source Info and Campaign (the `ct` of a campaign
  /// link). Apple leaves out rows below its privacy thresholds, so campaign
  /// totals can be lower than the standard reports.
  static const discoveryDetailedReport = 'App Store Discovery and Engagement Detailed';
  static const downloadsDetailedReport = 'App Downloads Detailed';

  /// Product page views per campaign and day, from the detailed discovery
  /// report. Rows without a campaign are skipped.
  static List<CampaignResultRecord> parseCampaignPageViews(String tsv, Map<String, String> appIdsByAppleId) {
    final t = ReportTable.parse(
      tsv,
      source: source,
      report: discoveryDetailedReport,
      required: const ['Date', 'App Apple Identifier', 'Event', 'Campaign', 'Unique Counts'],
    );
    final records = <CampaignResultRecord>[];
    for (final row in t.rows) {
      final appId = appIdsByAppleId[t.cell(row, 'App Apple Identifier')];
      final campaign = t.cell(row, 'Campaign').trim();
      if (appId == null || campaign.isEmpty) continue;
      final productPage = !t.has('Page Type') || t.cell(row, 'Page Type').toLowerCase() == 'product page';
      if (t.cell(row, 'Event').toLowerCase() != 'page view' || !productPage) continue;
      records.add(
        CampaignResultRecord(
          appId: appId,
          campaign: campaign,
          channel: Channel.appStore,
          day: t.cell(row, 'Date'),
          pageViews: t.intCell(row, 'Unique Counts'),
        ),
      );
    }
    return sumByKey(records, (r) => r.key, (a, b) => a + b);
  }

  /// First-time downloads per campaign and day, from the detailed downloads
  /// report.
  static List<CampaignResultRecord> parseCampaignDownloads(String tsv, Map<String, String> appIdsByAppleId) {
    final t = ReportTable.parse(
      tsv,
      source: source,
      report: downloadsDetailedReport,
      required: const ['Date', 'App Apple Identifier', 'Download Type', 'Campaign', 'Counts'],
    );
    final records = <CampaignResultRecord>[];
    for (final row in t.rows) {
      final appId = appIdsByAppleId[t.cell(row, 'App Apple Identifier')];
      final campaign = t.cell(row, 'Campaign').trim();
      if (appId == null || campaign.isEmpty) continue;
      if (t.cell(row, 'Download Type').toLowerCase() != 'first-time download') continue;
      records.add(
        CampaignResultRecord(
          appId: appId,
          campaign: campaign,
          channel: Channel.appStore,
          day: t.cell(row, 'Date'),
          downloads: t.intCell(row, 'Counts'),
        ),
      );
    }
    return sumByKey(records, (r) => r.key, (a, b) => a + b);
  }

  /// Traffic source names in reports, to Kestrel's source keys.
  static String sourceKey(String sourceType) => switch (sourceType.toLowerCase()) {
    'app store search' => 'search',
    'app store browse' => 'browse',
    'web referrer' => 'web_referrer',
    'app referrer' => 'app_referrer',
    'institutional purchase' => 'institutional',
    'event notification' => 'event',
    '' || 'unavailable' => 'unavailable',
    _ => sourceType.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_'),
  };

  static String _country(String territory) =>
      RegExp(r'^[A-Za-z]{2}$').hasMatch(territory) ? territory.toLowerCase() : 'zz';

  /// Impressions (all events of type Impression) and product page views
  /// (unique devices that viewed the product page), per day, country and
  /// source.
  static List<StoreMetricRecord> parseDiscovery(String tsv, Map<String, String> appIdsByAppleId) {
    final t = ReportTable.parse(
      tsv,
      source: source,
      report: discoveryReport,
      required: const ['Date', 'App Apple Identifier', 'Event', 'Source Type', 'Territory', 'Counts', 'Unique Counts'],
    );
    final records = <StoreMetricRecord>[];
    for (final row in t.rows) {
      final appId = appIdsByAppleId[t.cell(row, 'App Apple Identifier')];
      if (appId == null) continue;
      final event = t.cell(row, 'Event').toLowerCase();
      final productPage = !t.has('Page Type') || t.cell(row, 'Page Type').toLowerCase() == 'product page';
      final isImpression = event == 'impression';
      final isPageView = event == 'page view' && productPage;
      if (!isImpression && !isPageView) continue;
      records.add(
        StoreMetricRecord(
          appId: appId,
          channel: Channel.appStore,
          day: t.cell(row, 'Date'),
          country: _country(t.cell(row, 'Territory')),
          source: sourceKey(t.cell(row, 'Source Type')),
          impressions: isImpression ? t.intCell(row, 'Counts') : null,
          pageViews: isPageView ? t.intCell(row, 'Unique Counts') : null,
        ),
      );
    }
    return withSourceTotals(records);
  }

  /// First-time downloads per day, country and source.
  static List<StoreMetricRecord> parseDownloads(String tsv, Map<String, String> appIdsByAppleId) {
    final t = ReportTable.parse(
      tsv,
      source: source,
      report: downloadsReport,
      required: const ['Date', 'App Apple Identifier', 'Download Type', 'Source Type', 'Territory', 'Counts'],
    );
    final records = <StoreMetricRecord>[];
    for (final row in t.rows) {
      final appId = appIdsByAppleId[t.cell(row, 'App Apple Identifier')];
      if (appId == null || t.cell(row, 'Download Type').toLowerCase() != 'first-time download') continue;
      records.add(
        StoreMetricRecord(
          appId: appId,
          channel: Channel.appStore,
          day: t.cell(row, 'Date'),
          country: _country(t.cell(row, 'Territory')),
          source: sourceKey(t.cell(row, 'Source Type')),
          downloads: t.intCell(row, 'Counts'),
        ),
      );
    }
    return withSourceTotals(records);
  }

  /// What a Product Type Identifier counts as, or null for rows that are
  /// not revenue (updates, re-downloads). See Apple's "Product type
  /// identifiers" reference.
  static RevenueKind? kindOf(String productType) {
    final t = productType.toUpperCase();
    if (t.startsWith('IAY') || t.startsWith('IA9') || t.startsWith('IAC')) return RevenueKind.subscription;
    if (t.startsWith('IA') || t.startsWith('FI')) return RevenueKind.inApp;
    if (t.startsWith('1') || t.startsWith('F1')) return RevenueKind.app;
    return null;
  }

  /// SKUs of apps, learned from app rows (whose Apple Identifier is the app
  /// id), to link in-app purchase rows through their Parent Identifier.
  static Map<String, String> learnSkus(String tsv, Map<String, String> appIdsByAppleId) {
    final t = ReportTable.parse(tsv, source: source, report: 'Sales', required: const ['SKU', 'Apple Identifier']);
    return {for (final row in t.rows) t.cell(row, 'SKU'): ?appIdsByAppleId[t.cell(row, 'Apple Identifier')]};
  }

  /// Units and revenue from the daily Sales Summary report (version 1_1).
  /// Customer Price and Developer Proceeds are per unit. Refunds have
  /// negative units and a negative Customer Price, so only the sign of the
  /// units counts. [skus] maps app SKUs to Kestrel app ids.
  static List<RevenueRecord> parseSales(String tsv, Map<String, String> appIdsByAppleId, Map<String, String> skus) {
    final t = ReportTable.parse(
      tsv,
      source: source,
      report: 'Sales',
      required: const [
        'SKU', 'Product Type Identifier', 'Units', 'Developer Proceeds', 'Begin Date', 'Customer Currency', //
        'Country Code', 'Currency of Proceeds', 'Apple Identifier', 'Customer Price', 'Parent Identifier',
      ],
    );
    final records = <RevenueRecord>[];
    for (final row in t.rows) {
      final kind = kindOf(t.cell(row, 'Product Type Identifier'));
      if (kind == null) continue;
      final appId = kind == RevenueKind.app
          ? appIdsByAppleId[t.cell(row, 'Apple Identifier')]
          : skus[t.cell(row, 'Parent Identifier')];
      if (appId == null) continue;
      final units = t.intCell(row, 'Units');
      records.add(
        RevenueRecord(
          appId: appId,
          channel: Channel.appStore,
          day: _isoDay(t.cell(row, 'Begin Date')),
          country: _country(t.cell(row, 'Country Code')),
          kind: kind,
          currency: t.cell(row, 'Customer Currency'),
          units: units,
          grossMicros: units * t.microsCell(row, 'Customer Price').abs(),
          proceedsMicros: units * t.microsCell(row, 'Developer Proceeds').abs(),
          proceedsCurrency: t.cell(row, 'Currency of Proceeds'),
          proceedsType: MetricType.official,
        ),
      );
    }
    return sumByKey(records, (r) => r.key, (a, b) => a + b);
  }

  /// Reviews from a page of the customer reviews endpoint.
  static List<ReviewRecord> parseReviews(Map<String, Object?> page, String appId) {
    final replies = {
      for (final i in (page['included'] as List? ?? const []).cast<Map<String, Object?>>())
        if (i['type'] == 'customerReviewResponses') i['id']: (i['attributes'] as Map?)?['responseBody'] as String?,
    };
    final records = <ReviewRecord>[];
    for (final review in (page['data'] as List? ?? const []).cast<Map<String, Object?>>()) {
      final a = review['attributes']! as Map<String, Object?>;
      final response = ((review['relationships'] as Map?)?['response'] as Map?)?['data'] as Map?;
      final created = DateTime.parse(a['createdDate']! as String).toUtc();
      records.add(
        ReviewRecord(
          appId: appId,
          channel: Channel.appStore,
          id: review['id']! as String,
          day: dayKey(created),
          rating: a['rating']! as int,
          title: a['title'] as String?,
          body: a['body'] as String?,
          author: a['reviewerNickname'] as String?,
          country: countryAlpha3To2[(a['territory'] as String? ?? '').toLowerCase()],
          reply: replies[response?['id']],
        ),
      );
    }
    return records;
  }

  /// Active subscriptions on [day] from the Subscription report (1_3).
  static List<SubscriptionRecord> parseActiveSubscriptions(
    String tsv,
    String day,
    Map<String, String> appIdsByAppleId,
  ) {
    final t = ReportTable.parse(
      tsv,
      source: source,
      report: 'Subscription',
      required: const ['App Apple ID', 'Country', 'Active Standard Price Subscriptions'],
    );
    final records = <SubscriptionRecord>[];
    for (final row in t.rows) {
      final appId = appIdsByAppleId[t.cell(row, 'App Apple ID')];
      if (appId == null) continue;
      records.add(
        SubscriptionRecord(
          appId: appId,
          channel: Channel.appStore,
          day: day,
          country: _country(t.cell(row, 'Country')),
          activePaid:
              t.intCell(row, 'Active Standard Price Subscriptions') +
              t.intCell(row, 'Active Pay Up Front Introductory Offer Subscriptions') +
              t.intCell(row, 'Active Pay As You Go Introductory Offer Subscriptions'),
          activeTrial: t.intCell(row, 'Active Free Trial Introductory Offer Subscriptions'),
        ),
      );
    }
    return sumByKey(records, (r) => r.key, (a, b) => a + b);
  }

  /// New, trial, converted and cancelled subscriptions from the
  /// Subscription Event report (1_3).
  static List<SubscriptionRecord> parseSubscriptionEvents(String tsv, Map<String, String> appIdsByAppleId) {
    final t = ReportTable.parse(
      tsv,
      source: source,
      report: 'Subscription Event',
      required: const ['Event Date', 'Event', 'App Apple ID', 'Country', 'Quantity'],
    );
    final records = <SubscriptionRecord>[];
    for (final row in t.rows) {
      final appId = appIdsByAppleId[t.cell(row, 'App Apple ID')];
      if (appId == null) continue;
      final event = t.cell(row, 'Event').toLowerCase();
      final offer = t.cell(row, 'Subscription Offer Type').toLowerCase();
      final n = t.intCell(row, 'Quantity');
      final isTrial = event == 'start introductory offer' && (offer.isEmpty || offer.contains('free'));
      final record = SubscriptionRecord(
        appId: appId,
        channel: Channel.appStore,
        day: t.cell(row, 'Event Date'),
        country: _country(t.cell(row, 'Country')),
        newPaid: event == 'subscribe' ? n : 0,
        newTrial: isTrial ? n : 0,
        trialConverted: event == 'paid subscription from introductory offer' ? n : 0,
        cancelled: event == 'cancel' ? n : 0,
      );
      records.add(record);
    }
    return sumByKey(records, (r) => r.key, (a, b) => a + b);
  }

  /// "12/01/2026" (as in sales reports) or "2026-12-01" to "2026-12-01".
  static String _isoDay(String date) {
    final us = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(date);
    return us == null ? date : '${us[3]}-${us[1]}-${us[2]}';
  }
}
