import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late Map<String, String> env;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_metadata');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
    await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [us]
apps:
  - {id: cards, name: Cards, model: paid, app_store_id: "1", play_package: com.a.cards}
  - {id: ios, name: iOS, model: paid, app_store_id: "2"}
''');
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
        httpClient: () => MockClient((_) async => http.Response('', 500)),
        sleep: (_) async {},
      ),
    ).run(args);
    return (code, '$out', '$err');
  }

  test('record, list and delete', () async {
    var (code, out, err) = await run(['metadata', 'record', 'ios', '-n', 'New subtitle', '-d', '2026-12-01']);
    expect(code, 0, reason: err);
    expect(out, contains('#1  2026-12-01  ios  App Store  New subtitle'));

    (code, _, err) = await run(['metadata', 'record', 'cards', '-n', 'x']);
    expect(code, 64);
    expect(err, contains('both stores'));
    (code, _, err) = await run(['metadata', 'record', 'ios', '-n', 'x', '-s', 'google-play']);
    expect(code, 1);
    (code, _, err) = await run(['metadata', 'record', 'ios', '-n', 'x', '-d', '01/12/2026']);
    expect(code, 64);
    (code, _, _) = await run(['metadata', 'record', 'cards', '-n', 'Title', '-s', 'google-play', '-d', '2026-12-03']);
    expect(code, 0);

    (code, out, _) = await run(['metadata', 'list']);
    expect(out.trim().split('\n').map((l) => l.split('  ').first), ['#2', '#1']);
    (code, out, _) = await run(['metadata', 'list', 'ios']);
    expect(out.trim().split('\n'), hasLength(1));

    (code, _, _) = await run(['metadata', 'delete', '#1']);
    expect(code, 0);
    (code, _, err) = await run(['metadata', 'delete', '1']);
    expect(code, 1);
    expect(err, contains('No metadata change #1'));
  });

  test('compare prints a table and JSON', () async {
    final db = KestrelDatabase.open(p.join(dir.path, 'home', 'kestrel.db'));
    await db.syncApps(const [AppConfig(id: 'ios', name: 'iOS', model: BusinessModel.paid, appStoreId: '2')]);
    final id = await db.keywordId('card game', 'us', Channel.appStore);
    await db.saveRanking('ios', id, '2026-11-30', 20, 200);
    await db.saveRanking('ios', id, '2026-12-01', 10, 200);
    await db.close();

    await run(['metadata', 'record', 'ios', '-n', 'New subtitle', '-d', '2026-12-01']);
    var (code, out, err) = await run(['metadata', 'compare', '1', '-w', '7']);
    expect(code, 0, reason: err);
    expect(out, matches(RegExp(r'card game\s+US\s+20\.0\s+10\.0\s+\+10\.0\s+1/1 -> 1/1')));

    (code, out, _) = await run(['metadata', 'compare', '1', '--json']);
    final json = jsonDecode(out) as Map<String, Object?>;
    expect(json['window_days'], 14);
    expect((json['keywords']! as List).single, containsPair('change', 10.0));

    (code, _, _) = await run(['metadata', 'compare', '1', '-w', '0']);
    expect(code, 64);
  });

  test('compare with no rankings explains how to get them', () async {
    await run(['metadata', 'record', 'ios', '-n', 'x', '-d', '2026-12-01']);
    final (code, out, _) = await run(['metadata', 'compare', '1']);
    expect(code, 0);
    expect(out, contains('kestrel keywords track'));
  });
}
