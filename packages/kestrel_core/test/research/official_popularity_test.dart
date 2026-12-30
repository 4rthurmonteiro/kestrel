import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

import '../auth/key_helpers.dart';

// Every response here is synthetic, shaped like Apple's and Google's
// documented examples. No real account answered these tests.

KestrelHttpClient _client(Future<http.Response> Function(http.Request) handler) =>
    KestrelHttpClient(inner: MockClient(handler), sleep: (_) async {});

class _Tokens implements AccessTokenProvider {
  @override
  Future<Secret> token() async => const Secret('access-token-value');
}

class _Autocomplete implements AutocompleteSource {
  _Autocomplete(this.channel, this.answers);

  @override
  final Channel channel;
  final Map<String, List<String>> answers;

  @override
  Future<List<String>> suggest(String prefix, String country) async => answers[prefix] ?? const [];
}

class _Official implements PopularitySource {
  _Official(this.values, {this.fail = false});

  final Map<String, OfficialPopularity> values;
  final bool fail;
  final asked = <List<String>>[];

  @override
  String get label => 'Fake official popularity';

  @override
  Future<Map<String, OfficialPopularity>> popularity(List<String> keywords, String country) async {
    asked.add(keywords);
    if (fail) throw SourceException('Fake', 'HTTP 403 forbidden');
    return values;
  }
}

class _Planner extends _Official implements KeywordIdeaSource {
  _Planner(this.found) : super(const {});

  /// Null fails.
  final List<String>? found;

  @override
  Future<List<String>> ideas(List<String> seeds, String country, {int limit = 20}) async =>
      found ?? (throw SourceException('Planner', 'no access'));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Apple Ads', () {
    final (sec1Pem, publicKey) = ecKeyPem(sec1: true);

    test('reads the SEC1 key openssl writes and signs a client secret Apple expects', () async {
      late Map<String, String> fields;
      final tokens = AppleAdsTokens(
        clientId: 'SEARCHADS.abc',
        teamId: 'SEARCHADS.abc',
        keyId: 'key-1',
        privateKeyPem: sec1Pem,
        clock: () => DateTime.utc(2026, 12, 6),
        client: _client((r) async {
          fields = r.bodyFields;
          expect(r.url.toString(), 'https://appleid.apple.com/auth/oauth2/token');
          return http.Response(jsonEncode({'access_token': 'apple-token', 'expires_in': 3600}), 200);
        }),
      );
      expect((await tokens.token()).reveal(), 'apple-token');
      expect(fields['grant_type'], 'client_credentials');
      expect(fields['scope'], 'searchadsorg');
      final secret = fields['client_secret']!;
      expect(jwtPart(secret, 0), containsPair('kid', 'key-1'));
      final claims = jwtPart(secret, 1);
      expect(claims['aud'], 'https://appleid.apple.com');
      expect(claims['sub'], 'SEARCHADS.abc');
      expect((claims['exp']! as int) - (claims['iat']! as int), lessThan(180 * 86400));
      expect(verifyEs256(secret, publicKey), isTrue);
    });

    test('asks for the last four complete Sunday to Saturday weeks', () {
      // Sunday 6 December 2026: the week that ended on Saturday 5 counts.
      expect(AppleAdsPopularitySource.weekRange(DateTime.utc(2026, 12, 6)), (start: '2026-11-08', end: '2026-12-05'));
      // A Saturday is not over, so its week is left out.
      expect(AppleAdsPopularitySource.weekRange(DateTime.utc(2026, 12, 5)), (start: '2026-11-01', end: '2026-11-28'));
      expect(AppleAdsPopularitySource.weekRange(DateTime.utc(2026, 12, 9)), (start: '2026-11-08', end: '2026-12-05'));
    });

