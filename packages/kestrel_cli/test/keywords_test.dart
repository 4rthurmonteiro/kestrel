import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart' show FileCredentialStore, Secret;
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Answers like the real services, in their real formats. Google Play is
/// down, to check that the other channels still report.
Future<http.Response> _services(http.Request r) async {
  const known = ['card game', 'card game online'];
  switch (r.url.host) {
    case 'search.itunes.apple.com':
      final term = r.url.queryParameters['term']!;
      final hints = known
          .where((k) => k.startsWith(term))
          .map((k) => '<dict><key>term</key><string>$k</string></dict>');
      return http.Response(
        '<?xml version="1.0"?><plist version="1.0"><dict><key>hints</key><array>${hints.join()}</array></dict></plist>',
        200,
      );
    case 'itunes.apple.com':
      return http.Response(
        jsonEncode({
          'resultCount': 2,
          'results': [
            {'trackId': 1, 'trackName': 'Card Game Classic', 'userRatingCount': 50000, 'currency': 'BRL'},
            {'trackId': 2, 'trackName': 'Solitaire', 'userRatingCount': 10},
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    case 'suggestqueries.google.com':
      final q = r.url.queryParameters['q']!;
      return http.Response(
        jsonEncode([q, known.where((k) => k.startsWith(q)).toList()]),
        200,
        headers: {'content-type': 'text/javascript; charset=UTF-8'},
      );
    default:
      return http.Response('unavailable', 503);
  }
}

void main() {
  late Directory dir;
  late Map<String, String> env;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_keywords');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
  });
  tearDown(() => dir.delete(recursive: true));

  Future<(int, String, String)> run(List<String> args) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await KestrelRunner(
      CliContext(
        out: out,
        err: err,
        environment: env,
        workingDirectory: dir.path,
        hasTerminal: false,
        httpClient: () => MockClient(_services),
        sleep: (_) async {},
      ),
    ).run(args);
    return (code, '$out', '$err');
  }

  Future<void> writeConfig() => File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps:
  - id: cards
    name: Cards
    model: paid
    app_store_id: "1"
    seeds: [card game]
''');

  group('keywords research', () {
    test('works without a config when given seeds and a country', () async {
      final (code, out, err) = await run([
        'keywords',
        'research',
        'card game',
        '--country',
        'br',
        '--channel',
        'app-store,google',
      ]);
      expect(code, 0, reason: err);
      expect(out, contains('card game online'));
      expect(out, contains('App Store'));
      expect(out, contains('Google'));
      expect(err, contains('App Store BR: expanding card game')); // progress
    });

    test('uses the app seeds and countries from config, and reports a broken channel', () async {
      await writeConfig();
      final (code, out, _) = await run(['keywords', 'research', '--app', 'cards', '--quiet']);
      expect(code, 0);
      expect(out, contains('Cards'));
      expect(out, contains('core?')); // suggested relevance
      expect(out, contains('Skipped because of errors'));
      expect(out, contains('Google Play BR'));
    });

    test('writes every format to a file', () async {
      for (final format in ['html', 'csv', 'json']) {
        final (code, out, _) = await run([
          'keywords', 'research', 'card game', '--country', 'br', '--channel', 'app-store', //
          '--format', format, '--output', 'out/report.$format', '--quiet',
        ]);
        expect(code, 0);
        expect(out, contains('Wrote 2 keywords'));
        final file = File(p.join(dir.path, 'out', 'report.$format'));
        expect(file.readAsStringSync(), contains('card game online'));
      }
      final json = jsonDecode(File(p.join(dir.path, 'out', 'report.json')).readAsStringSync()) as Map;
      expect((json['results'] as List).first['popularity']['type'], 'estimated');
    });

    test('fails when every channel fails', () async {
      final (code, _, _) = await run([
        'keywords',
        'research',
        'x',
        '--country',
        'br',
        '--channel',
        'google-play',
        '-q',
      ]);
      expect(code, 1);
    });

    test('usage errors', () async {
      expect((await run(['keywords', 'research', '--country', 'br'])).$1, 64); // no seeds
      expect((await run(['keywords', 'research', 'x', '--country', 'bra'])).$1, 64);
      expect((await run(['keywords', 'research', 'x', '--country', 'br', '--limit', '0'])).$1, 64);
      expect((await run(['keywords', 'research', 'x'])).$1, 1); // no config, no country
    });

    test('an unknown app lists the configured ones', () async {
      await writeConfig();
      final (code, _, err) = await run(['keywords', 'research', '--app', 'nope']);
      expect(code, 1);
      expect(err, contains('Apps: cards'));
    });
  });

  group('keywords relevance', () {
    setUp(writeConfig);

    test('set, list, clear', () async {
      expect((await run(['keywords', 'relevance', 'set', 'cards', 'irrelevant', 'Card Game Online', 'poker'])).$1, 0);
      expect((await run(['keywords', 'relevance', 'set', 'cards', 'core', 'card game'])).$1, 0);

      final (_, list, _) = await run(['keywords', 'relevance', 'list', 'cards']);
      expect(list, contains('core (1)\n  card game'));
      expect(list, contains('irrelevant (2)\n  card game online\n  poker'));

      await run(['keywords', 'relevance', 'clear', 'cards', 'poker']);
      expect((await run(['keywords', 'relevance', 'list', 'cards'])).$2, isNot(contains('poker')));
    });

    test('irrelevant keywords are hidden from research', () async {
      await run(['keywords', 'relevance', 'set', 'cards', 'irrelevant', 'card game online']);
      final (_, out, _) = await run(['keywords', 'research', '--app', 'cards', '--channel', 'app-store', '-q']);
      expect(out, isNot(contains('card game online')));
      expect(out, contains('1 keyword(s) marked irrelevant are hidden'));
    });

    test('bad input', () async {
      expect((await run(['keywords', 'relevance', 'set', 'cards', 'maybe', 'x'])).$1, 64);
      expect((await run(['keywords', 'relevance', 'set', 'cards', 'core'])).$1, 64);
      expect((await run(['keywords', 'relevance', 'list', 'nope'])).$1, 1);
    });
  });

  group('official popularity', () {
    // Synthetic Google answers in the documented formats; no real account.
    final googleAds = <http.Request>[];
    Future<http.Response> withGoogleAds(http.Request r) async {
      switch (r.url.host) {
        case 'oauth2.googleapis.com':
          return http.Response(jsonEncode({'access_token': 'ya29.test', 'expires_in': 3600}), 200);
        case 'googleads.googleapis.com':
          googleAds.add(r);
          return http.Response(
            jsonEncode({
              'results': [
                {
                  'text': 'card game',
                  'keywordMetrics': {'avgMonthlySearches': '1000'},
                },
              ],
            }),
            200,
          );
      }
      return _services(r);
    }

    Future<(int, String, String)> runWithAds(
      List<String> args, {
      Future<http.Response> Function(http.Request)? handler,
    }) async {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await KestrelRunner(
        CliContext(
          out: out,
          err: err,
          environment: env,
          workingDirectory: dir.path,
          hasTerminal: false,
          httpClient: () => MockClient(handler ?? withGoogleAds),
          sleep: (_) async {},
        ),
      ).run(args);
      return (code, '$out', '$err');
    }

    setUp(() async {
      googleAds.clear();
      final store = FileCredentialStore(p.join(dir.path, 'home', 'credentials.yaml'));
      await store.create();
      for (final (k, v) in [
        ('google_ads.customer_id', '123-456-7890'),
        ('google_ads.oauth_client_id', 'client-id'),
        ('google_ads.oauth_client_secret', 'client-secret'),
        ('google_ads.refresh_token', 'refresh-token'),
      ]) {
        await store.write(k, Secret(v));
      }
    });

    test('Keyword Planner replaces the Google estimate, and calibration compares them', () async {
      final (code, out, err) = await runWithAds([
        'keywords',
        'research',
        'card game',
        '--country',
        'br',
        '--channel',
        'google,app-store',
      ]);
      expect(code, 0, reason: err);
      expect(googleAds.map((r) => r.url.path.split(':').last), [
        'generateKeywordIdeas',
        'generateKeywordHistoricalMetrics',
      ]);
      expect(googleAds.map((r) => r.headers['authorization']).toSet(), {'Bearer ya29.test'});
      expect(err, contains('Official popularity, Apple Ads: not set up'));
      expect(out, contains('Searches/mo'));
      expect(out, contains('Pop without * is official: Google Ads Keyword Planner'));
      expect('$out$err', isNot(contains('refresh-token')));

      final (_, calibration, _) = await run(['keywords', 'calibration']);
      expect(calibration, contains('Google: 1 keyword(s) with both numbers'));
      final (_, json, _) = await run(['keywords', 'calibration', '-f', 'json']);
      expect((jsonDecode(json) as Map)['pairs'], [
        {
          'keyword': 'card game',
          'country': 'br',
          'channel': 'google',
          'day': isA<String>(),
          'estimate': isA<int>(),
          'official': 60,
          'monthly_searches': 1000,
        },
      ]);
    });

    test('--no-official uses estimates only', () async {
      final (code, out, _) = await runWithAds([
        'keywords',
        'research',
        'card game',
        '--country',
        'br',
        '--channel',
        'google',
        '--no-official',
      ]);
      expect(code, 0);
      expect(googleAds, isEmpty);
      expect(out, isNot(contains('Searches/mo')));
    });

    test('a refused Google Ads account still gives estimated results', () async {
      final (code, out, _) = await runWithAds(
        ['keywords', 'research', 'card game', '--country', 'br', '--channel', 'google', '-f', 'json'],
        handler: (r) async => r.url.host == 'googleads.googleapis.com'
            ? http.Response(
                jsonEncode({
                  'error': {'code': 403, 'status': 'PERMISSION_DENIED', 'message': 'denied'},
                }),
                403,
              )
            : withGoogleAds(r),
      );
      expect(code, 0);
      final report = jsonDecode(out) as Map;
      expect((report['results'] as List).every((r) => (r as Map)['popularity']['type'] == 'estimated'), isTrue);
      expect(
        [for (final e in report['errors'] as List) (e as Map)['message']],
        [
          allOf(contains('keyword ideas unavailable'), contains('PERMISSION_DENIED')),
          allOf(contains('unavailable, using estimates'), contains('PERMISSION_DENIED')),
        ],
      );
    });

    test('trends needs a keyword and a country, and stops when Google limits requests', () async {
      expect((await runWithAds(['keywords', 'trends', 'card game'])).$1, 64);
      expect((await runWithAds(['keywords', 'trends', '--country', 'br'])).$1, 64);
      final (code, _, err) = await runWithAds([
        'keywords',
        'trends',
        'card game',
        'solitaire',
        '--country',
        'br',
      ], handler: (r) async => http.Response('', r.url.path == '/trends/' ? 200 : 429));
      expect(code, 1);
      expect(err, allOf(contains('Stopped at "card game"'), contains('limiting requests')));
      expect(err, isNot(contains('solitaire')));
    });
  });
}
