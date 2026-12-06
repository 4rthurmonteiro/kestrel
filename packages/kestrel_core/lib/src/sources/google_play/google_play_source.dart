import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../http/kestrel_http_client.dart';
import '../../model.dart';
import '../source.dart';

/// Google Play keyword suggestions, search results and app details.
///
/// **Fragile.** Google Play has no public API for this. Suggestions come from
/// the internal RPC the store website calls as you type, and search results
/// and details are read from the data the store pages embed. Google can
/// change either without notice. When that happens this source throws
/// [SourceFormatException] instead of guessing, and the fixture tests under
/// `test/fixtures/google_play/` show what changed once they are recorded
/// again. See docs/ARCHITECTURE.md, section Data source policy.
class GooglePlaySource implements AutocompleteSource, StoreSearchSource, RankingSource {
  GooglePlaySource(
    this.client, {
    this.cacheFor = const Duration(days: 1),
    this.detailsCacheFor = const Duration(days: 7),
  }) {
    client.setRateLimit(host, const Duration(seconds: 1));
  }

  static const name = 'Google Play';
  static const host = 'play.google.com';

  final KestrelHttpClient client;
  final Duration cacheFor;

  /// Details change slowly and are shared across keywords, so they are kept
  /// longer.
  final Duration detailsCacheFor;

  @override
  Channel get channel => Channel.googlePlay;

  static Map<String, String> _locale(String country) => {'hl': languageFor(country), 'gl': country.toUpperCase()};

  @override
  Future<List<String>> suggest(String prefix, String country) async {
    final url = Uri.https(host, '/_/PlayStoreUi/data/batchexecute', {'rpcids': 'IJ4APc', ..._locale(country)});
    final inner = jsonEncode([
      [
        null,
        [prefix],
        [10],
        [2],
        4,
      ],
    ]);
    final request = http.Request('POST', url)
      ..headers['content-type'] = 'application/x-www-form-urlencoded;charset=UTF-8'
      ..bodyFields = {
        'f.req': jsonEncode([
          [
            ['IJ4APc', inner, null, 'generic'],
          ],
        ]),
      };
    final response = await client.fetch(request, cacheFor: cacheFor);
    _check(response);
    return parseSuggestions(utf8.decode(response.bodyBytes));
  }

  /// Reads suggestions from a batchexecute response.
  static List<String> parseSuggestions(String body) {
    final payload = _rpcPayload(body, 'IJ4APc');
    if (payload == null) return const [];
    final list = _at(payload, [0, 0]);
    if (list is! List) return const [];
    return [
      for (final item in list)
        if (item is List && item.isNotEmpty && item[0] is String) normalizeKeyword(item[0] as String),
    ];
  }

  /// The decoded payload of [rpc] in a batchexecute response, or null when
  /// the service returned no data (for example, no suggestions).
  static Object? _rpcPayload(String body, String rpc) {
    // The body starts with an anti-JSON-hijacking prefix, then JSON lines.
    for (final line in const LineSplitter().convert(body)) {
      if (!line.startsWith('[')) continue;
      final Object? decoded;
      try {
        decoded = jsonDecode(line);
      } on FormatException {
        continue;
      }
      if (decoded is! List) continue;
      for (final entry in decoded) {
        if (entry is List && entry.length > 2 && entry[0] == 'wrb.fr' && entry[1] == rpc) {
          final data = entry[2];
          if (data == null) return null;
          if (data is! String) throw SourceFormatException(name, 'unexpected $rpc payload');
          return jsonDecode(data);
        }
      }
    }
    throw SourceFormatException(name, 'no $rpc result in the response');
  }

  @override
  Future<List<StoreApp>> search(String keyword, String country, {int limit = 10, bool withDetails = true}) async {
    final url = Uri.https(host, '/store/search', {'q': keyword, 'c': 'apps', ..._locale(country)});
    final response = await client.getCached(url, cacheFor: cacheFor);
    _check(response);
    final results = parseSearch(utf8.decode(response.bodyBytes)).take(limit).toList();
    if (!withDetails) return results;
    // Search results have no ratings count, which difficulty needs. Details
    // are cached for a week and shared across keywords.
    return [
      for (final app in results) await details(app.id, country).then((d) => d ?? app, onError: (Object _) => app),
    ];
  }

  /// The search page shows about 30 to 50 apps. Deeper positions are not
  /// visible without scrolling, which this source does not do.
  @override
  int get rankingDepth => 50;

  @override
  Future<List<String>> rankedIds(String keyword, String country) async => [
    for (final app in await search(keyword, country, limit: rankingDepth, withDetails: false)) app.id,
  ];

