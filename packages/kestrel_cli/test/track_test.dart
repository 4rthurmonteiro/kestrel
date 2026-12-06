import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late Map<String, String> env;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_track');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
  });
  tearDown(() => dir.delete(recursive: true));

  Future<http.Response> services(http.Request r) async {
    if (r.url.host == 'itunes.apple.com') {
      return http.Response(
        jsonEncode({
          'resultCount': 2,
          'results': [
            {'trackId': 9, 'trackName': 'Rival'},
            {'trackId': 111, 'trackName': 'Cards'},
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    // Google Play is down.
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

  Future<void> writeConfig({String track = 'track: [card game]', String play = ''}) =>
      File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps:
  - id: cards
    name: Cards
    model: paid
    app_store_id: "111"
    $play
    $track
''');

  test('records rankings and prints a table', () async {
    await writeConfig();
    final (code, out, err) = await run(['keywords', 'track', '-q']);
    expect(code, 0, reason: err);
    expect(out, contains('Rankings on '));
    expect(out, matches(RegExp(r'cards\s+card game\s+BR\s+App Store\s+2\s+new')));
    expect(File(p.join(dir.path, 'home', 'track.lock')).existsSync(), isFalse, reason: 'lock released');

    final (_, json, _) = await run(['keywords', 'track', '-q', '--json']);
    final decoded = jsonDecode(json) as Map<String, Object?>;
    expect((decoded['results']! as List).single, containsPair('position', 2));
  });

  test('partial failures still exit 0, total failure exits 1', () async {
    await writeConfig(play: 'play_package: com.a.cards');
    final (code, _, err) = await run(['keywords', 'track', '-q']);
    expect(code, 0);
    expect(err, contains('Failed: cards "card game" Google Play BR'));

    await File(p.join(dir.path, 'kestrel.yaml')).writeAsString(
      'report_currency: BRL\ncountries: [br]\napps:\n'
      '  - {id: cards, name: Cards, model: paid, play_package: com.a.cards, track: [card game]}\n',
    );
    final (allFailed, _, _) = await run(['keywords', 'track', '-q']);
    expect(allFailed, 1);
  });

  test('fails clearly with nothing to track', () async {
    await writeConfig(track: '');
    final (code, _, err) = await run(['keywords', 'track']);
    expect(code, 1);
    expect(err, contains('No keywords to track'));
  });

  test('refuses to overlap with a running track, ignores a stale lock', () async {
    await writeConfig();
    final lock = File(p.join(dir.path, 'home', 'track.lock'));
    await lock.create(recursive: true);
    final (code, _, err) = await run(['keywords', 'track', '-q']);
    expect(code, 1);
    expect(err, contains('Another "kestrel keywords track" is running'));

    await lock.setLastModified(DateTime.now().subtract(const Duration(hours: 3)));
    final (staleCode, _, staleErr) = await run(['keywords', 'track', '-q']);
    expect(staleCode, 0, reason: staleErr);
  });
}
