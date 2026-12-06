import 'package:drift/drift.dart' hide isNull;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late KestrelDatabase db;
  setUp(() async {
    db = KestrelDatabase.memory();
    await db.syncApps([
      const AppConfig(id: 'cards', name: 'Cards', model: BusinessModel.paid, appStoreId: '1', playPackage: 'a.b'),
    ]);
  });
  tearDown(() => db.close());

  test('records, lists and deletes changes', () async {
    final first = await db.recordMetadataChange('cards', Channel.appStore, '2026-11-01', ' New subtitle ');
    final second = await db.recordMetadataChange('cards', Channel.googlePlay, '2026-12-01', 'New title');
    expect(first.note, 'New subtitle');
    expect((await db.metadataChangesFor('cards')).map((c) => c.id), [second.id, first.id]);
    expect(await db.deleteMetadataChange(first.id), isTrue);
    expect(await db.metadataChange(first.id), isNull);
    expect(() => db.recordMetadataChange('cards', Channel.google, '2026-12-01', 'x'), throwsArgumentError);
    expect(() => db.recordMetadataChange('cards', Channel.appStore, '12/01/2026', 'x'), throwsArgumentError);
  });

  test('compares rankings in the window before and after a change', () async {
    final up = await db.keywordId('card game', 'us', Channel.appStore);
    final entered = await db.keywordId('solitaire', 'us', Channel.appStore);
    final otherStore = await db.keywordId('card game', 'us', Channel.googlePlay);
    // Before: 2026-11-28..30, after: 2026-12-01..03 with a window of 3.
    final days = [
      '2026-11-27',
      '2026-11-28',
      '2026-11-29',
      '2026-11-30',
      '2026-12-01',
      '2026-12-02',
      '2026-12-03',
      '2026-12-04',
    ];
    final upPositions = [1, 20, 18, null, 10, 8, 6, 1];
    for (var i = 0; i < days.length; i++) {
      await db.saveRanking('cards', up, days[i], upPositions[i], 200);
      await db.saveRanking('cards', entered, days[i], i < 4 ? null : 50, 200);
      await db.saveRanking('cards', otherStore, days[i], 3, 50);
    }
    final change = await db.recordMetadataChange('cards', Channel.appStore, '2026-12-01', 'Keywords field');

    final result = await db.compareAroundChange(change, window: 3);
    expect(result.keywords.map((k) => k.keyword), ['card game', 'solitaire']);
    final card = result.keywords.first;
    expect(card.daysBefore, 3);
    expect(card.rankedBefore, 2);
    expect(card.averageBefore, 19);
    expect(card.daysAfter, 3);
    expect(card.averageAfter, 8);
    expect(card.change, 11);
    final solitaire = result.keywords.last;
    expect(solitaire.averageBefore, isNull);
    expect(solitaire.rankedAfter, 3);
    expect(solitaire.change, isNull);
    expect(result.toJson()['window_days'], 3);
  });
}
