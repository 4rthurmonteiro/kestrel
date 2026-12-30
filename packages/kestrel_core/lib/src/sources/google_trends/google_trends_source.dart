import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';

import '../../http/kestrel_http_client.dart';
import '../source.dart';

/// Where searches for a keyword are heading. See docs/METRICS.md, section
/// Search trend.
enum TrendDirection {
  rising,
  steady,
  falling,

  /// Google shows too few searches to tell.
  tooFewSearches;

  String get label => switch (this) {
    rising => 'rising',
    steady => 'steady',
    falling => 'falling',
    tooFewSearches => 'too few searches',
  };
}

/// Google Trends interest in one keyword over the last 12 months.
@immutable
class KeywordTrend {
  const KeywordTrend({
    required this.keyword,
    required this.country,
    required this.weeks,
    this.top = const [],
    this.rising = const [],
    this.relatedFailed = false,
  });

  final String keyword;
  final String country;

  /// Interest per complete week, oldest first, 0 to 100 relative to this
  /// keyword's own best week. Null is a week with too few searches to show.
  /// Two keywords cannot be compared by these numbers.
  final List<int?> weeks;

  /// Related searches people do the most, as Google lists them.
  final List<String> top;

  /// Related searches that grew the most, as Google lists them.
  final List<String> rising;

  /// Google did not answer about related searches, so [top] and [rising]
  /// are empty for that reason.
  final bool relatedFailed;

  /// Weeks compared by [change].
  static const window = 13;

  /// How many percent [change] must move to count as rising or falling.
  static const threshold = 20;

  /// The last 13 weeks against the 13 before, like 0.25 for 25% more. Null
  /// when fewer than half of the weeks in either period have data.
  double? get change {
    if (weeks.length < window * 2) return null;
    double? average(List<int?> period) =>
        period.nonNulls.length * 2 < window ? null : period.fold(0, (sum, v) => sum + (v ?? 0)) / window;
    final now = average(weeks.sublist(weeks.length - window));
    final before = average(weeks.sublist(weeks.length - window * 2, weeks.length - window));
    return now == null || before == null || before == 0 ? null : now / before - 1;
  }

  /// [change] in whole percent, as shown and as compared with [threshold].
  int? get changePercent => switch (change) {
    final c? => (c * 100).round(),
    null => null,
  };

  TrendDirection get direction => switch (changePercent) {
    null => TrendDirection.tooFewSearches,
    >= threshold => TrendDirection.rising,
    <= -threshold => TrendDirection.falling,
    _ => TrendDirection.steady,
  };

  /// Like `rising, +35%`.
  String get summary {
    final percent = changePercent;
    if (percent == null) return direction.label;
    return '${direction.label}, ${percent > 0 ? '+' : ''}$percent%';
  }

  Map<String, Object?> toJson() => {
    'keyword': keyword,
    'country': country,
    'direction': direction.name,
    'change': change,
    'weeks': weeks,
    'top_searches': top,
    'rising_searches': rising,
    'related_failed': relatedFailed,
    'source': GoogleTrendsSource.label,
  };
}

/// Google Trends, through the endpoints its website uses.
///
/// Unofficial and fragile: Google limits how many requests it answers and
/// may change the format. Google's own Trends API was still invite-only when
/// this was written. Callers must work without it.
class GoogleTrendsSource {
  GoogleTrendsSource(this.client, {this.cacheFor = const Duration(days: 1)}) {
    client.setRateLimit(host, const Duration(seconds: 2));
  }

  static const name = 'Google Trends';
  static const label = 'Google Trends, last 12 months, relative interest';
  static const host = 'trends.google.com';

  final KestrelHttpClient client;
  final Duration cacheFor;

  /// The session cookie Google hands to every visitor. Without it the
  /// endpoints answer 429.
  Future<String?>? _session;

