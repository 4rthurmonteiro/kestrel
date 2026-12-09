import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import '../../performance/records.dart';
import '../../performance/reviews.dart';
import '../../performance/sync.dart';
import '../../storage/database.dart';
import '../source.dart';
import 'google_play_reports.dart';

/// Imports Google Play Console reports from the developer's Cloud Storage
/// bucket (`pubsite_prod_...`) with a service account that has read access
/// to it. Files are monthly and rewritten as the month goes on; each file is
/// imported again only when its Cloud Storage generation changes.
class GooglePlayReportsSync implements PerformanceSync {
  GooglePlayReportsSync({required this.client, required this.tokens, required this.bucket}) {
    client.setRateLimit(host, const Duration(milliseconds: 100));
  }

  static const scope = 'https://www.googleapis.com/auth/devstorage.read_only';
  static const host = 'storage.googleapis.com';

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;
  final String bucket;

  @override
  String get name => GooglePlayReports.source;

  Future<Map<String, String>> _auth() async => {'authorization': 'Bearer ${(await tokens.token()).reveal()}'};

  /// Every object under [prefix], name to generation.
  Future<Map<String, String>> list(String prefix) async {
    final out = <String, String>{};
    String? page;
    do {
      final url = Uri.https(host, '/storage/v1/b/$bucket/o', {
        'prefix': prefix,
        'fields': 'items(name,generation),nextPageToken',
        'pageToken': ?page,
      });
      final r = await client.fetch(http.Request('GET', url)..headers.addAll(await _auth()));
      _check(r);
      final body = jsonDecode(r.body) as Map<String, Object?>;
      for (final item in (body['items'] as List? ?? const []).cast<Map<String, Object?>>()) {
        out[item['name']! as String] = '${item['generation']}';
      }
      page = body['nextPageToken'] as String?;
    } while (page != null);
    return out;
  }

  Future<List<int>> download(String objectName) async {
    // Path segments encode the slashes in the object name as %2F, once.
    final url = Uri(
      scheme: 'https',
      host: host,
      pathSegments: ['storage', 'v1', 'b', bucket, 'o', objectName],
      queryParameters: {'alt': 'media'},
    );
    final r = await client.fetch(http.Request('GET', url)..headers.addAll(await _auth()));
    _check(r);
    return r.bodyBytes;
  }

  void _check(http.Response r) {
    if (r.statusCode == 200) return;
    if (r.statusCode == 401 || r.statusCode == 403 || r.statusCode == 404) {
      throw SourceException(
        name,
        'HTTP ${r.statusCode} on bucket $bucket. Check google_play.reports_bucket (Play Console, Manage account, '
        'Play apps reports, Copy Cloud Storage URI) and that the service account was invited in Play Console '
        'Users and permissions with access to financial data and reports.',
      );
    }
    throw SourceHttpException(name, r.statusCode);
  }

  /// `YYYYMM` months the window touches.
  static Set<String> months(SyncWindow window) => {for (final d in window.days) d.substring(0, 7).replaceAll('-', '')};

  @override
  Future<SyncResult> run(KestrelDatabase db, SyncWindow window, {void Function(String)? onProgress}) async {
    final apps = {
      for (final a in window.apps)
        if (a.playPackage != null) a.playPackage!: a.id,
    };
    if (apps.isEmpty) return SyncResult(name, notes: const ['No app has play_package.']);
    final wanted = months(window);
    var rows = 0;
    var files = 0;

    Future<void> each(
      String prefix,
      bool Function(String name) matches,
      Future<int> Function(String name, List<int> bytes) import,
    ) async {
      for (final MapEntry(key: object, value: generation) in (await list(prefix)).entries) {
        if (!matches(object)) continue;
        if (await db.importedVersion('google_play', object) == generation) continue;
        onProgress?.call('$name: $object');
        rows += await import(object, await download(object));
        await db.markImported('google_play', object, generation);
        files++;
      }
    }

    bool inWindow(String object) => wanted.any(object.contains);
    String? packageIn(String object) => apps.keys.where((p) => object.contains('_${p}_')).firstOrNull;

    await each('stats/store_performance/', (o) => inWindow(o) && packageIn(o) != null, (o, bytes) async {
      final appId = apps[packageIn(o)]!;
      final text = GooglePlayReports.decode(bytes);
      final records = o.endsWith('_country.csv')
          ? GooglePlayReports.parseStorePerformanceByCountry(text, appId)
          : o.endsWith('_traffic_source.csv')
          ? GooglePlayReports.parseStorePerformanceBySource(text, appId)
          : const <StoreMetricRecord>[];
      // Country rows are the per-country totals.
      await db.saveStoreMetrics(records);
      return records.length;
    });

    await each('stats/installs/', (o) => inWindow(o) && packageIn(o) != null && o.endsWith('_country.csv'), (
      o,
      bytes,
    ) async {
      final records = GooglePlayReports.parseInstallsByCountry(GooglePlayReports.decode(bytes), apps[packageIn(o)]!);
      await db.saveStoreMetrics(records);
      return records.length;
    });

    await each('sales/', (o) => inWindow(o) && o.endsWith('.zip'), (o, bytes) async {
      final records = GooglePlayReports.parseSales(GooglePlayReports.unzipFirst(bytes), apps);
      await db.saveRevenue(records);
      return records.length;
    });

    await each('reviews/', (o) => inWindow(o) && packageIn(o) != null, (o, bytes) async {
      final records = GooglePlayReports.parseReviews(GooglePlayReports.decode(bytes), apps[packageIn(o)]!);
      await db.saveReviews(records);
      return records.length;
    });

    // One file per subscription product: when any file of an app and month
    // changed, read them all and save the sum, so products add up.
    final subscriptionFiles = await list('financial-stats/subscriptions/');
    final changedGroups = <String>{};
    final groupOf = <String, String>{};
    for (final MapEntry(key: object, value: generation) in subscriptionFiles.entries) {
      final package = packageIn(object);
      if (package == null || !inWindow(object) || !object.endsWith('_country.csv')) continue;
      final month = wanted.firstWhere(object.contains);
      final group = '$package|$month';
      groupOf[object] = group;
      if (await db.importedVersion('google_play', object) != generation) changedGroups.add(group);
    }
    for (final group in changedGroups) {
      final package = group.split('|').first;
      final objects = [
        for (final e in groupOf.entries)
          if (e.value == group) e.key,
      ];
      final records = <SubscriptionRecord>[];
      for (final object in objects) {
        onProgress?.call('$name: $object');
        records.addAll(
          GooglePlayReports.parseSubscriptions(GooglePlayReports.decode(await download(object)), apps[package]!),
        );
      }
      final summed = sumByKey(records, (r) => r.key, (a, b) => a + b);
      await db.saveSubscriptions(summed);
      rows += summed.length;
      for (final object in objects) {
        await db.markImported('google_play', object, subscriptionFiles[object]!);
        files++;
      }
    }

    return SyncResult(
      name,
      rows: rows,
      notes: [if (files == 0) 'No new or changed report files for ${wanted.join(', ')}.'],
    );
  }
}
