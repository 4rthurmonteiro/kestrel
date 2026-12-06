import 'dart:io';

import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

// Content commands read saved data only: any network request fails the test.
void main() {
  late Directory dir;
  late Map<String, String> env;
  const property = 'sc-domain:example.com';

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_content');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
    await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps: []
website:
  search_console_property: $property
  drafts_dir: blog/drafts
''');
    final db = KestrelDatabase.open(p.join(dir.path, 'home', 'kestrel.db'));
    await SearchConsoleSync.save(db, property, '2026-12-03', '2026-12-03', const [
      SearchQueryRecord(
        day: '2026-12-03',
        query: 'card game rules',
        page: 'https://example.com/rules',
        country: 'br',
        impressions: 2000,
        clicks: 4,
        position: 6.2,
      ),
      SearchQueryRecord(
        day: '2026-12-03',
        query: 'how to play card game rules for kids',
        page: 'https://example.com/rules',
        country: 'br',
        impressions: 40,
        clicks: 1,
        position: 12,
      ),
      SearchQueryRecord(
        day: '2026-12-03',
        query: 'kestrel',
        page: 'https://example.com/',
        country: 'br',
        impressions: 900,
        clicks: 300,
        position: 1,
      ),
    ]);
    await db.close();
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
        httpClient: () => MockClient((r) async => fail('content made a request to ${r.url}')),
        clock: () => DateTime(2026, 12, 6),
      ),
    ).run(args);
    return (code, '$out', '$err');
  }

  test('suggest lists opportunities with their reason', () async {
    final (code, out, err) = await run(['content', 'suggest']);
    expect(code, 0, reason: err);
    expect(out, contains('[83] Improve page: card game rules'));
    expect(out, contains('Kestrel never publishes'));
    final (_, json, _) = await run(['content', 'suggest', '-f', 'json']);
    expect(json, contains('"kind": "improve_page"'));
  });

  test('draft saves a file for review, never overwrites, and list shows it', () async {
    final (code, out, err) = await run(['content', 'draft', 'card', 'game', 'rules', '--country', 'br']);
    expect(code, 0, reason: err);
    final file = File(p.join(dir.path, 'blog', 'drafts', 'card-game-rules-br.md'));
    expect(out, contains('Saved a draft for review: ${file.path}'));
    expect(out, contains('Why: 2000 impressions'));
    final draft = await file.readAsString();
    expect(readFrontMatter(draft)['status'], 'draft');
    expect(draft, contains('### How to play card game rules for kids?'));

    await file.writeAsString('my edits');
    final (again, _, refused) = await run(['content', 'draft', 'card game rules', '--country', 'br']);
    expect(again, 1);
    expect(refused, contains('--force'));
    expect(await file.readAsString(), 'my edits');
    expect((await run(['content', 'draft', 'card game rules', '--country', 'br', '--force'])).$1, 0);

    final (_, list, _) = await run(['content', 'list']);
    expect(list, contains('draft    card-game-rules-br.md  card game rules, 2026-12-06'));
  });

  test('a keyword without data still gets an outline, and says so', () async {
    final (code, out, _) = await run(['content', 'draft', 'solitaire tips', '--dir', 'elsewhere']);
    expect(code, 0);
    expect(out, contains('No data behind this keyword yet'));
    expect(await File(p.join(dir.path, 'elsewhere', 'solitaire-tips.md')).exists(), isTrue);
  });
}