    test('keeps the latest week per term and leaves out terms Apple does not list', () async {
      late http.Request sent;
      final source = AppleAdsPopularitySource(
        tokens: _Tokens(),
        adAccountId: '987',
        clock: () => DateTime.utc(2026, 12, 6),
        client: _client((r) async {
          sent = r;
          return http.Response(
            jsonEncode({
              'result': {
                'rows': [
                  {
                    'week': '2026-11-22',
                    'countryOrRegion': 'BR',
                    'genre': 'GAMES',
                    'searchTerm': 'card game',
                    'searchPopularity1to100': 60,
                  },
                  {
                    'week': '2026-11-29',
                    'countryOrRegion': 'BR',
                    'genre': 'GAMES',
                    'searchTerm': 'card game',
                    'searchPopularity1to100': 64,
                  },
                  {
                    'week': '2026-11-29',
                    'countryOrRegion': 'BR',
                    'genre': 'ENTERTAINMENT',
                    'searchTerm': 'Card Game',
                    'searchPopularity1to100': 64,
                  },
                  {
                    'week': '2026-11-29',
                    'countryOrRegion': 'BR',
                    'genre': 'GAMES',
                    'searchTerm': 'solitaire',
                    'searchPopularity1to5': 3,
                  },
                ],
              },
              'pagination': {'offset': 0, 'pageSize': 1000},
            }),
            200,
          );
        }),
      );
      final found = await source.popularity(['Card Game', 'solitaire', 'card game duel'], 'br');
      expect(found.keys, unorderedEquals(['card game', 'solitaire']));
      expect(found['card game']!.value, 64);
      expect(found['card game']!.period, 'week of 2026-11-29');
      expect(found['solitaire']!.value, 60, reason: 'tier 3 of 5 when the 1 to 100 score is missing');

      expect(sent.url.toString(), 'https://api.ads.apple.com/v1/insights/apps/search-term-popularity/query');
      expect(sent.headers['x-ap-context'], 'adAccountId=987');
      expect(sent.headers['authorization'], 'Bearer access-token-value');
      final body = jsonDecode(sent.body) as Map;
      expect(body['filters'], [
        {'field': 'countryOrRegion', 'operator': 'EQUALS', 'value': 'BR'},
        {
          'field': 'searchTerm',
          'operator': 'IN',
          'value': ['card game', 'solitaire', 'card game duel'],
        },
      ]);
      expect(body['timeRange'], {'start': '2026-11-08', 'end': '2026-12-05', 'granularity': 'WEEKLY_SUN_SAT'});
    });