  /// Reads search results from a search page, in the order shown.
  static List<StoreApp> parseSearch(String html) {
    final apps = <StoreApp>[];
    final seen = <String>{};
    for (final data in _dataBlocks(html).values) {
      _walk(data, (node) {
        final app = _searchEntry(node);
        if (app != null && seen.add(app.id)) apps.add(app);
      });
    }
    if (apps.isEmpty && !html.contains('AF_initDataCallback')) {
      throw SourceFormatException(name, 'the search page has no embedded data');
    }
    return apps;
  }

  /// An app entry in search data looks like `[[package, 7], icon, images,
  /// title, [ratingText, rating], genre, ..., developer at 14, installs at 15]`.
  static StoreApp? _searchEntry(Object? node) {
    if (node is! List || node.length < 16) return null;
    final id = node[0];
    if (id is! List || id.length != 2 || id[1] != 7 || id[0] is! String) return null;
    final title = node[3];
    if (title is! String) return null;
    final rating = _at(node, [4, 1]);
    final price = _at(node, [8, 1, 0]);
    return StoreApp(
      id: id[0] as String,
      title: title,
      developer: node[14] is String ? node[14] as String : null,
      rating: rating is num ? rating.toDouble() : null,
      installs: node[15] is String ? _parseInstalls(node[15] as String) : null,
      price: price is List && price.isNotEmpty && price[0] is num ? (price[0] as num) / 1000000 : null,
      currency: price is List && price.length > 1 && price[1] is String ? price[1] as String : null,
      genre: node[5] is String ? node[5] as String : null,
    );
  }

  /// App details, or null when the app does not exist in [country].
  Future<StoreApp?> details(String packageName, String country) async {
    final url = Uri.https(host, '/store/apps/details', {'id': packageName, ..._locale(country)});
    final response = await client.getCached(url, cacheFor: detailsCacheFor);
    if (response.statusCode == 404) return null;
    _check(response);
    return parseDetails(utf8.decode(response.bodyBytes), packageName);
  }

  /// Reads details from an app page. The app block is found by its package
  /// name at index 77, so a renumbered `ds:` key does not break it.
  static StoreApp parseDetails(String html, String packageName) {
    for (final data in _dataBlocks(html).values) {
      final app = _at(data, [1, 2]);
      if (app is! List || app.length <= 77 || _at(app, [77, 0]) != packageName) continue;
      final rating = _at(app, [51, 0, 1]);
      final count = _at(app, [51, 2, 1]);
      final installs = _at(app, [13, 1]);
      final price = _at(app, [57, 0, 0, 0, 0, 1, 0]);
      final updated = _at(app, [145, 0, 1, 0]);
      final title = _at(app, [0, 0]);
      if (title is! String) throw SourceFormatException(name, 'app details for $packageName have no title');
      return StoreApp(
        id: packageName,
        title: title,
        developer: _at(app, [37, 0]) as String? ?? _at(app, [68, 0]) as String?,
        rating: rating is num ? rating.toDouble() : null,
        ratingsCount: count is num ? count.toInt() : 0,
        installs: installs is num ? installs.toInt() : null,
        price: price is List && price.isNotEmpty && price[0] is num ? (price[0] as num) / 1000000 : null,
        currency: price is List && price.length > 1 && price[1] is String ? price[1] as String : null,
        genre: _at(app, [79, 0, 0, 0]) as String?,
        updatedAt: updated is num ? DateTime.fromMillisecondsSinceEpoch(updated.toInt() * 1000, isUtc: true) : null,
      );
    }
    throw SourceFormatException(name, 'app details for $packageName not found in the page data');
  }

  static final _block = RegExp(
    r"AF_initDataCallback\(\{key: '(ds:\d+)', hash: '\d+', data:(.*?), sideChannel: \{\}\}\);</script>",
    dotAll: true,
  );

  /// The JSON data blocks a store page embeds, by key.
  static Map<String, Object?> _dataBlocks(String html) => {
    for (final m in _block.allMatches(html))
      m.group(1)!: () {
        try {
          return jsonDecode(m.group(2)!);
        } on FormatException {
          return null;
        }
      }(),
  };

  static void _walk(Object? node, void Function(Object? node) visit) {
    visit(node);
    if (node is List) {
      for (final child in node) {
        _walk(child, visit);
      }
    }
  }

  /// Safe nested index into JSON lists. Null when any step is missing.
  static Object? _at(Object? node, List<int> path) {
    var current = node;
    for (final i in path) {
      if (current is! List || i >= current.length) return null;
      current = current[i];
    }
    return current;
  }

  /// "1,000,000+" to 1000000.
  static int? _parseInstalls(String text) => int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), ''));

  static void _check(http.Response response) {
    if (response.statusCode != 200) throw SourceHttpException(name, response.statusCode);
  }
}
