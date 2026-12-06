import 'package:drift/drift.dart' hide isNull;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

class _FakeRanking implements RankingSource {
  _FakeRanking(this.channel, this.results, {this.rankingDepth = 50});

  @override
  final Channel channel;
  @override
  final int rankingDepth;
  final Map<String, List<String>> results;
  final calls = <String>[];

  @override
  Future<List<String>> rankedIds(String keyword, String country) async {
    calls.add('$keyword $country');
    final ids = results['$keyword $country'];
    if (ids == null) throw SourceHttpException('Fake', 503);
    return ids;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late KestrelDatabase db;
  setUp(() => db = KestrelDatabase.memory());
  tearDown(() => db.close());

  const both = AppConfig(
    id: 'both',
    name: 'Both',
    model: BusinessModel.paid,
    appStoreId: '111',
    playPackage: 'com.a.both',
    track: ['card game'],
  );
  const play = AppConfig(
    id: 'play',
    name: 'Play',
    model: BusinessModel.paid,
    playPackage: 'com.a.play',
    track: ['card game', 'solitaire'],
  );

  test('records positions per store, shares searches and reports changes', () async {
    final appStore = _FakeRanking(Channel.appStore, {
      'card game br': ['9', '111'],
    }, rankingDepth: 200);
    final googlePlay = _FakeRanking(Channel.googlePlay, {
      'card game br': ['com.a.play', 'x', 'com.a.both'],
      'solitaire br': ['x'],
    });
    var now = DateTime(2026, 12, 5, 9);
    final tracker = RankTracker(
      db: db,
      sources: {Channel.appStore: appStore, Channel.googlePlay: googlePlay},
      clock: () => now,
    );

    final first = await tracker.run([both, play], ['br']);
    expect(first.day, '2026-12-05');
    expect(first.errors, isEmpty);
    expect(first.results.map((r) => '${r.appId} ${r.keyword} ${r.channel.name} ${r.position}'), [
      'both card game appStore 2',
      'both card game googlePlay 3',
      'play card game googlePlay 1',
      'play solitaire googlePlay null',
    ]);
    expect(googlePlay.calls, ['card game br', 'solitaire br'], reason: 'one search per keyword');
    expect(first.results.first.searchedDepth, 200);
    expect(first.results.every((r) => !r.hadPrevious), isTrue);

    now = DateTime(2026, 12, 6, 9);
    googlePlay.results['card game br'] = ['com.a.both', 'com.a.play'];
    final second = await tracker.run([both, play], ['br']);
    final bothPlay = second.results.firstWhere((r) => r.appId == 'both' && r.channel == Channel.googlePlay);
    expect(bothPlay.position, 1);
    expect(bothPlay.previousPosition, 3);
    expect(bothPlay.previousDay, '2026-12-05');
    expect(bothPlay.change, 2);
    final playCard = second.results.firstWhere((r) => r.appId == 'play' && r.keyword == 'card game');
    expect(playCard.change, -1);
  });

  test('running twice on the same day updates the row', () async {
    final source = _FakeRanking(Channel.googlePlay, {
      'card game br': ['com.a.both'],
    });
    final tracker = RankTracker(db: db, sources: {Channel.googlePlay: source}, clock: () => DateTime(2026, 12, 6));
    await tracker.run([both], ['br']);
    source.results['card game br'] = ['x', 'com.a.both'];
    final again = await RankTracker(
      db: db,
      sources: {Channel.googlePlay: source},
      clock: () => DateTime(2026, 12, 6, 23),
    ).run([both], ['br']);
    expect(again.results.single.hadPrevious, isFalse, reason: 'the same day is not a previous result');
    final rows = await db.select(db.rankings).get();
    expect(rows.single.position, 2);
    expect(rows.single.searchedDepth, 50);
  });

  test('a failing search is reported and the run continues', () async {
    final source = _FakeRanking(Channel.googlePlay, {
      'card game us': ['com.a.play'],
    });
    final report = await RankTracker(
      db: db,
      sources: {Channel.googlePlay: source},
      clock: () => DateTime(2026, 12, 6),
    ).run([play], ['br', 'us']);
    expect(report.results.map((r) => '${r.keyword} ${r.country}'), ['card game us']);
    expect(report.errors.map((e) => '${e.keyword} ${e.country}'), ['card game br', 'solitaire br', 'solitaire us']);
    expect(report.errors.first.message, contains('503'));
    expect(report.toJson()['errors'], hasLength(3));
  });
}
