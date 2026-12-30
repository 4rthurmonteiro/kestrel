import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

// Synthetic responses, in the shape trends.google.com answered on 2026-12-30.
String _guarded(Object json) => ")]}',\n${jsonEncode(json)}";

final _page = _guarded({
  'widgets': [
    for (final id in ['TIMESERIES', 'RELATED_QUERIES'])
      {
        'id': id,
        'token': 'token-$id',
        'request': {'for': id},
      },
    {'id': 'TITLE_0'},
  ],
});

String _weeks(List<int?> values) => _guarded({
  'default': {
    'timelineData': [
      for (final v in values)
        {
          'value': [v ?? 0],
          'hasData': [v != null],
        },
      {
        'value': [3],
        'hasData': [true],
        'isPartial': true,
      },
    ],
  },
});

KeywordTrend _trend(List<int?> weeks) => KeywordTrend(keyword: 'k', country: 'br', weeks: weeks);

void main() {
  test('compares the last 13 weeks with the 13 before', () {
    List<int?> periods(int? before, int? now) => [...List.filled(13, before), ...List.filled(13, now)];
    expect(_trend(periods(40, 50)).summary, 'rising, +25%');
    expect(_trend(periods(50, 40)).summary, 'falling, -20%');
    expect(_trend(periods(50, 55)).direction, TrendDirection.steady);
    expect(_trend(periods(null, 50)).summary, 'too few searches');
    expect(_trend([1, 2, 3]).direction, TrendDirection.tooFewSearches);
  });

  group('source', () {
    late List<http.Request> sent;
    setUp(() => sent = []);

    GoogleTrendsSource source({int exploreStatus = 200, int relatedStatus = 200}) => GoogleTrendsSource(
      KestrelHttpClient(
        retry: RetryPolicy.none,
        sleep: (_) async {},
        inner: MockClient((r) async {
          sent.add(r);
          return switch (r.url.pathSegments.last) {
            '' => http.Response('', 200, headers: {'set-cookie': 'A=1; path=/,NID=abc=; expires=Thu, 01 Jan'}),
            'explore' => http.Response(_page, exploreStatus),
            'multiline' => http.Response(_weeks([10, null]), 200),
            'relatedsearches' => http.Response(
              _guarded({
                'default': {
                  'rankedList': [
                    for (final q in ['Card  Game online', 'card game duel'])
                      {
                        'rankedKeyword': [
                          {'query': q},
                        ],
                      },
                  ],
                },
              }),
              relatedStatus,
            ),
            final other => fail('unexpected $other'),
          };
        }),
      ),
    );

    test('opens one session and reads weeks, without the incomplete one, and related searches', () async {
      final trends = source();
      final trend = await trends.trend('Card Game', 'br');
      expect(trend.weeks, [10, null]);
      expect(trend.top, ['card game online']);
      expect(trend.rising, ['card game duel']);
      expect(sent, hasLength(4));
      expect(sent.skip(1).map((r) => r.headers['cookie']).toSet(), {'NID=abc='});
      expect(sent[1].url.queryParameters['req'], contains('"keyword":"card game","geo":"BR"'));
      expect(sent[2].url.queryParameters['token'], 'token-TIMESERIES');
      await trends.trend('other', 'br');
      expect(sent, hasLength(7), reason: 'the session is reused');
    });

    test('says so when related searches fail, and keeps the trend', () async {
      final trend = await source(relatedStatus: 500).trend('card game', 'br');
      expect(trend.weeks, isNotEmpty);
      expect(trend.relatedFailed, isTrue);
    });

    test('a rate limit says what to do, and a new format is reported', () async {
      await expectLater(
        source(exploreStatus: 429).trend('card game', 'br'),
        throwsA(isA<SourceException>().having((e) => '$e', 'message', contains('limiting requests'))),
      );
      expect(() => GoogleTrendsSource.parseWidgets('<html>'), throwsA(isA<SourceFormatException>()));
      expect(() => GoogleTrendsSource.parseWeeks(_guarded({})), throwsA(isA<SourceFormatException>()));
    });
  });
}
