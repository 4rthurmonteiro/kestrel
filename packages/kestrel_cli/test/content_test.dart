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

  group("the website's own posts and format", () {
    late File post;
    setUp(() async {
      await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps: []
website:
  search_console_property: $property
  drafts_dir: drafts
  draft_template: template.md
  posts_dirs: [posts]
''');
      await File(p.join(dir.path, 'template.md')).writeAsString('---\nkeyword: %keyword%\n---\n%trend%\n');
      post = File(p.join(dir.path, 'posts', 'solitaire.md'));
      await post.create(recursive: true);
      await post.writeAsString("---\nkeyword: 'solitaire tips'\n---\n");
    });

    test('draft fills the template, named by its address, and warns about a similar post', () async {
      final (code, _, err) = await run(['content', 'draft', 'tips for solitaire', '--country', 'br']);
      expect(code, 0, reason: err);
      expect(err, contains('${post.path} already covers "solitaire tips"'));
      final draft = File(p.join(dir.path, 'drafts', 'tips-for-solitaire.md'));
      expect(await draft.readAsString(), '---\nkeyword: "tips for solitaire"\n---\nnot checked\n');
    });

    test('a missing posts folder or template is an error, not a repeated post', () async {
      await File(p.join(dir.path, 'template.md')).delete();
      expect((await run(['content', 'draft', 'x'])).$3, contains('draft_template does not exist'));
      await Directory(p.join(dir.path, 'posts')).delete(recursive: true);
      final (code, _, err) = await run(['content', 'suggest']);
      expect(code, 1);
      expect(err, contains('website.posts_dirs does not exist'));
    });
  });

  test('--trends needs a country', () async {
    expect((await run(['content', 'suggest', '--trends'])).$1, 64);
    expect((await run(['content', 'draft', 'x', '--trends'])).$1, 64);
  });
}
