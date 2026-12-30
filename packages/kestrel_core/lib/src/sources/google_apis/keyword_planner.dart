import 'dart:math';

import '../../auth/access_tokens.dart';
import '../../credentials/credential_store.dart';
import '../../http/kestrel_http_client.dart';
import '../../research/official_popularity.dart';
import '../source.dart';
import 'country_codes.dart';
import 'google_api.dart';

/// Popularity from Google search volume: Keyword Planner's average monthly
/// searches over the last 12 months, on a log scale.
///
/// ```
/// popularity = clamp(round(20 × log10(searches + 1)), 0, 100)
/// ```
///
/// 10 searches a month is 21, 1,000 is 60, 100,000 or more is 100.
int searchVolumePopularity(int searches) => (20 * log(max(searches, 0) + 1) / ln10).round().clamp(0, 100);

/// Average monthly Google searches from the Google Ads API Keyword Planner
/// (`generateKeywordHistoricalMetrics`). Optional: it needs a Google Ads
/// account and a Google Cloud project with Google Ads API access at Basic
/// level or higher. Without it, Google keywords keep Kestrel's estimate.
class KeywordPlannerSource implements PopularitySource, KeywordIdeaSource {
  KeywordPlannerSource({
    required this.client,
    required this.tokens,
    required String customerId,
    String? loginCustomerId,
    this.developerToken,
  }) : customerId = digitsOnly(customerId),
       loginCustomerId = loginCustomerId == null || loginCustomerId.trim().isEmpty
           ? null
           : digitsOnly(loginCustomerId) {
    client.setRateLimit(host, const Duration(seconds: 1));
  }

  static const scope = 'https://www.googleapis.com/auth/adwords';
  static const host = 'googleads.googleapis.com';

  /// The Google Ads API version. Google keeps each version about a year.
  static const apiVersion = 'v26';
  static const name = 'Google Ads Keyword Planner';
  static const keywordsPerRequest = 1000;

  /// The most seeds Google takes in one request for ideas.
  static const seedsPerRequest = 20;

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;

  /// The Google Ads account to plan with, 10 digits.
  final String customerId;

  /// The manager account, when access to [customerId] comes through one.
  final String? loginCustomerId;

  /// Google no longer requires developer tokens, but still accepts them.
  final Secret? developerToken;

  @override
  String get label => 'Google Ads Keyword Planner monthly searches (log scale)';

  /// `123-456-7890` to `1234567890`.
  static String digitsOnly(String id) => id.replaceAll(RegExp(r'[^0-9]'), '');

  /// The country target, like `geoTargetConstants/2076` for Brazil.
  static String geoTarget(String country) {
    final numeric = countryNumeric[country.toLowerCase()];
    if (numeric == null) throw SourceException(name, 'unknown country "$country"');
    return 'geoTargetConstants/${2000 + numeric}';
  }

  Map<String, Object?> requestBody(List<String> keywords, String country) => {
    'keywords': keywords,
    'geoTargetConstants': [geoTarget(country)],
    'keywordPlanNetwork': 'GOOGLE_SEARCH',
    'includeAdultKeywords': false,
  };

  /// Reads `results[]`. Close variants Google folded into a result get its
  /// numbers too.
  static Map<String, OfficialPopularity> parseResults(Object? json) {
    final results = json is Map ? json['results'] : null;
    if (json is! Map) throw SourceFormatException(name, 'the answer is not an object');
    final out = <String, OfficialPopularity>{};
    for (final r in results is List ? results : const []) {
      if (r is! Map) continue;
      final metrics = r['keywordMetrics'];
      // int64 values come as strings in JSON. No metrics means no data.
      final raw = metrics is Map ? metrics['avgMonthlySearches'] : null;
      final searches = raw is num ? raw.toInt() : int.tryParse('${raw ?? ''}');
      if (searches == null) continue;
      final popularity = OfficialPopularity(
        searchVolumePopularity(searches),
        searchVolume: searches,
        period: 'last 12 months',
      );
      for (final text in [r['text'], ...(r['closeVariants'] is List ? r['closeVariants'] as List : const [])]) {
        if (text is String) out.putIfAbsent(normalizeKeyword(text), () => popularity);
      }
    }
    return out;
  }

  @override
  Future<Map<String, OfficialPopularity>> popularity(List<String> keywords, String country) async {
    final terms = {for (final k in keywords) normalizeKeyword(k)}.where((k) => k.isNotEmpty).toList();
    final found = <String, OfficialPopularity>{};
    for (var i = 0; i < terms.length; i += keywordsPerRequest) {
      final chunk = terms.sublist(i, min(i + keywordsPerRequest, terms.length));
      found.addAll(parseResults(await _post('generateKeywordHistoricalMetrics', requestBody(chunk, country))));
    }
    return {
      for (final t in terms)
        if (found[t] != null) t: found[t]!,
    };
  }

  /// Keywords Google relates to [seeds] (`generateKeywordIdeas`), including
  /// ones that share no word with them. Ideas without a volume are left out.
  @override
  Future<List<String>> ideas(List<String> seeds, String country, {int limit = 20}) async {
    final terms = {for (final s in seeds) normalizeKeyword(s)}.where((s) => s.isNotEmpty).toList();
    final volumes = <String, int>{};
    for (var i = 0; i < terms.length; i += seedsPerRequest) {
      final json = await _post('generateKeywordIdeas', {
        'keywordSeed': {'keywords': terms.sublist(i, min(i + seedsPerRequest, terms.length))},
        'geoTargetConstants': [geoTarget(country)],
        'keywordPlanNetwork': 'GOOGLE_SEARCH',
        'includeAdultKeywords': false,
        'pageSize': 1000,
      });
      volumes.addAll(parseIdeas(json));
    }
    final ranked = volumes.entries.where((e) => !terms.contains(e.key)).toList()
      ..sort((a, b) {
        final byVolume = b.value.compareTo(a.value);
        return byVolume != 0 ? byVolume : a.key.compareTo(b.key);
      });
    return [for (final e in ranked.take(limit)) e.key];
  }

  /// Monthly searches per idea.
  static Map<String, int> parseIdeas(Object? json) {
    if (json is! Map) throw SourceFormatException(name, 'the answer is not an object');
    final results = json['results'];
    final out = <String, int>{};
    for (final r in results is List ? results : const []) {
      if (r is! Map || r['text'] is! String) continue;
      final metrics = r['keywordIdeaMetrics'];
      final searches = int.tryParse('${metrics is Map ? metrics['avgMonthlySearches'] : null}');
      if (searches != null && searches > 0) out[normalizeKeyword(r['text'] as String)] = searches;
    }
    return out;
  }

  Future<Object?> _post(String method, Map<String, Object?> body) => postGoogleJson(
    client,
    tokens,
    Uri.https(host, '/$apiVersion/customers/$customerId:$method'),
    body,
    source: name,
    hint:
        'Check google_ads.customer_id, that the signed-in user can open that account (add '
        'google_ads.login_customer_id for a manager account), and that your Google Cloud project has Google Ads '
        'API access at Basic level or higher.',
    headers: {
      'login-customer-id': ?loginCustomerId,
      if (developerToken case final token? when !token.isEmpty) 'developer-token': token.reveal(),
    },
    cacheFor: const Duration(days: 7),
  );
}
