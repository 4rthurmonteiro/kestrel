import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import 'google_api.dart';

/// What Google says about one page, from the URL Inspection API. It
/// describes the version in Google's index, not the live page.
@immutable
class PageInspection {
  const PageInspection({required this.verdict, this.coverage, this.lastCrawlAt});

  /// `PASS` when the page is indexed; `NEUTRAL` or `FAIL` when it is not.
  final String verdict;

  /// Google's explanation, like "Crawled - currently not indexed".
  final String? coverage;
  final DateTime? lastCrawlAt;

  static const indexed = 'PASS';
}

/// Sends sitemaps and inspects pages with the Search Console API.
class SearchConsoleClient {
  SearchConsoleClient({required this.client, required this.tokens, required this.property}) {
    client.setRateLimit(host, const Duration(milliseconds: 300));
  }

  static const name = 'Google Search Console';
  static const host = 'searchconsole.googleapis.com';
  static const readScope = 'https://www.googleapis.com/auth/webmasters.readonly';

  /// Submitting a sitemap is the only thing that needs it.
  static const writeScope = 'https://www.googleapis.com/auth/webmasters';

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;

  /// Like `sc-domain:example.com` or `https://www.example.com/`.
  final String property;

  Future<void> submitSitemap(Uri sitemap) async {
    final url = Uri.parse(
      'https://$host/webmasters/v3/sites/${Uri.encodeComponent(property)}'
      '/sitemaps/${Uri.encodeComponent('$sitemap')}',
    );
    final request = http.Request('PUT', url)..headers['authorization'] = 'Bearer ${(await tokens.token()).reveal()}';
    final response = await client.fetch(request);
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw googleApiError(
      response,
      source: name,
      hint:
          'Submitting a sitemap needs the service account to have "Full" permission on the Search Console '
          'property $property (Settings, Users and permissions).',
    );
  }

  Future<PageInspection> inspect(String url) async {
    final response = await postGoogleJson(
      client,
      tokens,
      Uri.https(host, '/v1/urlInspection/index:inspect'),
      {'inspectionUrl': url, 'siteUrl': property},
      source: name,
      hint:
          'Add the service account email as a user of the Search Console property $property '
          '(Settings, Users and permissions), and check that the property covers $url.',
    );
    return parseInspection(response as Map<String, Object?>);
  }

  static PageInspection parseInspection(Map<String, Object?> response) {
    final result = response['inspectionResult'];
    final status = result is Map ? result['indexStatusResult'] : null;
    final fields = status is Map ? status : const <String, Object?>{};
    final crawled = fields['lastCrawlTime'];
    return PageInspection(
      verdict: fields['verdict'] as String? ?? 'VERDICT_UNSPECIFIED',
      coverage: fields['coverageState'] as String?,
      lastCrawlAt: crawled is String ? DateTime.tryParse(crawled) : null,
    );
  }
}
