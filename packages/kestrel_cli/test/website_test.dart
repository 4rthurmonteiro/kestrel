import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

// Search Console rows are seeded straight into the database, as kestrel
// sync would save them. Google autocomplete answers in its real format.
void main() {
  late Directory dir;
  late Map<String, String> env;
  const property = 'sc-domain:example.com';

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_website');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
    await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps: []
website:
  search_console_property: $property
''');
  });
  tearDown(() => dir.delete(recursive: true));

  Future<void> seed() async {
    final db = KestrelDatabase.open(p.join(dir.path, 'home', 'kestrel.db'));
    SearchQueryRecord row(String day, String query, String page, int impressions, int clicks, double position) =>
        SearchQueryRecord(
          day: day,
          query: query,
          page: page,
          country: 'br',
          impressions: impressions,
          clicks: clicks,
          position: position,
        );
    await SearchConsoleSync.save(db, property, '2026-11-01', '2026-12-03', [
      row('2026-12-03', 'regras card game', 'https://example.com/regras', 400, 2, 8.6),
      row('2026-12-02', 'kestrel cards', 'https://example.com/', 200, 60, 1.2),
      row('2026-12-01', 'paciencia', 'https://example.com/blog', 20, 0, 30),
      row('2026-11-01', 'too old', 'https://example.com/', 999, 0, 5),
    ]);
    await db.close();
  }

  Future<http.Response> services(http.Request r) async {
    if (r.url.host == 'suggestqueries.google.com') {
      final q = r.url.queryParameters['q']!;
      return http.Response(
        jsonEncode([
          q,
          ['card game', 'card game online'].where((k) => k.startsWith(q)).toList(),
        ]),
        200,
        headers: {'content-type': 'text/javascript; charset=UTF-8'},
      );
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
        httpClient: () => MockClient(services),
        sleep: (_) async {},
      ),
    ).run(args);
    return (code, '$out', '$err');
  }

  test('website report ends on the last stored day and marks content opportunities', () async {
    await seed();
    final (code, out, err) = await run(['website', 'report']);
    expect(code, 0, reason: err);
    expect(out, contains('$property, 2026-11-06 to 2026-12-03'));
    expect(out, isNot(contains('too old')));
    final line = out.split('\n').firstWhere((l) => l.contains('regras card game'));
    expect(line, startsWith('!'));

    final (_, only, _) = await run(['website', 'report', '--opportunities', '-f', 'csv']);
    expect(only.trim().split('\r\n'), hasLength(2));

    final (_, json, _) = await run(['website', 'report', '-f', 'json', '--min-impressions', '1000']);
    expect((jsonDecode(json) as Map)['queries'], everyElement(containsPair('content_opportunity', false)));
  });

  test('website report without data or config says what to do', () async {
    final (code, out, _) = await run(['website', 'report']);
    expect(code, 0);
    expect(out, contains('Run kestrel sync'));

    await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('report_currency: BRL\ncountries: [br]\napps: []\n');
    final (failed, _, err) = await run(['website', 'report']);
    expect(failed, 1);
    expect(err, contains('search_console_property'));
  });

  test('research on Google adds website queries and their Search Console figures', () async {
    await seed();
    final (code, out, err) = await run(['keywords', 'research', 'card game', '--channel', 'google', '-q']);
    expect(code, 0, reason: err);
    expect(out, contains('Web impr.'));
    final line = out.split('\n').firstWhere((l) => l.contains('regras card game'));
    expect(line, contains('400'));
    expect(line, contains('!'));
    expect(out, isNot(contains('paciencia')), reason: 'no seed in it');
  });

  test('sync lists Search Console as skipped without its service account', () async {
    final (code, out, _) = await run(['sync', '-q', '--days', '1']);
    expect(code, 1);
    expect(out, contains('skipped Google Search Console: missing search_console.service_account_path'));

    await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps:
  - id: cards
    name: Cards
    model: paid
    app_store_id: "111"
website:
  search_console_property: $property
''');
    final (_, appOnly, _) = await run(['sync', '-q', '--days', '1', '--app', 'cards']);
    expect(appOnly, contains('App Store Connect'));
    expect(appOnly, isNot(contains('Search Console')), reason: '--app leaves the website out');
  });
}
