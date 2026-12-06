import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

class _Autocomplete implements AutocompleteSource {
  _Autocomplete(this.channel, this.answers, {this.failOn = const {}});

  @override
  final Channel channel;
  final Map<String, List<String>> answers;
  final Set<String> failOn;
  final asked = <String>[];

  @override
  Future<List<String>> suggest(String prefix, String country) async {
    asked.add(prefix);
    if (failOn.contains(prefix)) throw SourceFormatException('fake', 'broken');
    return answers[prefix] ?? const [];
  }
}

class _Search implements StoreSearchSource {
  _Search(this.channel, this.results);

  @override
  final Channel channel;
  final Map<String, List<StoreApp>> results;

  @override
  Future<List<StoreApp>> search(String keyword, String country, {int limit = 10}) async => results[keyword] ?? const [];
}

const _app = AppConfig(
  id: 'my-app',
  name: 'Dungeon Cards',
  model: BusinessModel.paid,
  appStoreId: '1',
  seeds: ['card game', 'roguelike'],
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('KeywordExpander', () {
    final source = _Autocomplete(Channel.appStore, {
      'card game': ['card game', 'card games free', 'card game online'],
      'card game ': ['card game online', 'card game for two'],
      'card game a': ['card game app'],
      'card game b': ['card game bluff'],
    });

    test('seeds first, then suggestions in order, without duplicates', () async {
      final keywords = await const KeywordExpander().expand(source, ['  Card   Game '], 'us');
      expect(keywords, ['card game', 'card games free', 'card game online', 'card game for two']);
    });

    test('alphabet adds long-tail keywords', () async {
      final keywords = await const KeywordExpander(alphabet: true).expand(source, ['card game'], 'us');
      expect(keywords, containsAll(['card game app', 'card game bluff']));
    });

    test('stops at maxKeywords', () async {
      source.asked.clear();
      final keywords = await const KeywordExpander(alphabet: true, maxKeywords: 3).expand(source, ['card game'], 'us');
      expect(keywords, hasLength(3));
      expect(source.asked.length, lessThan(5));
    });
  });

  group('suggestRelevance', () {
    test('core when every word of a seed is in the keyword', () {
      expect(suggestRelevance('best card game offline', _app), Relevance.core);
      expect(suggestRelevance('roguelike rpg', _app), Relevance.core);
    });
    test('related when it shares a word with seeds or the app name', () {
      expect(suggestRelevance('card tricks', _app), Relevance.related);
      expect(suggestRelevance('dungeon crawler', _app), Relevance.related);
    });
    test('no guess otherwise, and never irrelevant', () {
      expect(suggestRelevance('photo editor', _app), isNull);
    });
  });

  group('KeywordResearch', () {
    late KestrelDatabase db;
    setUp(() async {
      db = KestrelDatabase.memory();
      await db.syncApps([_app]);
    });
    tearDown(() => db.close());

    final strong = List.generate(10, (i) => StoreApp(id: '$i', title: 'Card Game $i', ratingsCount: 999999));
    final weak = [const StoreApp(id: '9', title: 'Other', ratingsCount: 0)];

    // "card game" appears at depth 1 (popularity 100). "card game duel"
    // appears once "card game" is typed: depth 9 of 14, so
    // 100 × (1 − 8/14) = 42.9, popularity 43.
    Map<Channel, AutocompleteSource> sources() => {
      Channel.appStore: _Autocomplete(Channel.appStore, {
        'card game': ['card game duel'],
        'c': ['card game'],
      }),
      Channel.google: _Autocomplete(Channel.google, {
        'card game': ['card game rules'],
        'c': ['card game rules', 'card game'],
      }),
    };

    KeywordResearch research({Map<Channel, AutocompleteSource>? autocomplete}) => KeywordResearch(
      db: db,
      autocomplete: autocomplete ?? sources(),
      search: {
        Channel.appStore: _Search(Channel.appStore, {'card game': strong, 'card game duel': weak}),
      },
      clock: () => DateTime(2026, 12, 6, 10),
    );

    test('scores, sorts by opportunity and labels every metric', () async {
      final report = await research().run(
        const ResearchRequest(
          seeds: ['card game'],
          countries: ['us'],
          channels: [Channel.appStore, Channel.google],
          app: _app,
        ),
      );
      expect(report.errors, isEmpty);
      expect(report.results, hasLength(4));

      final store = report.results.where((r) => r.channel == Channel.appStore).toList();
      final cardGame = store.firstWhere((r) => r.keyword == 'card game');
      expect(cardGame.popularity.value, 100);
      expect(cardGame.popularity.type, MetricType.estimated);
      expect(cardGame.difficulty!.value, 100);
      expect(cardGame.opportunity.value, 0);
      expect(cardGame.opportunity.type, MetricType.derived);
      expect(cardGame.suggestedRelevance, Relevance.core);
      expect(cardGame.topResults, hasLength(10));

      final duel = store.firstWhere((r) => r.keyword == 'card game duel');
      expect(duel.popularity.value, 43);
      expect(duel.difficulty!.value, 0);
      expect(duel.opportunity.value, 43);

      final google = report.results.firstWhere((r) => r.channel == Channel.google && r.keyword == 'card game');
      expect(google.difficulty, isNull);
      expect(google.popularity.value, 98); // depth 1, position 1
      expect(google.opportunity.value, google.popularity.value);

      final values = report.results.map((r) => r.opportunity.value).toList();
      expect(values, [...values]..sort((a, b) => b.compareTo(a)));
    });

    test('saves one snapshot per keyword per day, and the top results', () async {
      const request = ResearchRequest(seeds: ['card game'], countries: ['us'], channels: [Channel.appStore]);
      await research().run(request);
      await research().run(request);
      expect(await db.select(db.keywordSnapshots).get(), hasLength(2));
      expect(await db.select(db.competitors).get(), hasLength(11));
    });

    test('hides keywords marked irrelevant and uses set relevance', () async {
      await db.setRelevance('my-app', 'card game duel', Relevance.irrelevant);
      await db.setRelevance('my-app', 'Card  Game', Relevance.related);
      final report = await research().run(
        const ResearchRequest(seeds: ['card game'], countries: ['us'], channels: [Channel.appStore], app: _app),
      );
      expect(report.results.map((r) => r.keyword), ['card game']);
      expect(report.results.single.relevance, Relevance.related);
      expect(report.results.single.suggestedRelevance, isNull);
      expect(report.hiddenIrrelevant, 1);

      await db.setRelevance('my-app', 'card game duel', null);
      expect(await db.relevances('my-app'), {'card game': Relevance.related});
    });

    test('a broken source is reported and the rest still runs', () async {
      final report = await research(
        autocomplete: {
          ...sources(),
          Channel.googlePlay: _Autocomplete(Channel.googlePlay, {}, failOn: {'card game'}),
        },
      ).run(const ResearchRequest(seeds: ['card game'], countries: ['us']));
      expect(report.errors.single.channel, Channel.googlePlay);
      expect(report.errors.single.message, contains('expansion failed'));
      expect(report.results, isNotEmpty);
      expect(report.toJson()['errors'], hasLength(1));
    });

    test('Google keywords get Search Console data, and website queries with a seed join them', () async {
      final website = SearchConsoleReport(
        property: 'sc-domain:example.com',
        from: '2026-11-08',
        to: '2026-12-05',
        country: 'us',
        minImpressions: 50,
        generatedAt: DateTime(2026, 12, 6),
        queries: const [
          QueryPerformance(
            query: 'card game rules',
            impressions: 400,
            clicks: 2,
            position: 9.5,
            topPage: 'https://example.com/rules',
            contentOpportunity: true,
          ),
          QueryPerformance(
            query: 'how to play card game with kids',
            impressions: 90,
            clicks: 1,
            position: 14,
            topPage: 'https://example.com/blog/kids',
            contentOpportunity: true,
          ),
          QueryPerformance(
            query: 'photo editor',
            impressions: 900,
            clicks: 0,
            position: 40,
            topPage: 'https://example.com/',
            contentOpportunity: true,
          ),
        ],
      );
      final report = await research().run(
        ResearchRequest(
          seeds: const ['card game'],
          countries: const ['us'],
          channels: const [Channel.appStore, Channel.google],
          websiteSearch: {'us': website},
        ),
      );
      final google = {for (final r in report.results.where((r) => r.channel == Channel.google)) r.keyword: r};
      expect(google.keys, containsAll(['card game', 'card game rules', 'how to play card game with kids']));
      expect(google.keys, isNot(contains('photo editor')), reason: 'no seed in it');
      expect(google['card game rules']!.search!.impressions, 400);
      expect(google['card game']!.search, isNull);
      expect(
        report.results.where((r) => r.channel == Channel.appStore).every((r) => r.search == null),
        isTrue,
        reason: 'stores do not get website data',
      );
      expect(google['card game rules']!.toJson()['search_console'], containsPair('content_opportunity', true));

      final terminal = renderKeywordReport(report, ReportFormat.terminal);
      expect(terminal, contains('Web impr.'));
      final line = terminal.split('\n').firstWhere((l) => l.contains('card game rules'));
      expect(line, contains('0.5%'));
      expect(line, contains('!'));
      final csv = renderKeywordReport(report, ReportFormat.csv).split('\r\n');
      expect(csv.first, endsWith('web_impressions,web_clicks,web_ctr,web_position,web_top_page,content_opportunity'));
      expect(renderKeywordReport(report, ReportFormat.html), contains('Web impressions'));
    });

    test('matchesAnySeed needs every word of one seed', () {
      expect(matchesAnySeed('rules of the card game', ['card game']), isTrue);
      expect(matchesAnySeed('card tricks', ['card game']), isFalse);
      expect(matchesAnySeed('Solitaire Tips', ['card game', 'solitaire']), isTrue);
    });
  });
}
