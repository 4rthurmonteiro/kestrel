import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../kestrel_core/test/auth/key_helpers.dart';

// Google's answers are synthetic, written from its API reference.
void main() {
  late Directory dir;
  late Map<String, String> env;
  late List<http.Request> requests;
  late Map<String, String> verdicts;
  late DateTime now;
  late int submitStatus;
  final (key, _) = rsaKeyPem();

  Future<void> config({bool sitemap = true}) => File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps: []
website:
  search_console_property: sc-domain:example.com
${sitemap ? '  sitemap: https://example.com/sitemap.xml' : ''}
''');

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_follow_up');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
    requests = [];
    verdicts = {'https://example.com/': 'PASS', 'https://example.com/post': 'NEUTRAL'};
    now = DateTime(2026, 12, 20, 8);
    submitStatus = 204;
    await config();
    final account = File(p.join(dir.path, 'account.json'));
    await account.writeAsString(
      jsonEncode({'type': 'service_account', 'client_email': 'a@example.com', 'private_key': key}),
    );
    await FileCredentialStore.defaultLocation(environment: env)
        .write('search_console.service_account_path', Secret(account.path));
  });
  tearDown(() => dir.delete(recursive: true));

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

  Future<http.Response> google(http.Request r) async {
    requests.add(r);
    if (r.url.host == 'oauth2.googleapis.com') return json({'access_token': 'ya29', 'expires_in': 3600});
    if (r.url.path == '/sitemap.xml') {
      return http.Response('<urlset>${verdicts.keys.map((u) => '<url><loc>$u</loc></url>').join()}</urlset>', 200);
    }
    if (r.method == 'PUT') {
      return submitStatus == 204
          ? http.Response('', 204)
          : json({
              'error': {'status': 'PERMISSION_DENIED', 'message': 'no'},
            }, submitStatus);
    }
    if (r.url.path.endsWith('index:inspect')) {
      final url = (jsonDecode(r.body) as Map)['inspectionUrl'];
      return json({
        'inspectionResult': {
          'indexStatusResult': {'verdict': verdicts[url], 'coverageState': 'State of $url'},
        },
      });
    }
    if (r.url.path.endsWith('searchAnalytics/query')) {
      final body = jsonDecode(r.body) as Map;
      final ai = body['scope'] == 'generativeAi';
      return json({
        if (ai)
          'rows': [
            {
              'keys': [body['endDate'], 'https://example.com/post', 'bra'],
              'impressions': 40,
              'clicks': 3,
            },
          ],
      });
    }
    return http.Response('unavailable', 503);
  }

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
        httpClient: () => MockClient(google),
        sleep: (_) async {},
        clock: () => now,
      ),
    ).run(args);
    return (code, '$out', '$err');
  }

  int submissions() => requests.where((r) => r.method == 'PUT').length;

  test('submit sends the sitemap, and --if-changed only when a page changed', () async {
    final (code, out, err) = await run(['website', 'submit']);
    expect(code, 0, reason: err);
    expect(out, contains('Sent https://example.com/sitemap.xml to Google: 2 page(s)'));
    expect((await run(['website', 'submit', '--if-changed'])).$2, contains('Nothing changed'));
    expect(submissions(), 1);

    verdicts['https://example.com/new'] = 'NEUTRAL';
    await run(['website', 'submit', '--if-changed']);
    expect(submissions(), 2);
  });

  test('a refused submission fails, and is tried again next time', () async {
    submitStatus = 403;
    final (code, _, err) = await run(['website', 'submit', '--if-changed']);
    expect(code, 1);
    expect(err, contains('"Full" permission'));
    submitStatus = 204;
    expect((await run(['website', 'submit', '--if-changed'])).$2, contains('Sent'));
  });

  test('index lists new pages as waiting, then warns after the grace period', () async {
    final (code, out, err) = await run(['website', 'index', '-q']);
    expect(code, 0, reason: err);
    expect(out, contains('1 indexed, 0 missing, 1 waiting, 0 not checked'));

    now = now.add(const Duration(days: 6));
    final (_, later, _) = await run(['website', 'index', '-q']);
    expect(later, contains('! https://example.com/post'));
    expect(later, contains('State of https://example.com/post'));
    final (_, json, _) = await run(['website', 'index', '-q', '-f', 'json']);
    expect((jsonDecode(json) as Map)['missing'], 1);
    expect((await run(['website', 'index', '--grace', 'x'])).$1, 64);
  });

  test('daily syncs AI answers, sends the sitemap and reports missing pages', () async {
    await run(['daily', '-q']);
    now = now.add(const Duration(days: 6));
    final (code, out, _) = await run(['daily']);
    expect(code, 0, reason: out);
    expect(out, contains('Google AI answers: 1 row(s)'));
    expect(submissions(), 1, reason: 'nothing changed on the second day');
    final status = await RunStatusStore.inHome(env['KESTREL_HOME']!).read('daily');
    expect(status!.summary, contains('index: ok, 1 page(s) missing from Google'));

    final (_, ai, _) = await run(['website', 'ai']);
    expect(ai, matches(RegExp(r'40\s+3\s+7\.5%\s+https://example.com/post')));
    expect(ai, contains('Indexed, but in no AI answer:\n  https://example.com/\n'));
    expect((await run(['website', 'ai', '-f', 'csv'])).$2, contains('https://example.com/post,40,3,0.0750'));
  });

  test('daily sends nothing without website.sitemap, and the commands say what is missing', () async {
    await config(sitemap: false);
    await run(['daily']);
    expect(submissions(), 0);
    final (code, _, err) = await run(['website', 'submit']);
    expect(code, 1);
    expect(err, contains('website needs search_console_property and sitemap'));
  });
}
