import 'package:drift/drift.dart' hide isNull;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late KestrelDatabase db;
  setUp(() => db = KestrelDatabase.memory());
  tearDown(() => db.close());

  const app = AppConfig(id: 'cards', name: 'Cards', model: BusinessModel.paid, appStoreId: '1');

  Future<void> snapshot(int id, String day, int popularity) => db.saveSnapshot(
    keywordId: id,
    day: day,
    popularity: popularity,
    popularityType: MetricType.estimated,
    difficulty: 10,
    opportunity: popularity - 5,
  );

  test('overview merges the latest snapshot, ranking and relevance', () async {
    await db.syncApps([app]);
    final researched = await db.keywordId('card game', 'us', Channel.appStore);
    final trackedOnly = await db.keywordId('solitaire', 'us', Channel.appStore);
    final other = await db.keywordId('poker', 'br', Channel.google);
    await snapshot(researched, '2026-12-01', 40);
    await snapshot(researched, '2026-12-05', 60);
    await snapshot(other, '2026-12-05', 30);
    await db.saveRanking('cards', researched, '2026-12-04', 9, 200);
    await db.saveRanking('cards', researched, '2026-12-06', 7, 200);
    await db.saveRanking('cards', trackedOnly, '2026-12-06', null, 200);
    await db.setRelevance('cards', 'card game', Relevance.core);

    final all = await db.keywordOverview(appId: 'cards');
    expect(all.map((o) => o.keyword), ['card game', 'poker', 'solitaire']);
    final card = all.first;
    expect(card.snapshotDay, '2026-12-05');
    expect(card.popularity, 60);
    expect(card.opportunity, 55);
    expect(card.position, 7);
    expect(card.rankingDay, '2026-12-06');
    expect(card.relevance, Relevance.core);
    final solitaire = all.last;
    expect(solitaire.popularity, isNull);
    expect(solitaire.isTracked, isTrue);
    expect(solitaire.position, isNull);
    expect(all[1].isTracked, isFalse);

    final noApp = await db.keywordOverview();
    expect(noApp.map((o) => o.keyword), ['card game', 'poker']);
  });

  test('history queries are ordered and filtered by day', () async {
    await db.syncApps([app]);
    final id = await db.keywordId('card game', 'us', Channel.appStore);
    for (final (day, position) in [('2026-12-03', 12), ('2026-12-01', 20), ('2026-12-02', null)]) {
      await db.saveRanking('cards', id, day, position, 200);
    }
    await snapshot(id, '2026-12-02', 50);
    await snapshot(id, '2026-12-01', 45);

    final history = await db.rankingHistory('cards', id);
    expect(history.map((p) => p.day), ['2026-12-01', '2026-12-02', '2026-12-03']);
    expect(history.map((p) => p.position), [20, null, 12]);
    expect((await db.rankingHistory('cards', id, from: '2026-12-02', to: '2026-12-02')).single.position, isNull);
    expect((await db.snapshotHistory(id)).map((s) => s.popularity), [45, 50]);

    final between = await db.rankingsBetween('cards', '2026-12-02', '2026-12-03');
    expect(between.map((e) => '${e.$1.keyword} ${e.$2.day}'), ['card game 2026-12-02', 'card game 2026-12-03']);
  });

  test('an empty database has an empty overview', () async {
    expect(await db.keywordOverview(appId: 'nope'), isEmpty);
  });
}
