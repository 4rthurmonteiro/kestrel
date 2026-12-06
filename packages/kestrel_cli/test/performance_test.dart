import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

// Synthetic AdMob and token responses in the shapes Google documents.
void main() {
  late Directory dir;
  late Map<String, String> env;
  late List<Uri> requests;
  var admobStatus = 200;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_performance');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
    requests = [];
    admobStatus = 200;
    await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps:
  - id: cards
    name: Cards
    model: free
    monetization: [ads]
    app_store_id: "111"
    admob_app_ids: [ca-app-pub-1111~2222]
''');
  });
  tearDown(() => dir.delete(recursive: true));

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

  Future<http.Response> services(http.Request r) async {
    requests.add(r.url);
    if (r.url.host == 'oauth2.googleapis.com') {
      final form = Uri.splitQueryString(r.body);
      if (form['grant_type'] == 'authorization_code') {
        expect(form['code'], 'the-code');
        expect(form['code_verifier'], isNotEmpty);
        return json({'access_token': 'ya29', 'expires_in': 3600, 'refresh_token': 'new-refresh'});
      }
      return json({'access_token': 'ya29', 'expires_in': 3600});
    }
    if (r.url.host == 'admob.googleapis.com') {
      if (admobStatus != 200) return json({'error': 'down'}, admobStatus);
      return json([
        {
          'header': {
            'localizationSettings': {'currencyCode': 'USD'},
          },
        },
        {
          'row': {
            'dimensionValues': {
              'DATE': {'value': '20261201'},
              'APP': {'value': 'ca-app-pub-1111~2222'},
              'COUNTRY': {'value': 'BR'},
            },
            'metricValues': {
              'ESTIMATED_EARNINGS': {'microsValue': '2400000'},
              'IMPRESSIONS': {'integerValue': '1000'},
            },
          },
        },
      ]);
    }
    if (r.url.host == EcbRateSource.host) {
      return http.Response(
        'KEY,FREQ,CURRENCY,CURRENCY_DENOM,EXR_TYPE,EXR_SUFFIX,TIME_PERIOD,OBS_VALUE\n'
        'EXR.D.BRL.EUR.SP00.A,D,BRL,EUR,SP00,A,2026-12-01,6.0\n'
        'EXR.D.USD.EUR.SP00.A,D,USD,EUR,SP00,A,2026-12-01,1.2\n',
        200,
      );
    }
    return http.Response('not found', 404);
  }

  Future<(int, String, String)> run(List<String> args, {StringSink? out}) async {
    final o = out ?? StringBuffer();
    final err = StringBuffer();
    final code = await KestrelRunner(
      CliContext(
        out: o,
        err: err,
        environment: env,
        workingDirectory: dir.path,
        hasTerminal: false,
        httpClient: () => MockClient(services),
        sleep: (_) async {},
      ),
    ).run(args);
    return (code, '$o', '$err');
  }

  FileCredentialStore store() => FileCredentialStore(p.join(dir.path, 'home', 'credentials.yaml'));

  Future<void> admobCredentials() async {
    for (final (k, v) in [
      ('admob.oauth_client_id', 'id.apps.googleusercontent.com'),
      ('admob.oauth_client_secret', 'client-secret'),
      ('admob.refresh_token', 'refresh'),
      ('admob.publisher_id', 'pub-1111'),
    ]) {
      await store().write(k, Secret(v));
    }
  }

  test('sync runs ready services, lists missing ones, and the report shows the result', () async {
    await admobCredentials();
    final (code, out, err) = await run(['sync', '-q', '--from', '2026-12-01', '--to', '2026-12-01']);
    expect(code, 0, reason: '$out\n$err');
    expect(out, contains('ok      AdMob: 1 row(s)'));
    expect(out, contains('skipped App Store Connect: missing app_store_connect.issuer_id'));
    expect(out, isNot(contains('client-secret')));

    final (reportCode, report, _) = await run(['report', 'cards', '--from', '2026-12-01', '--to', '2026-12-01']);
    expect(reportCode, 0);
    expect(report, contains('Ads'));
    // 2.40 USD at 1.2 USD and 6.0 BRL per euro.
    expect(report, contains('12.00'));
    expect(report, contains('AdMob'));

    final (_, csv, _) = await run(['report', 'cards', '--from', '2026-12-01', '--to', '2026-12-01', '-f', 'csv']);
    expect(csv, contains('Ads,ad_revenue,Ad revenue,12.0'));
  });

  test('sync fails only when every service fails', () async {
    await admobCredentials();
    admobStatus = 500;
    final (code, out, _) = await run(['sync', '-q', '--days', '1']);
    expect(code, 1);
    expect(out, contains('failed  AdMob'));
  });

  test('sync with nothing configured says what is missing', () async {
    final (code, out, _) = await run(['sync', '-q']);
    expect(code, 1);
    expect(out, contains('skipped AdMob: missing admob.oauth_client_id'));
    expect(out, contains('kestrel doctor'));
  });

  test('report rejects bad dates and unknown apps', () async {
    expect((await run(['report', 'cards', '--from', '12/01/2026'])).$1, 64);
    expect((await run(['report', 'cards', '--from', '2026-12-05', '--to', '2026-12-01'])).$1, 64);
    final (code, _, err) = await run(['report', 'nope']);
    expect(code, 1);
    expect(err, contains('No app "nope"'));
  });

  test('auth admob stores the refresh token from the browser answer', () async {
    await store().write('admob.oauth_client_id', const Secret('id.apps.googleusercontent.com'));
    await store().write('admob.oauth_client_secret', const Secret('client-secret'));
    final out = StringBuffer();
    final done = run(['auth', 'admob'], out: out);

    // Act as the browser: wait for the address, then follow the redirect.
    Uri? url;
    for (var i = 0; i < 100 && url == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final line = '$out'.split('\n').where((l) => l.startsWith('https://accounts.google.com/')).firstOrNull;
      if (line != null) url = Uri.parse(line.trim());
    }
    expect(url, isNotNull);
    expect(url!.queryParameters['scope'], AdMobSync.scope);
    final redirect = Uri.parse(url.queryParameters['redirect_uri']!);
    expect(redirect.host, '127.0.0.1');
    final browser = HttpClient();
    final request = await browser.getUrl(
      redirect.replace(queryParameters: {'code': 'the-code', 'state': url.queryParameters['state']}),
    );
    final response = await request.close();
    expect(await response.transform(utf8.decoder).join(), contains('signed in'));
    browser.close();

    final (code, text, err) = await done;
    expect(code, 0, reason: err);
    expect(text, contains('Saved admob.refresh_token'));
    expect(text, isNot(contains('new-refresh')));
    expect((await store().read('admob.refresh_token'))!.reveal(), 'new-refresh');
  });

  test('auth admob without a client id explains what to add', () async {
    final (code, _, err) = await run(['auth', 'admob']);
    expect(code, 1);
    expect(err, contains('Missing admob.oauth_client_id'));
  });

  test('auth google-ads asks Google for the Ads scope and names its own keys', () async {
    final (code, _, err) = await run(['auth', 'google-ads']);
    expect(code, 1);
    expect(err, contains('Missing google_ads.oauth_client_id'));

    await store().write('google_ads.oauth_client_id', const Secret('id.apps.googleusercontent.com'));
    await store().write('google_ads.oauth_client_secret', const Secret('client-secret'));
    final out = StringBuffer();
    final done = run(['auth', 'google-ads', '--timeout', '1'], out: out);
    Uri? url;
    for (var i = 0; i < 100 && url == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final line = '$out'.split('\n').where((l) => l.startsWith('https://accounts.google.com/')).firstOrNull;
      if (line != null) url = Uri.parse(line.trim());
    }
    expect(url!.queryParameters['scope'], KeywordPlannerSource.scope);
    final redirect = Uri.parse(url.queryParameters['redirect_uri']!);
    final browser = HttpClient();
    final response = await (await browser.getUrl(
      redirect.replace(queryParameters: {'code': 'the-code', 'state': url.queryParameters['state']}),
    )).close();
    expect(await response.transform(utf8.decoder).join(), contains('signed in to Google Ads'));
    browser.close();
    final (doneCode, text, doneErr) = await done;
    expect(doneCode, 0, reason: doneErr);
    expect(text, contains('Saved google_ads.refresh_token'));
    expect((await store().read('google_ads.refresh_token'))!.reveal(), 'new-refresh');
  });
}
