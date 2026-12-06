import 'package:drift/drift.dart';

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import '../../performance/sync.dart';
import '../../storage/database.dart';
import '../source.dart';
import 'google_api.dart';

/// One day of ad earnings for an app in a country.
typedef AdRow = ({String appId, String day, String country, int earningsMicros, String currency, int impressions});

/// Estimated ad earnings and impressions from the AdMob API network report.
/// Earnings are AdMob's estimate, in the account's currency, already net of
/// Google's share. See docs/METRICS.md, section Free apps: ads.
class AdMobSync implements PerformanceSync {
  AdMobSync({required this.client, required this.tokens, required this.publisherId}) {
    client.setRateLimit(host, const Duration(milliseconds: 500));
  }

  static const scope = 'https://www.googleapis.com/auth/admob.readonly';
  static const host = 'admob.googleapis.com';

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;

  /// Like `pub-1234567890123456`.
  final String publisherId;

  @override
  String get name => 'AdMob';

  /// Parses the streamed report: a JSON list of `header`, `row` and `footer`
  /// objects. [appIdsByAdMobId] maps `ca-app-pub-...~...` ids to app ids.
  static List<AdRow> parseReport(Object? json, Map<String, String> appIdsByAdMobId) {
    if (json is! List) throw SourceFormatException('AdMob', 'the network report is not a list');
    var currency = 'USD';
    final rows = <AdRow>[];
    for (final item in json.cast<Map<String, Object?>>()) {
      final header = item['header'];
      if (header is Map) {
        final code = (header['localizationSettings'] as Map?)?['currencyCode'];
        if (code is String) currency = code;
      }
      final row = item['row'];
      if (row is! Map) continue;
      final dims = row['dimensionValues'] as Map;
      final metrics = row['metricValues'] as Map;
      final appId = appIdsByAdMobId[(dims['APP'] as Map?)?['value']];
      if (appId == null) continue;
      final country = ((dims['COUNTRY'] as Map?)?['value'] as String? ?? '').toLowerCase();
      rows.add((
        appId: appId,
        day: googleDay((dims['DATE']! as Map)['value']! as String),
        country: RegExp(r'^[a-z]{2}$').hasMatch(country) ? country : 'zz',
        earningsMicros: int.tryParse('${(metrics['ESTIMATED_EARNINGS'] as Map?)?['microsValue']}') ?? 0,
        currency: currency,
        impressions: int.tryParse('${(metrics['IMPRESSIONS'] as Map?)?['integerValue']}') ?? 0,
      ));
    }
    return rows;
  }

  @override
  Future<SyncResult> run(KestrelDatabase db, SyncWindow window, {void Function(String)? onProgress}) async {
    final byAdMobId = {
      for (final app in window.apps)
        for (final id in app.admobAppIds) id: app.id,
    };
    if (byAdMobId.isEmpty) return SyncResult(name, notes: const ['No app has admob_app_ids.']);
    onProgress?.call('$name: ${window.from} to ${window.to}');
    final json = await postGoogleJson(
      client,
      tokens,
      Uri.https(host, '/v1/accounts/$publisherId/networkReport:generate'),
      {
        'reportSpec': {
          'dateRange': {'startDate': googleDate(window.from), 'endDate': googleDate(window.to)},
          'dimensions': ['DATE', 'APP', 'COUNTRY'],
          'metrics': ['ESTIMATED_EARNINGS', 'IMPRESSIONS'],
          'dimensionFilters': [
            {
              'dimension': 'APP',
              'matchesAny': {'values': byAdMobId.keys.toList()},
            },
          ],
        },
      },
      source: name,
      hint: 'Run "kestrel auth admob" again, and check admob.publisher_id (AdMob, Settings, Account information).',
    );
    final rows = parseReport(json, byAdMobId);
    await db.batch((b) {
      for (final r in rows) {
        b.insert(
          db.adRevenues,
          AdRevenuesCompanion.insert(
            appId: r.appId,
            day: r.day,
            country: r.country,
            earningsMicros: r.earningsMicros,
            currency: r.currency,
            impressions: Value(r.impressions),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
    return SyncResult(name, rows: rows.length);
  }
}