    test('access errors say what to check and never show the token', () async {
      final source = AppleAdsPopularitySource(
        tokens: _Tokens(),
        adAccountId: '987',
        client: _client(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'errors': [
                  {'messageCode': 'FORBIDDEN', 'message': 'not allowed for this ad account'},
                ],
              },
            }),
            403,
          ),
        ),
      );
      await expectLater(
        source.popularity(['card game'], 'br'),
        throwsA(
          isA<SourceException>()
              .having((e) => '$e', 'message', contains('FORBIDDEN not allowed'))
              .having((e) => '$e', 'message', contains('apple_ads.ad_account_id'))
              .having((e) => '$e', 'message', isNot(contains('access-token-value'))),
        ),
      );
    });
  });

  group('Keyword Planner', () {
    test('maps monthly searches to 0 to 100 on a log scale', () {
      expect(searchVolumePopularity(0), 0);
      expect(searchVolumePopularity(10), 21);
      expect(searchVolumePopularity(1000), 60);
      expect(searchVolumePopularity(100000), 100);
      expect(searchVolumePopularity(5000000), 100);
    });

    test('country targets are 2000 plus the ISO number', () {
      expect(KeywordPlannerSource.geoTarget('br'), 'geoTargetConstants/2076');
      expect(KeywordPlannerSource.geoTarget('US'), 'geoTargetConstants/2840');
      expect(() => KeywordPlannerSource.geoTarget('xx'), throwsA(isA<SourceException>()));
    });

    test('reads volumes sent as strings, with close variants, and sends the account headers', () async {
      late http.Request sent;
      final source = KeywordPlannerSource(
        tokens: _Tokens(),
        customerId: '123-456-7890',
        loginCustomerId: '111-222-3333',
        developerToken: const Secret('dev-token'),
        client: _client((r) async {
          sent = r;
          return http.Response(
            jsonEncode({
              'results': [
                {
                  'text': 'card game',
                  'closeVariants': ['card games'],
                  'keywordMetrics': {'avgMonthlySearches': '1000', 'competition': 'LOW'},
                },
                {'text': 'card game duel'},
              ],
            }),
            200,
          );
        }),
      );
      final found = await source.popularity(['card game', 'card games', 'card game duel'], 'br');
      expect(found.keys, unorderedEquals(['card game', 'card games']));
      expect(found['card game']!.value, 60);
      expect(found['card game']!.searchVolume, 1000);

      expect(
        sent.url.toString(),
        'https://googleads.googleapis.com/${KeywordPlannerSource.apiVersion}/customers/1234567890:generateKeywordHistoricalMetrics',
      );
      expect(sent.headers['login-customer-id'], '1112223333');
      expect(sent.headers['developer-token'], 'dev-token');
      final body = jsonDecode(sent.body) as Map;
      expect(body['geoTargetConstants'], ['geoTargetConstants/2076']);
      expect(body['keywordPlanNetwork'], 'GOOGLE_SEARCH');
    });

    test('leaves the optional headers out when they are not set', () async {
      late http.Request sent;
      final source = KeywordPlannerSource(
        tokens: _Tokens(),
        customerId: '1234567890',
        client: _client((r) async {
          sent = r;
          return http.Response('{"results": []}', 200);
        }),
      );
      expect(await source.popularity(['card game'], 'us'), isEmpty);
      expect(sent.headers.containsKey('login-customer-id'), isFalse);
      expect(sent.headers.containsKey('developer-token'), isFalse);
    });

    test('ideas are the most searched first, without the seeds or ideas with no volume', () async {
      late http.Request sent;
      final source = KeywordPlannerSource(
        tokens: _Tokens(),
        customerId: '1234567890',
        client: _client((r) async {
          sent = r;
          return http.Response(
            jsonEncode({
              'results': [
                for (final (text, searches) in [('card game', '900'), ('solitaire', '50'), ('Deck  Builder', '700')])
                  {
                    'text': text,
                    'keywordIdeaMetrics': {'avgMonthlySearches': searches},
                  },
                {'text': 'no volume'},
              ],
            }),
            200,
          );
        }),
      );
      expect(await source.ideas(['Card Game'], 'br'), ['deck builder', 'solitaire']);
      expect(await source.ideas(['Card Game'], 'br', limit: 1), ['deck builder']);
      expect(sent.url.path, endsWith('/customers/1234567890:generateKeywordIdeas'));
      final body = jsonDecode(sent.body) as Map;
      expect(body['keywordSeed'], {
        'keywords': ['card game'],
      });
      expect(body['geoTargetConstants'], ['geoTargetConstants/2076']);
    });

    test('errors keep the Google Ads detail and the access hint', () async {
      final source = KeywordPlannerSource(
        tokens: _Tokens(),
        customerId: '1234567890',
        client: _client(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 403,
                'status': 'PERMISSION_DENIED',
                'message': 'The caller does not have permission',
                'details': [
                  {
                    'errors': [
                      {'message': 'The Google Cloud project does not have the required access level.'},
                    ],
                  },
                ],
              },
            }),
            403,
          ),
        ),
      );
      await expectLater(
        source.popularity(['card game'], 'us'),
        throwsA(
          isA<SourceException>()
              .having((e) => '$e', 'message', contains('required access level'))
              .having((e) => '$e', 'message', contains('Basic level')),
        ),
      );
    });
  });

  group('OfficialPopularitySources', () {
    final client = _client((_) async => http.Response('', 500));

    test('nothing set up means estimates only, with a note per service', () async {
      final built = await OfficialPopularitySources.build(MemoryCredentialStore(), client);
      expect(built.sources, isEmpty);
      expect(built.notes, ['Apple Ads: not set up', 'Google Ads Keyword Planner: not set up']);
    });

    test('names the missing keys and builds what is complete', () async {
      final dir = await Directory.systemTemp.createTemp('kestrel_official');
      addTearDown(() => dir.delete(recursive: true));
      final keyFile = File('${dir.path}/apple.pem')..writeAsStringSync(ecKeyPem(sec1: true).$1);
      final built = await OfficialPopularitySources.build(
        MemoryCredentialStore({
          'apple_ads.client_id': 'c',
          'apple_ads.team_id': 't',
          'apple_ads.key_id': 'k',
          'apple_ads.private_key_path': keyFile.path,
          'google_ads.customer_id': '1234567890',
          'google_ads.oauth_client_id': 'id',
          'google_ads.oauth_client_secret': 'secret',
          'google_ads.refresh_token': 'refresh',
        }),
        client,
      );
      expect(built.sources.keys, [Channel.google]);
      expect(built.notes, ['Apple Ads: missing apple_ads.ad_account_id in memory']);
    });
  });

  group('research with official popularity', () {
    late KestrelDatabase db;
    setUp(() => db = KestrelDatabase.memory());
    tearDown(() => db.close());

    // "card game" is at depth 1 (estimate 100); "card game duel" at depth 9
    // of 14 (estimate 43).
    KeywordResearch research(PopularitySource official) => KeywordResearch(
      db: db,
      autocomplete: {
        Channel.google: _Autocomplete(Channel.google, {
          'c': ['card game'],
          'card game': ['card game duel'],
        }),
      },
      search: const {},
      official: {Channel.google: official},
      clock: () => DateTime(2026, 12, 6, 10),
    );

    const request = ResearchRequest(seeds: ['card game'], countries: ['br'], channels: [Channel.google]);

    test('official numbers replace the estimate, which is kept for calibration', () async {
      final official = _Official({
        'card game': const OfficialPopularity(60, searchVolume: 1000, period: 'last 12 months'),
      });
      final report = await research(official).run(request);
      expect(official.asked.single, ['card game', 'card game duel']);
      final cardGame = report.results.firstWhere((r) => r.keyword == 'card game');
      expect(cardGame.popularity.value, 60);
      expect(cardGame.popularity.type, MetricType.official);
      expect(cardGame.popularity.source, 'Fake official popularity, last 12 months');
      expect(cardGame.estimate!.value, 100);
      expect(cardGame.searchVolume, 1000);
      expect(cardGame.opportunity.value, 60);

      final duel = report.results.firstWhere((r) => r.keyword == 'card game duel');
      expect(duel.popularity.type, MetricType.estimated);
      expect(duel.estimate, isNull);

      final pairs = await calibrationPairs(db);
      expect(pairs.single.keyword, 'card game');
      expect((pairs.single.estimate, pairs.single.official, pairs.single.searchVolume), (100, 60, 1000));

      final terminal = renderKeywordReport(report, ReportFormat.terminal);
      expect(terminal, contains('Searches/mo'));
      expect(terminal, contains('Pop without * is official: Fake official popularity.'));
      final csv = renderKeywordReport(report, ReportFormat.csv);
      expect(csv.split('\r\n').first, contains('estimated_popularity,monthly_searches'));
    });

    test('ideas join the keywords and are scored; without them research goes on', () async {
      final report = await research(_Planner(['card game duel', 'deck builder'])).run(request);
      expect(report.results.map((r) => r.keyword), unorderedEquals(['card game', 'card game duel', 'deck builder']));
      expect(report.errors, isEmpty);

      final without = await research(_Planner(null)).run(request);
      expect(without.results, hasLength(2));
      expect(without.errors.single.message, contains('keyword ideas unavailable'));
    });

    test('a failing service falls back to estimates and says so', () async {
      final report = await research(_Official(const {}, fail: true)).run(request);
      expect(report.results, hasLength(2));
      expect(report.results.every((r) => r.popularity.type == MetricType.estimated), isTrue);
      expect(report.errors.single.message, contains('Fake official popularity unavailable, using estimates'));
    });
  });

  group('calibration', () {
    test('ranks share ties', () {
      expect(ranks([10, 30, 20, 30]), [1, 3.5, 2, 3.5]);
    });

    test('a perfect line correlates fully and is fitted', () {
      final pairs = [
        for (final (e, o) in [(10, 25), (30, 45), (50, 65), (90, 100)])
          CalibrationPair(
            keyword: 'k$e',
            country: 'us',
            channel: Channel.appStore,
            day: '2026-12-06',
            estimate: e,
            official: o,
          ),
      ];
      final s = summarizeCalibration(pairs).single;
      expect(s.pairs, 4);
      expect(s.spearman, closeTo(1, 1e-9));
      expect(s.pearson, greaterThan(0.99));
      expect(s.buckets.first.count, 1);
      expect(s.buckets.first.meanOfficial, 25);
      expect(renderCalibration(pairs, ReportFormat.terminal), contains('App Store: 4 keyword(s) with both numbers'));
    });

    test('too few pairs give no correlation', () {
      final pairs = [
        const CalibrationPair(
          keyword: 'a',
          country: 'us',
          channel: Channel.google,
          day: '2026-12-06',
          estimate: 10,
          official: 20,
        ),
      ];
      final s = summarizeCalibration(pairs).single;
      expect(s.pearson, isNull);
      expect(s.slope, isNull);
      expect(renderCalibration(const [], ReportFormat.terminal), contains('No calibration data yet'));
    });
  });
}
