import 'package:drift/drift.dart';

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import '../../performance/sync.dart';
import '../../storage/database.dart';
import '../source.dart';
import 'country_codes.dart';
import 'google_api.dart';

/// One row of a Search Console query: a query, page and country on a day.
class SearchQueryRecord {
  const SearchQueryRecord({
    required this.day,
    required this.query,
    required this.page,
    required this.country,
    required this.impressions,
    required this.clicks,
    required this.position,
  });

  final String day;
  final String query;
  final String page;
  final String country;
  final int impressions;
  final int clicks;
  final double position;
}

/// Website queries, clicks, impressions and positions from the Google
/// Search Console API. See docs/METRICS.md, section 6.
class SearchConsoleSync implements PerformanceSync {
  SearchConsoleSync({required this.client, required this.tokens, required this.property, this.pageSize = rowLimit}) {
    client.setRateLimit(host, const Duration(milliseconds: 300));
  }

  static const scope = 'https://www.googleapis.com/auth/webmasters.readonly';
  static const host = 'searchconsole.googleapis.com';

  /// The most rows the API returns per request.
  static const rowLimit = 25000;

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;

  /// Rows asked per request, at most [rowLimit].
  final int pageSize;

  /// Like `sc-domain:example.com` or `https://www.example.com/`.
  final String property;

  @override
  String get name => 'Google Search Console';

  Uri get _url => Uri.parse('https://$host/webmasters/v3/sites/${Uri.encodeComponent(property)}/searchAnalytics/query');

  @override
  Future<SyncResult> run(KestrelDatabase db, SyncWindow window, {void Function(String)? onProgress}) async {
    final records = <SearchQueryRecord>[];
    for (var start = 0; ; start += pageSize) {
      onProgress?.call('$name: $property${start == 0 ? '' : ', from row $start'}');
      final response = await postGoogleJson(
        client,
        tokens,
        _url,
        {
          'startDate': window.from,
          'endDate': window.to,
          'dimensions': ['date', 'query', 'page', 'country'],
          'type': 'web',
          'rowLimit': pageSize,
          'startRow': start,
        },
        source: name,
        hint:
            'Add the service account email as a user of the Search Console property $property '
            '(Settings, Users and permissions), and check that the property name matches exactly.',
      );
      final page = parse(response as Map<String, Object?>);
      records.addAll(page);
      if (page.length < pageSize) break;
    }
    await save(db, property, window.from, window.to, records);
    final notes = records.isEmpty
        ? const ['No Search Console data for these days yet. Search Console data comes in 2 to 3 days late.']
        : const <String>[];
    return SyncResult(name, rows: records.length, notes: notes);
  }

  /// Rows of a searchAnalytics.query answer, asked with the dimensions
  /// date, query, page and country.
  static List<SearchQueryRecord> parse(Map<String, Object?> response) => [
    for (final row in (response['rows'] as List? ?? const []).cast<Map<String, Object?>>()) _record(row),
  ];

  static SearchQueryRecord _record(Map<String, Object?> row) {
    final keys = (row['keys'] as List? ?? const []).map((k) => '$k').toList();
    if (keys.length < 4) throw SourceFormatException('Google Search Console', 'rows have fewer than 4 keys');
    int count(String field) => (row[field] as num? ?? 0).round();
    return SearchQueryRecord(
      day: keys[0],
      query: keys[1],
      page: keys[2],
      country: countryAlpha3To2[keys[3].toLowerCase()] ?? '',
      impressions: count('impressions'),
      clicks: count('clicks'),
      position: (row['position'] as num? ?? 0).toDouble(),
    );
  }

  /// Replaces the property's rows from [from] to [to] with [records].
  /// Rows of a country Search Console does not know are summed into one.
  static Future<void> save(
    KestrelDatabase db,
    String property,
    String from,
    String to,
    List<SearchQueryRecord> records,
  ) async {
    final merged = <(String, String, String, String), SearchQueryRecord>{};
    for (final r in records) {
      final key = (r.day, r.query, r.page, r.country);
      final old = merged[key];
      if (old == null) {
        merged[key] = r;
        continue;
      }
      final impressions = old.impressions + r.impressions;
      merged[key] = SearchQueryRecord(
        day: r.day,
        query: r.query,
        page: r.page,
        country: r.country,
        impressions: impressions,
        clicks: old.clicks + r.clicks,
        position: impressions == 0
            ? r.position
            : (old.position * old.impressions + r.position * r.impressions) / impressions,
      );
    }
    await db.transaction(() async {
      await (db.delete(
        db.searchQueries,
      )..where((q) => q.property.equals(property) & q.day.isBetweenValues(from, to))).go();
      await db.batch((b) {
        b.insertAll(db.searchQueries, [
          for (final r in merged.values)
            SearchQueriesCompanion.insert(
              property: property,
              day: r.day,
              query: r.query,
              page: r.page,
              country: r.country,
              impressions: r.impressions,
              clicks: r.clicks,
              position: r.position,
            ),
        ]);
      });
    });
  }
}
