import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import '../../model.dart';
import '../../research/official_popularity.dart';
import '../source.dart';

/// Official App Store search popularity from the Apple Ads Platform API
/// search term popularity insights: `searchPopularity1to100`, across all
/// genres in a country, per week. Needs an Apple Ads account; Apple lists
/// only terms with enough searches, so a term it does not list keeps
/// Kestrel's estimate.
class AppleAdsPopularitySource implements PopularitySource {
  AppleAdsPopularitySource({
    required this.client,
    required this.tokens,
    required this.adAccountId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    client.setRateLimit(host, const Duration(milliseconds: 500));
  }

  static const host = 'api.ads.apple.com';
  static const path = '/v1/insights/apps/search-term-popularity/query';
  static const name = 'Apple Ads';

  /// Terms per request, and rows per page.
  static const termsPerRequest = 100;
  static const pageSize = 1000;

  /// Weeks asked for, so a term still shows when the latest week is late.
  static const weeks = 4;

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;
  final String adAccountId;
  final DateTime Function() _clock;

  @override
  String get label => 'Apple Ads search popularity';

  /// The last [weeks] complete Sunday to Saturday weeks, in UTC, before
  /// [now].
  static ({String start, String end}) weekRange(DateTime now) {
    final today = DateTime.utc(now.toUtc().year, now.toUtc().month, now.toUtc().day);
    // DateTime.saturday is 6. A Saturday is not over yet, so go a week back.
    var back = (today.weekday - DateTime.saturday) % 7;
    if (back == 0) back = 7;
    final end = today.subtract(Duration(days: back));
    final start = end.subtract(const Duration(days: weeks * 7 - 1));
    return (start: dayKey(start), end: dayKey(end));
  }

  /// The request body for [terms] in [country], page at [offset].
  Map<String, Object?> requestBody(List<String> terms, String country, int offset) {
    final range = weekRange(_clock());
    return {
      'filters': [
        {'field': 'countryOrRegion', 'operator': 'EQUALS', 'value': country.toUpperCase()},
        {'field': 'searchTerm', 'operator': 'IN', 'value': terms},
      ],
      'timeRange': {'start': range.start, 'end': range.end, 'granularity': 'WEEKLY_SUN_SAT'},
      'sorting': [
        {'field': 'searchTerm', 'order': 'ASC'},
      ],
      'pagination': {'offset': offset, 'pageSize': pageSize},
    };
  }

  /// Keeps each term's latest week. A term listed in several genres has the
  /// same all-genre popularity in each; the highest is kept to be safe.
  static Map<String, OfficialPopularity> parseRows(Iterable<Object?> rows) {
    final latest = <String, ({String week, int value})>{};
    for (final row in rows) {
      if (row is! Map) continue;
      final term = row['searchTerm'];
      if (term is! String) continue;
      final value = switch (row['searchPopularity1to100']) {
        final num v => v.round(),
        _ => switch (row['searchPopularity1to5']) {
          final num v => (v * 20).round(),
          _ => null,
        },
      };
      if (value == null) continue;
      final week = '${row['week'] ?? row['month'] ?? ''}';
      final key = normalizeKeyword(term);
      final seen = latest[key];
      if (seen == null || week.compareTo(seen.week) > 0 || (week == seen.week && value > seen.value)) {
        latest[key] = (week: week, value: value);
      }
    }
    return {
      for (final MapEntry(:key, :value) in latest.entries)
        key: OfficialPopularity(value.value.clamp(1, 100), period: value.week.isEmpty ? null : 'week of ${value.week}'),
    };
  }

  @override
  Future<Map<String, OfficialPopularity>> popularity(List<String> keywords, String country) async {
    final terms = {for (final k in keywords) normalizeKeyword(k)}.where((k) => k.isNotEmpty).toList();
    final rows = <Object?>[];
    for (var i = 0; i < terms.length; i += termsPerRequest) {
      final chunk = terms.sublist(i, (i + termsPerRequest).clamp(0, terms.length));
      for (var offset = 0; ; offset += pageSize) {
        final page = await _query(requestBody(chunk, country, offset));
        rows.addAll(page);
        if (page.length < pageSize) break;
      }
    }
    final found = parseRows(rows);
    return {
      for (final t in terms)
        if (found[t] != null) t: found[t]!,
    };
  }

  Future<List<Object?>> _query(Map<String, Object?> body) async {
    final request = http.Request('POST', Uri.https(host, path))
      ..headers['authorization'] = 'Bearer ${(await tokens.token()).reveal()}'
      ..headers['x-ap-context'] = 'adAccountId=$adAccountId'
      ..headers['content-type'] = 'application/json'
      ..body = jsonEncode(body);
    final response = await client.fetch(request, cacheFor: const Duration(hours: 12));
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw SourceException(name, 'HTTP ${response.statusCode}, not JSON');
    }
    if (response.statusCode != 200) {
      final access = response.statusCode == 401 || response.statusCode == 403;
      final hint = access ? '. Check apple_ads.ad_account_id and that the API user can read this ad account.' : '';
      throw SourceException(name, '${'HTTP ${response.statusCode} ${errorMessage(json)}'.trim()}$hint');
    }
    final result = json is Map ? json['result'] : null;
    final rows = result is Map ? result['rows'] : null;
    if (rows is! List) throw SourceFormatException(name, 'the answer has no result.rows');
    return rows;
  }

  /// Apple's error messages, without anything from the request.
  static String errorMessage(Object? json) {
    if (json is! Map) return '';
    final error = json['error'];
    final errors = error is Map ? error['errors'] : json['errors'];
    if (errors is List) {
      return errors.map((e) => e is Map ? '${e['messageCode'] ?? ''} ${e['message'] ?? ''}'.trim() : '$e').join('; ');
    }
    if (error is Map) return '${error['code'] ?? ''} ${error['message'] ?? ''}'.trim();
    return error == null ? '' : '$error';
  }
}
