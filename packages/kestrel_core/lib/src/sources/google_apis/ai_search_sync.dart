import 'package:drift/drift.dart';

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import '../../performance/sync.dart';
import '../../storage/database.dart';
import '../source.dart';
import 'country_codes.dart';
import 'google_api.dart';
import 'search_console_client.dart';

/// Impressions and clicks of the website's pages in Google's generative AI
/// features, from the Search Console API. See docs/METRICS.md, section 6.
class AiSearchSync implements PerformanceSync {
  AiSearchSync({required this.client, required this.tokens, required this.property, this.pageSize = 25000}) {
    client.setRateLimit(SearchConsoleClient.host, const Duration(milliseconds: 300));
  }

  /// The first day Google has this data for.
  static const firstDay = '2026-05-18';

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;
  final String property;

  /// Rows asked per request, at most 25,000.
  final int pageSize;

  @override
  String get name => 'Google AI answers';

  @override
  Future<SyncResult> run(KestrelDatabase db, SyncWindow window, {void Function(String)? onProgress}) async {
    if (window.to.compareTo(firstDay) < 0) {
      return SyncResult(name, notes: const ['Google has no AI answers data before $firstDay.']);
    }
    final from = window.from.compareTo(firstDay) < 0 ? firstDay : window.from;
    // Countries Search Console does not know are summed into one.
    final totals = <(String, String, String), (int, int)>{};
    for (var start = 0; ; start += pageSize) {
      onProgress?.call('$name: $property${start == 0 ? '' : ', from row $start'}');
      final response = await postGoogleJson(
        client,
        tokens,
        Uri.parse(
          'https://${SearchConsoleClient.host}/webmasters/v3/sites/${Uri.encodeComponent(property)}'
          '/searchAnalytics/query',
        ),
        {
          'startDate': from,
          'endDate': window.to,
          'dimensions': ['date', 'page', 'country'],
          'type': 'web',
          'scope': 'generativeAi',
          'rowLimit': pageSize,
          'startRow': start,
        },
        source: name,
        hint:
            'Add the service account email as a user of the Search Console property $property '
            '(Settings, Users and permissions), and check that the property name matches exactly.',
      ) as Map<String, Object?>;
      final rows = (response['rows'] as List? ?? const []).cast<Map<String, Object?>>();
      for (final row in rows) {
        final keys = (row['keys'] as List? ?? const []).map((k) => '$k').toList();
        if (keys.length < 3) throw SourceFormatException(name, 'rows have fewer than 3 keys');
        final key = (keys[0], keys[1], countryAlpha3To2[keys[2].toLowerCase()] ?? '');
        final (impressions, clicks) = totals[key] ?? (0, 0);
        int count(String field) => (row[field] as num? ?? 0).round();
        totals[key] = (impressions + count('impressions'), clicks + count('clicks'));
      }
      if (rows.length < pageSize) break;
    }
    await db.transaction(() async {
      await (db.delete(
        db.aiSearchPages,
      )..where((r) => r.property.equals(property) & r.day.isBetweenValues(from, window.to))).go();
      await db.batch((b) {
        b.insertAll(db.aiSearchPages, [
          for (final MapEntry(key: (day, page, country), value: (impressions, clicks)) in totals.entries)
            AiSearchPagesCompanion.insert(
              property: property,
              day: day,
              page: page,
              country: country,
              impressions: impressions,
              clicks: clicks,
            ),
        ]);
      });
    });
    return SyncResult(
      name,
      rows: totals.length,
      notes: totals.isEmpty
          ? const ['No page appeared in Google AI answers on these days, or the data is not in yet.']
          : const [],
    );
  }
}
