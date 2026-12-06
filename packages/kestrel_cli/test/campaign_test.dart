import 'dart:convert';
import 'dart:io';

import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late Map<String, String> env;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_campaign');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
  });
  tearDown(() => dir.delete(recursive: true));

  Future<void> writeConfig({String token = 'app_store_provider_token: "123456"'}) =>
      File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
$token
apps:
  - id: cards
    name: Cards
    model: paid
    app_store_id: "111"
    play_package: com.example.cards
  - id: ios
    name: iOS only
    model: paid
    app_store_id: "222"
''');

  Future<(int, String, String)> run(List<String> args) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await KestrelRunner(
      CliContext(out: out, err: err, environment: env, workingDirectory: dir.path, hasTerminal: false),
    ).run(args);
    return (code, '$out', '$err');
  }

  test('link saves the campaign and prints both store links', () async {
    await writeConfig();
    final (code, out, err) = await run([
      'campaign', 'link', 'cards', 'launch', '--source', 'newsletter', '--medium', 'email', '-n', 'December mail', //
    ]);
    expect(code, 0, reason: err);
    expect(out, contains('Saved campaign "launch" for cards.'));
    expect(out, contains('App Store:   https://apps.apple.com/app/id111?pt=123456&ct=launch&mt=8'));
    expect(out, contains('utm_campaign%3Dlaunch'));

    final (_, again, _) = await run(['campaign', 'link', 'cards', 'launch', '--source', 'newsletter']);
    expect(again, contains('Updated campaign'));

    final (_, json, _) = await run(['campaign', 'list', '--json']);
    final list = jsonDecode(json) as List;
    expect(list.single, containsPair('name', 'launch'));
    final (_, text, _) = await run(['campaign', 'list', '--app', 'cards']);
    expect(text, contains('cards  launch  newsletter/link'));
  });

  test('without a provider token, App Store-only apps fail and others get a hint', () async {
    await writeConfig(token: '');
    final (code, _, err) = await run(['campaign', 'link', 'ios', 'launch']);
    expect(code, 1);
    expect(err, contains('app_store_provider_token'));
    final (ok, out, _) = await run(['campaign', 'link', 'cards', 'launch']);
    expect(ok, 0);
    expect(out, contains('No App Store link'));
    expect(out, contains('Google Play: https://play.google.com/'));
  });

  test('bad names, unknown apps and deletes', () async {
    await writeConfig();
    expect((await run(['campaign', 'link', 'cards', 'two words'])).$3, contains('letters, digits'));
    expect((await run(['campaign', 'link', 'nope', 'launch'])).$3, contains('No app "nope"'));
    expect((await run(['campaign', 'delete', 'cards', 'launch'])).$1, 1);
    await run(['campaign', 'link', 'cards', 'launch']);
    final (code, out, _) = await run(['campaign', 'delete', 'cards', 'launch']);
    expect(code, 0);
    expect(out, contains('Deleted'));
  });

  test('report shows saved campaigns and results', () async {
    await writeConfig();
    await run(['campaign', 'link', 'cards', 'launch']);
    final db = KestrelDatabase.open(p.join(dir.path, 'home', 'kestrel.db'));
    await db.saveCampaignResults(const [
      CampaignResultRecord(
        appId: 'cards',
        campaign: 'launch',
        channel: Channel.appStore,
        day: '2026-12-01',
        pageViews: 40,
        downloads: 4,
      ),
    ]);
    await db.close();
    final (code, out, err) = await run(['campaign', 'report', 'cards', '--from', '2026-12-01', '--to', '2026-12-07']);
    expect(code, 0, reason: err);
    expect(out, contains('Cards: campaigns, 2026-12-01 to 2026-12-07'));
    expect(out, matches(RegExp(r'launch\s+40\s+4\s+10\.0%')));
    final (_, csv, _) = await run(['campaign', 'report', 'cards', '--days', '7', '-f', 'csv', '-o', 'c.csv']);
    expect(csv, contains('Wrote'));
    expect(File(p.join(dir.path, 'c.csv')).readAsStringSync(), startsWith('campaign,saved,key'));
  });
}
