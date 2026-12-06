import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../http/kestrel_http_client.dart';
import '../../model.dart';
import '../source.dart';

/// Google Search keyword suggestions, for website keyword research.
///
/// Uses the public endpoint browsers call for search suggestions. The
/// language and country change the suggestions.
class GoogleAutocompleteSource implements AutocompleteSource {
  GoogleAutocompleteSource(this.client, {this.cacheFor = const Duration(days: 1)}) {
    client.setRateLimit(host, const Duration(milliseconds: 500));
  }

  static const name = 'Google';
  static const host = 'suggestqueries.google.com';

  final KestrelHttpClient client;
  final Duration cacheFor;

  @override
  Channel get channel => Channel.google;

  @override
  Future<List<String>> suggest(String prefix, String country) async {
    final url = Uri.https(host, '/complete/search', {
      'client': 'firefox',
      'q': prefix,
      'hl': languageFor(country),
      'gl': country,
      'ie': 'utf-8',
      'oe': 'utf-8',
    });
    final response = await client.getCached(url, cacheFor: cacheFor);
    if (response.statusCode != 200) throw SourceHttpException(name, response.statusCode);
    return parse(_decode(response));
  }

  /// Reads `["prefix", ["suggestion", ...], ...]`.
  static List<String> parse(String body) {
    final Object? json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      throw SourceFormatException(name, 'suggestions are not JSON');
    }
    if (json is! List || json.length < 2 || json[1] is! List) {
      throw SourceFormatException(name, 'suggestions have an unexpected shape');
    }
    return [
      for (final s in json[1] as List)
        if (s is String && s.trim().isNotEmpty) normalizeKeyword(s),
    ];
  }

  /// Uses the charset from the response, since some locales answer in
  /// Latin-1 when not told otherwise.
  static String _decode(http.Response response) {
    final type = response.headers['content-type'] ?? '';
    final charset = RegExp(r'charset=([\w-]+)', caseSensitive: false).firstMatch(type)?.group(1)?.toLowerCase();
    if (charset == 'iso-8859-1' || charset == 'latin1') return latin1.decode(response.bodyBytes);
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }
}
