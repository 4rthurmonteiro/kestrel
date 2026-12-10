import 'package:flutter_test/flutter_test.dart';
import 'package:kestrel_app/main.dart';
import 'package:kestrel_app/src/keyword_table_model.dart';
import 'package:kestrel_app/src/ranking_chart.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const _app = AppConfig(id: 'cards', name: 'Cards', model: BusinessModel.paid, appStoreId: '1', playPackage: 'a.b');

Future<KestrelDatabase> _seeded() async {
  final db = KestrelDatabase.memory();
  await db.syncApps([_app]);
  Future<int> kw(String k, String c, Channel ch, int pop, int? diff, int opp) async {
    final id = await db.keywordId(k, c, ch);
    await db.saveSnapshot(
      keywordId: id,
      day: '2026-12-01',
      popularity: pop,
      popularityType: MetricType.estimated,
      difficulty: diff,
      opportunity: opp,
    );
    return id;
  }

  final card = await kw('card game', 'us', Channel.appStore, 80, 60, 32);
  await kw('solitaire', 'br', Channel.googlePlay, 50, 10, 45);
  await kw('deckbuilder', 'us', Channel.google, 30, null, 30);
  for (final (day, pos) in [('2026-12-01', 14), ('2026-12-02', null), ('2026-12-03', 9), ('2026-12-04', 7)]) {
    await db.saveRanking('cards', card, day, pos, 200);
  }
  await db.setRelevance('cards', 'card game', Relevance.core);
  return db;
}

List<String> _keywordColumn(WidgetTester tester) {
  final table = tester.widget<DataTable>(find.byType(DataTable).first);
  return [for (final r in table.rows) ((r.cells.first.child as Text).data!)];
}

void main() {
  testWidgets('keyword table sorts, filters and shows ranking history', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await tester.runAsync(_seeded);
    addTearDown(() => tester.runAsync(db!.close));

    await tester.pumpWidget(KestrelApp(databasePath: 'memory', database: db));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Default sort: opportunity, highest first.
    expect(_keywordColumn(tester), ['solitaire', 'card game', 'deckbuilder']);
    expect(find.text('~80'), findsOneWidget, reason: 'estimated values are marked');
    expect(find.text('core'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);

    await tester.tap(find.text('Keyword'));
    await tester.pumpAndSettle();
    expect(_keywordColumn(tester), ['card game', 'deckbuilder', 'solitaire']);

    await tester.tap(find.byKey(const Key('channel-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google Play').last);
    await tester.pumpAndSettle();
    expect(_keywordColumn(tester), ['solitaire']);

    await tester.tap(find.byKey(const Key('channel-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All channels').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), 'CARD');
    await tester.pumpAndSettle();
    expect(_keywordColumn(tester), ['card game']);

    await tester.tap(find.text('card game'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Ranking for "card game"'), findsOneWidget);
    expect(find.byType(RankingChart), findsOneWidget);

    // Text can be selected with the mouse and copied.
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
      return null;
    });
    // The title can wrap, so this drags from its first line to its last.
    final title = tester.getRect(find.text('Ranking for "card game"'));
    final drag = await tester.startGesture(title.topLeft + const Offset(1, 5), kind: PointerDeviceKind.mouse);
    await tester.pump();
    await drag.moveTo(title.center);
    await tester.pump();
    await drag.moveTo(title.bottomRight - const Offset(1, 5));
    await drag.up();
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Ranking for "card game"'));
    Actions.invoke(context, CopySelectionTextIntent.copy);
    await tester.pumpAndSettle();
    expect(copied.single, 'Ranking for "card game"');

    await tester.tap(find.byTooltip('Copy table'));
    await tester.pumpAndSettle();
    expect(copied.last.split('\n'), hasLength(2), reason: 'only the filtered rows, and the header');
    expect(copied.last.split('\n').last, 'card game\tUS\tApp Store\t~80\t60\t32\tcore\t7');

    await tester.tap(find.byTooltip('Table'));
    await tester.pumpAndSettle();
    expect(find.text('>200'), findsOneWidget);
    expect(find.text('2026-12-04'), findsOneWidget);
  });

  testWidgets('a keyword the app never ranked for says so instead of a chart', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await tester.runAsync(() async {
      final db = await _seeded();
      await db.saveRanking('cards', await db.keywordId('solitaire', 'br', Channel.googlePlay), '2026-12-04', null, 30);
      return db;
    });
    addTearDown(() => tester.runAsync(db!.close));
    await tester.pumpWidget(KestrelApp(databasePath: 'memory', database: db));
    Future<void> settle() async {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
    }

    await settle();
    await tester.tap(find.text('solitaire'));
    await settle();
    expect(find.textContaining('Cards is not in the top 30 results for "solitaire" yet.'), findsOneWidget);
    expect(find.byType(RankingChart), findsNothing);
    await tester.tap(find.byTooltip('Table'));
    await tester.pumpAndSettle();
    expect(find.text('2026-12-04'), findsOneWidget);
  });

  test('missing values sort last both ways and relevance filters', () {
    const rows = [
      KeywordOverview(keywordId: 1, keyword: 'a', country: 'us', channel: Channel.appStore, popularity: 10),
      KeywordOverview(keywordId: 2, keyword: 'b', country: 'us', channel: Channel.appStore),
      KeywordOverview(
        keywordId: 3,
        keyword: 'c',
        country: 'br',
        channel: Channel.google,
        popularity: 20,
        relevance: Relevance.irrelevant,
      ),
    ];
    List<String> sorted(bool asc, [KeywordFilter f = const KeywordFilter()]) => [
      for (final r in filterAndSort(rows, f, KeywordColumn.popularity, ascending: asc)) r.keyword,
    ];
    expect(sorted(true), ['a', 'c', 'b']);
    expect(sorted(false), ['c', 'a', 'b']);
    expect(sorted(true, const KeywordFilter(relevance: RelevanceFilter.unset)), ['a', 'b']);
    expect(sorted(true, const KeywordFilter(country: 'br')), ['c']);
  });

  testWidgets('the chart paints in light and dark with unranked days', (tester) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: const Scaffold(
            body: SizedBox(
              width: 600,
              height: 320,
              child: RankingChart(
                points: [
                  RankingPoint('2026-12-01', 30, 200),
                  RankingPoint('2026-12-02', null, 200),
                  RankingPoint('2026-12-05', 4, 200),
                ],
              ),
            ),
          ),
        ),
      );
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: tester.getCenter(find.byType(RankingChart)));
      await gesture.moveTo(tester.getCenter(find.byType(RankingChart)));
      await tester.pump();
      await gesture.removePointer();
      expect(tester.takeException(), isNull);
    }
  });
}
