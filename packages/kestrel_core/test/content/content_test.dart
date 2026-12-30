import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

const _property = 'sc-domain:example.com';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late KestrelDatabase db;

  setUp(() async {
    db = KestrelDatabase.memory();
    SearchQueryRecord row(String query, String page, int impressions, int clicks, double position) => SearchQueryRecord(
      day: '2026-12-03',
      query: query,
      page: 'https://example.com$page',
      country: 'br',
      impressions: impressions,
      clicks: clicks,
      position: position,
    );
    await SearchConsoleSync.save(db, _property, '2026-12-03', '2026-12-03', [
      row('card game rules', '/rules', 2000, 4, 6.2),
      row('how to play card game with kids', '/blog/kids', 300, 0, 18.0),
      row('kestrel cards', '/', 900, 300, 1.1),
      row('card game for two', '/blog/two', 30, 0, 9),
    ]);
    const app = AppConfig(id: 'cards', name: 'Cards', model: BusinessModel.paid, appStoreId: '1');
    await db.syncApps(const [app]);
    Future<void> snapshot(String keyword, Channel channel, int opportunity) async {
      final id = await db.keywordId(keyword, 'br', channel);
      await db.saveSnapshot(
        keywordId: id,
        day: '2026-12-05',
        popularity: opportunity,
        popularityType: MetricType.estimated,
        opportunity: opportunity,
      );
    }

    await snapshot('card game strategy', Channel.google, 62);
    await snapshot('card game rules', Channel.google, 80);
    await snapshot('card game free', Channel.google, 70);
    await snapshot('card game tips', Channel.google, 12);
    await snapshot('card game app', Channel.appStore, 90);
    await db.setRelevance('cards', 'card game free', Relevance.irrelevant);
  });
  tearDown(() => db.close());

  test('suggestions come from Search Console opportunities and Google keyword gaps', () async {
    final suggestions = await ContentPlanner(db).suggest(property: _property, country: 'br');
    expect(suggestions.map((s) => (s.kind, s.keyword, s.score)), [
      (ContentKind.improvePage, 'card game rules', 83),
      (ContentKind.newPost, 'card game strategy', 62),
      (ContentKind.newPost, 'how to play card game with kids', 62),
    ]);
    final rules = suggestions.first;
    expect(rules.page, 'https://example.com/rules');
    expect(rules.reason, contains('position 6.2'));
    expect(rules.source, contains('Google Search Console'));
    expect(suggestions[1].reason, contains('no Search Console impressions'));
    expect(
      suggestions.map((s) => s.keyword),
      isNot(anyOf(contains('card game free'), contains('card game tips'), contains('card game app'))),
      reason: 'irrelevant, too small, or a store keyword',
    );
    expect(ContentPlanner.searchScore(10000), 100);
    expect(ContentPlanner.searchScore(0), 0);
  });

  test('without a website, keyword gaps still come through', () async {
    final suggestions = await ContentPlanner(db).suggest(limit: 1);
    expect(suggestions.single.keyword, 'card game rules');
    expect(suggestions.single.reason, isNot(contains('Search Console')));
  });

  test('renders every format with the reason and the review reminder', () async {
    final suggestions = await ContentPlanner(db).suggest(property: _property, country: 'br');
    final terminal = renderContentSuggestions(suggestions, ReportFormat.terminal);
    expect(terminal, contains(' 1. [83] Improve page: card game rules (BR)'));
    expect(terminal, contains('Kestrel never publishes'));
    expect(renderContentSuggestions(suggestions, ReportFormat.csv), startsWith('score,kind,keyword'));
    expect(renderContentSuggestions(suggestions, ReportFormat.html), contains('<td>New post</td>'));
    expect(renderContentSuggestions(suggestions, ReportFormat.json), contains('"kind": "improve_page"'));
    expect(renderContentSuggestions(const [], ReportFormat.terminal), contains('No content suggestions yet'));
  });

  test('drafts are marked for review, outline related searches and read back', () async {
    final planner = ContentPlanner(db);
    final suggestion = (await planner.suggest(property: _property, country: 'br')).first;
    final related = await planner.related('card game', property: _property, country: 'br');
    expect(related.first, 'card game rules', reason: 'most impressions first');
    expect(related, contains('how to play card game with kids'));
    expect(related, isNot(contains('card game')));

    final draft = buildContentDraft(suggestion, related: related, now: DateTime(2026, 12, 6));
    final front = readFrontMatter(draft);
    expect(front['status'], 'draft');
    expect(front['review'], 'required');
    expect(front['keyword'], 'card game rules');
    expect(front['page'], 'https://example.com/rules');
    expect(draft, contains('Kestrel never publishes'));
    expect(draft, contains('| 2000 | 4 | 0.2% | 6.2 | https://example.com/rules |'));
    expect(draft, contains('### How to play card game with kids?'), reason: 'questions become FAQ entries');
    expect(draft, contains('### Card Game For Two'));
    expect(draft, contains('- [ ] Written and checked by a person'));
  });

  test('one page per topic: accents, plurals and filler words do not make a new one', () {
    expect(topicWords('Quantos decibéis tem um raio?'), {'decibel', 'raio'});
    expect(sameTopic('medir decibéis celular', 'medir decibeis pelo celular'), isTrue);
    expect(sameTopic('medir decibéis', 'medir decibéis online grátis'), isTrue, reason: 'one narrows the other');
    expect(sameTopic('quantos decibéis tem um raio', 'quantos decibéis tem um trovão'), isFalse);
    expect(sameTopic('quantos decibéis', 'quantos decibéis tem um raio'), isFalse, reason: 'one shared word');
    expect(sameTopic('how many', 'how many'), isTrue, reason: 'only filler words');
    expect(sameTopic('how many', 'how much'), isFalse);
  });

  test('keywords one page answers become one suggestion', () async {
    final id = await db.keywordId('strategy for card games', 'br', Channel.google);
    await db.saveSnapshot(
      keywordId: id,
      day: '2026-12-05',
      popularity: 40,
      popularityType: MetricType.estimated,
      opportunity: 40,
    );
    final grouped = await ContentPlanner(db).suggest(property: _property, country: 'br');
    expect(grouped, hasLength(3));
    expect(grouped.firstWhere((s) => s.keyword == 'card game strategy').variants, ['strategy for card games']);
    final all = await ContentPlanner(db).suggest(property: _property, country: 'br', group: false);
    expect(all.map((s) => s.keyword), contains('strategy for card games'));
  });

  test('existing posts are not suggested again, and improved when Google shows them', () async {
    final suggestions = await ContentPlanner(db).suggest(
      property: _property,
      country: 'br',
      existing: const [
        ExistingPost(path: 'strategy.md', keyword: 'card game strategy'),
        ExistingPost(path: 'kids.md', keyword: 'play card game with kids'),
      ],
    );
    expect(suggestions.map((s) => (s.kind, s.keyword)), [
      (ContentKind.improvePage, 'card game rules'),
      (ContentKind.improvePage, 'how to play card game with kids'),
    ]);
    expect(suggestions.last.reason, contains('kids.md is already about it'));
  });

  test('a template is filled with YAML-safe values, and unknown placeholders are refused', () {
    const suggestion = ContentSuggestion(
      kind: ContentKind.newPost,
      keyword: 'what is "uno": rules',
      country: 'br',
      score: 62,
      reason: 'Because.',
      source: 'Tests',
    );
    final now = DateTime(2026, 12, 6);
    final draft = fillDraftTemplate(
      '---\n# %reason%\ntitle: %title%\nday: %date%\n---\n## %keyword%\n%related%\n%questions%\n100% sure\n',
      suggestion,
      related: ['uno cards', 'how to play uno'],
      now: now,
    );
    expect(
      draft,
      '---\n# Because.\ntitle: "What is \\"uno\\": rules?"\nday: 2026-12-06\n---\n'
      '## what is "uno": rules\n- uno cards\n### How to play uno?\n\n100% sure\n',
    );
    expect(readFrontMatter(draft)['title'], 'What is "uno": rules?');
    expect(
      () => fillDraftTemplate('a\n%nope%', suggestion, now: now),
      throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('%nope% on line 2'))),
    );
  });

  test('slugs and paths', () {
    expect(slugify('Como jogar Paciência?'), 'como-jogar-paciencia');
    expect(slugify('!!!'), 'draft');
    expect(slugify('a' * 80).length, 60);
    expect(draftPath('/d', 'Card Game', 'br'), '/d/card-game-br.md');
    expect(isQuestion('como jogar paciencia'), isTrue);
    expect(isQuestion('card game rules'), isFalse);
    expect(readFrontMatter('no front matter'), isEmpty);
    expect(readFrontMatter('---\ntitle: "A \\"b\\""\n---\n')['title'], 'A "b"');
  });
}