  Future<KeywordTrend> trend(String keyword, String country) async {
    final term = normalizeKeyword(keyword);
    final explore = await _get('/trends/api/explore', {
      'hl': 'en-US',
      'tz': '0',
      'req': jsonEncode({
        'comparisonItem': [
          {'keyword': term, 'geo': country.toUpperCase(), 'time': 'today 12-m'},
        ],
        'category': 0,
        'property': '',
      }),
    });
    final widgets = parseWidgets(explore);
    final series = widgets['TIMESERIES'];
    if (series == null) throw SourceFormatException(name, 'the interest over time is missing');
    final weeks = parseWeeks(await _widget('/trends/api/widgetdata/multiline', series));
    // The trend stands without the related searches, so their failure is
    // only noted.
    RelatedSearches? related = (top: const [], rising: const []);
    final widget = widgets['RELATED_QUERIES'];
    if (widget != null && weeks.any((w) => w != null)) {
      try {
        related = parseRelated(await _widget('/trends/api/widgetdata/relatedsearches', widget));
      } on Exception {
        related = null;
      }
    }
    return KeywordTrend(
      keyword: term,
      country: country,
      weeks: weeks,
      top: related?.top ?? const [],
      rising: related?.rising ?? const [],
      relatedFailed: related == null,
    );
  }

  Future<String> _widget(String path, TrendsWidget widget) =>
      _get(path, {'hl': 'en-US', 'tz': '0', 'req': jsonEncode(widget.request), 'token': widget.token});

  Future<String> _get(String path, Map<String, String> query) async {
    final cookie = await (_session ??= _openSession());
    final response = await client.getCached(
      Uri.https(host, path, query),
      headers: {'cookie': ?cookie},
      cacheFor: cacheFor,
    );
    if (response.statusCode == 429) {
      throw SourceException(name, 'Google is limiting requests. Try again in an hour or so');
    }
    if (response.statusCode != 200) throw SourceHttpException(name, response.statusCode);
    return utf8.decode(response.bodyBytes);
  }

  Future<String?> _openSession() async {
    final http.Response response;
    try {
      response = await client.getCached(Uri.https(host, '/trends/', {'geo': 'US'}));
    } on Object {
      _session = null;
      rethrow;
    }
    // package:http joins cookies with commas, so pick the one needed.
    return RegExp(r'\bNID=[^;,\s]+').firstMatch(response.headers['set-cookie'] ?? '')?.group(0);
  }

  /// Answers start with `)]}'`, against being run as a script.
  static Map<Object?, Object?> _json(String body) {
    final start = body.indexOf('{');
    try {
      if (start >= 0) return jsonDecode(body.substring(start)) as Map;
    } on Object {
      // Reported below.
    }
    throw SourceFormatException(name, 'the answer is not JSON');
  }

  /// The parts of a Trends page by id, each with what is needed to ask for it.
  static Map<String, TrendsWidget> parseWidgets(String body) {
    final widgets = _json(body)['widgets'];
    if (widgets is! List) throw SourceFormatException(name, 'the page has no widgets');
    return {
      for (final w in widgets)
        if (w is Map && w['id'] is String && w['token'] is String && w['request'] != null)
          w['id'] as String: (token: w['token'] as String, request: w['request'] as Object),
    };
  }

  /// Interest per week, without the current, incomplete week.
  static List<int?> parseWeeks(String body) {
    final data = _json(body)['default'];
    final points = data is Map ? data['timelineData'] : null;
    if (points is! List) throw SourceFormatException(name, 'the interest over time has an unexpected shape');
    return [
      for (final p in points)
        if (p is Map && p['isPartial'] != true)
          switch ((p['value'], p['hasData'])) {
            ([final num value, ...], [true, ...]) => value.round(),
            _ => null,
          },
    ];
  }

  /// Related searches: the first list has the most searched, the second the
  /// ones that grew the most.
  static RelatedSearches parseRelated(String body) {
    final data = _json(body)['default'];
    final lists = data is Map ? data['rankedList'] : null;
    if (lists is! List) throw SourceFormatException(name, 'the related searches have an unexpected shape');
    List<String> queries(int index) {
      final list = index < lists.length ? lists[index] : null;
      final ranked = list is Map ? list['rankedKeyword'] : null;
      return [
        for (final r in ranked is List ? ranked : const [])
          if (r is Map && r['query'] is String) normalizeKeyword(r['query'] as String),
      ];
    }

    return (top: queries(0), rising: queries(1));
  }
}

typedef RelatedSearches = ({List<String> top, List<String> rising});
typedef TrendsWidget = ({String token, Object request});
