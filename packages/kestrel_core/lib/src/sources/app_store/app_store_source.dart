import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../../http/kestrel_http_client.dart';
import '../../model.dart';
import '../source.dart';

/// App Store keyword suggestions and search results.
///
/// - Suggestions come from the public search hints endpoint the App Store
///   uses as you type. The country is chosen with a storefront id.
/// - Search results come from the iTunes Search API, a public API.
///
/// See docs/ARCHITECTURE.md, section Integrations.
class AppStoreSource implements AutocompleteSource, StoreSearchSource, RankingSource {
  AppStoreSource(this.client, {this.cacheFor = const Duration(days: 1)}) {
    client
      ..setRateLimit(hintsHost, const Duration(milliseconds: 500))
      // The iTunes Search API allows about 20 calls per minute.
      ..setRateLimit(searchHost, const Duration(seconds: 3));
  }

  static const name = 'App Store';
  static const hintsHost = 'search.itunes.apple.com';
  static const searchHost = 'itunes.apple.com';

  final KestrelHttpClient client;
  final Duration cacheFor;

  @override
  Channel get channel => Channel.appStore;

  /// App Store storefront ids per country.
  static const storefronts = {
    'ar': 143505,
    'at': 143445,
    'au': 143460,
    'be': 143446,
    'br': 143503,
    'ca': 143455,
    'ch': 143459,
    'cl': 143483,
    'co': 143501,
    'de': 143443,
    'dk': 143458,
    'es': 143454,
    'fi': 143447,
    'fr': 143442,
    'gb': 143444,
    'ie': 143449,
    'in': 143467,
    'it': 143450,
    'jp': 143462,
    'kr': 143466,
    'mx': 143468,
    'nl': 143452,
    'no': 143457,
    'nz': 143461,
    'pe': 143507,
    'pl': 143478,
    'pt': 143453,
    'se': 143456,
    'tr': 143480,
    'us': 143441,
  };

  static int storefrontFor(String country) {
    final id = storefronts[country];
    if (id == null) {
      throw ArgumentError.value(
        country,
        'country',
        'no App Store storefront known. Supported: ${storefronts.keys.join(', ')}',
      );
    }
    return id;
  }

  @override
  Future<List<String>> suggest(String prefix, String country) async {
    final url = Uri.https(hintsHost, '/WebObjects/MZSearchHints.woa/wa/hints', {
      'clientApplication': 'Software',
      'term': prefix,
    });
    final response = await client.getCached(
      url,
      headers: {'X-Apple-Store-Front': '${storefrontFor(country)},29'},
      cacheFor: cacheFor,
    );
    _check(response);
    return parseHints(utf8.decode(response.bodyBytes));
  }

  /// Reads the terms from a search hints plist.
  static List<String> parseHints(String body) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(body);
    } on XmlException catch (e) {
      throw SourceFormatException(name, 'search hints are not valid XML (${e.message})');
    }
    final root = doc.findAllElements('dict').firstOrNull;
    if (root == null) throw SourceFormatException(name, 'search hints have no dict');
    final hints = _value(root, 'hints');
    if (hints == null || hints.name.local != 'array') {
      throw SourceFormatException(name, 'search hints have no hints array');
    }
    final terms = <String>[];
    for (final hint in hints.childElements.where((e) => e.name.local == 'dict')) {
      final term = _value(hint, 'term');
      if (term != null && term.innerText.trim().isNotEmpty) terms.add(normalizeKeyword(term.innerText));
    }
    return terms;
  }

  /// The value element that follows `<key>name</key>` in a plist dict.
  static XmlElement? _value(XmlElement dict, String key) {
    final children = dict.childElements.toList();
    for (var i = 0; i < children.length - 1; i++) {
      if (children[i].name.local == 'key' && children[i].innerText == key) return children[i + 1];
    }
    return null;
  }

  @override
  Future<List<StoreApp>> search(String keyword, String country, {int limit = 10}) async {
    storefrontFor(country); // Validates the country.
    final url = Uri.https(searchHost, '/search', {
      'term': keyword,
      'country': country,
      'entity': 'software',
      'limit': '$limit',
    });
    final response = await client.getCached(url, cacheFor: cacheFor);
    _check(response);
    return parseSearch(utf8.decode(response.bodyBytes)).take(limit).toList();
  }

  /// The iTunes Search API returns at most 200 results. Its order is close
  /// to, but not always the same as, the App Store app's own search.
  @override
  int get rankingDepth => 200;

  @override
  Future<List<String>> rankedIds(String keyword, String country) async => [
    for (final app in await search(keyword, country, limit: rankingDepth)) app.id,
  ];

  static List<StoreApp> parseSearch(String body) {
    final Object? json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      throw SourceFormatException(name, 'search results are not JSON');
    }
    if (json is! Map || json['results'] is! List) {
      throw SourceFormatException(name, 'search results have no results list');
    }
    final apps = <StoreApp>[];
    for (final r in json['results'] as List) {
      if (r is! Map || r['trackId'] == null || r['trackName'] is! String) continue;
      apps.add(
        StoreApp(
          id: '${r['trackId']}',
          title: r['trackName'] as String,
          developer: r['artistName'] as String?,
          rating: (r['averageUserRating'] as num?)?.toDouble(),
          ratingsCount: (r['userRatingCount'] as num?)?.toInt(),
          price: (r['price'] as num?)?.toDouble(),
          currency: r['currency'] as String?,
          genre: r['primaryGenreName'] as String?,
          updatedAt: DateTime.tryParse('${r['currentVersionReleaseDate']}'),
        ),
      );
    }
    return apps;
  }

  static void _check(http.Response response) {
    if (response.statusCode != 200) throw SourceHttpException(name, response.statusCode);
  }
}
