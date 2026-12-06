import '../../config/config.dart';
import '../../performance/records.dart';
import '../../performance/sync.dart';
import '../../storage/database.dart';
import 'app_store_connect_client.dart';
import 'app_store_connect_reports.dart';

/// Pulls store funnel analytics, sales and subscriptions from App Store
/// Connect. See docs/METRICS.md, sections 2 and 3.
class AppStoreConnectSync implements PerformanceSync {
  AppStoreConnectSync(this.api, {this.vendorNumber});

  final AppStoreConnectClient api;

  /// Needed for sales and subscription reports. From App Store Connect,
  /// Payments and Financial Reports, top left.
  final String? vendorNumber;

  @override
  String get name => AppStoreConnectClient.name;

  @override
  Future<SyncResult> run(KestrelDatabase db, SyncWindow window, {void Function(String)? onProgress}) async {
    final apps = window.apps.where((a) => a.onAppStore).toList();
    if (apps.isEmpty) return SyncResult(name, notes: const ['No app has app_store_id.']);
    final byAppleId = {for (final a in apps) a.appStoreId!: a.id};
    var rows = 0;
    final notes = <String>[];

    for (final app in apps) {
      onProgress?.call('$name: analytics for ${app.id}');
      final (written, note) = await _analytics(db, app, byAppleId);
      rows += written;
      if (note != null) notes.add(note);
    }

    final vendor = vendorNumber;
    if (vendor == null) {
      notes.add('Sales skipped: set app_store_connect.vendor_number in the credentials file.');
    } else {
      rows += await _sales(db, window, vendor, apps, byAppleId, onProgress);
    }
    return SyncResult(name, rows: rows, notes: notes);
  }

  Future<(int, String?)> _analytics(KestrelDatabase db, AppConfig app, Map<String, String> byAppleId) async {
    final (requestId, created) = await api.ongoingReportRequest(app.appStoreId!);
    if (created) {
      return (
        0,
        'Requested App Store analytics reports for ${app.id}. Apple starts producing them in 1 to 2 days; '
            'the next sync imports them.',
      );
    }
    var rows = 0;
    for (final (category, report, parse) in [
      ('APP_STORE_ENGAGEMENT', AppStoreConnectReports.discoveryReport, AppStoreConnectReports.parseDiscovery),
      ('COMMERCE', AppStoreConnectReports.downloadsReport, AppStoreConnectReports.parseDownloads),
    ]) {
      final reportId = (await api.reports(requestId, category))[report];
      if (reportId == null) continue;
      final instances = await api.dailyInstances(reportId);
      for (final MapEntry(key: date, value: instanceId) in instances.entries) {
        final fileName = '$report/$date';
        if (await db.importedVersion('app_store_connect', fileName) == instanceId) continue;
        for (final text in await api.segmentTexts(instanceId)) {
          final records = parse(text, byAppleId);
          await db.saveStoreMetrics(records);
          rows += records.length;
        }
        await db.markImported('app_store_connect', fileName, instanceId);
      }
    }
    return (rows, null);
  }

  Future<int> _sales(
    KestrelDatabase db,
    SyncWindow window,
    String vendor,
    List<AppConfig> apps,
    Map<String, String> byAppleId,
    void Function(String)? onProgress,
  ) async {
    final skus = {
      for (final a in apps)
        if (a.appStoreSku != null) a.appStoreSku!: a.id,
    };
    final wantsSubscriptions = apps.any((a) => a.monetization.contains(Monetization.subscription));
    var rows = 0;
    for (final day in window.days) {
      onProgress?.call('$name: sales $day');
      final sales = await api.salesReport(vendorNumber: vendor, reportType: 'SALES', version: '1_1', day: day);
      if (sales != null) {
        skus.addAll(AppStoreConnectReports.learnSkus(sales, byAppleId));
        final records = AppStoreConnectReports.parseSales(sales, byAppleId, skus);
        await db.saveRevenue(records);
        rows += records.length;
      }
      if (!wantsSubscriptions) continue;
      final active = await api.salesReport(vendorNumber: vendor, reportType: 'SUBSCRIPTION', version: '1_3', day: day);
      final events = await api.salesReport(
        vendorNumber: vendor,
        reportType: 'SUBSCRIPTION_EVENT',
        version: '1_3',
        day: day,
      );
      final subscriptions = [
        if (active != null) ...AppStoreConnectReports.parseActiveSubscriptions(active, day, byAppleId),
        if (events != null) ...AppStoreConnectReports.parseSubscriptionEvents(events, byAppleId),
      ];
      await db.saveSubscriptions(subscriptions);
      rows += subscriptions.length;
    }
    return rows;
  }
}
