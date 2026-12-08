import 'package:flutter_test/flutter_test.dart';
import 'package:kestrel_app/main.dart';
import 'package:kestrel_app/src/website_page.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

/// Synthetic Search Console rows, as kestrel sync would save them.
Future<KestrelDatabase> seededWebsite() async {
  final db = KestrelDatabase.memory();
  SearchQueryRecord row(
    String day,
    String query,
    String page,
    String country,
    int impressions,
    int clicks,
    double position,
  ) => SearchQueryRecord(
    day: day,
    query: query,
    page: 'https://example.com$page',
    country: country,
    impressions: impressions,
    clicks: clicks,
    position: position,
  );
  await SearchConsoleSync.save(db, 'sc-domain:example.com', '2026-11-01', '2026-12-04', [
    row('2026-12-04', 'card game rules', '/rules', 'br', 640, 3, 8.4),
    row('2026-12-03', 'card game rules', '/rules', 'us', 210, 2, 11.2),
    row('2026-12-04', 'kestrel cards', '/', 'br', 380, 152, 1.1),
    row('2026-12-02', 'how to play solitaire', '/blog/solitaire', 'br', 300, 4, 14.8),
    row('2026-12-01', 'best card games offline', '/blog/offline', 'us', 260, 22, 6.3),
    row('2026-12-04', 'kestrel app', '/', 'br', 95, 41, 1.0),
    row('2026-11-30', 'deckbuilder tips', '/blog/deckbuilder', 'br', 70, 0, 18.5),
    row('2026-12-03', 'card game for two', '/blog/two-players', 'br', 40, 1, 9.0),
  ]);
  return db;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
  await tester.pumpAndSettle();
}

Future<KestrelDatabase> _open(WidgetTester tester, Future<KestrelDatabase> Function() seed) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = (await tester.runAsync(seed))!;
  addTearDown(() => tester.runAsync(db.close));
  await tester.pumpWidget(KestrelApp(databasePath: 'memory', database: db, initialPage: 2));
  await _settle(tester);
  return db;
}

void main() {
  testWidgets('website page lists queries, totals and content opportunities', (tester) async {
    await _open(tester, seededWebsite);
    expect(find.textContaining('sc-domain:example.com · 2026-11-07 to 2026-12-04'), findsOneWidget);
    expect(find.byType(QueryTable), findsOneWidget);
    expect(find.text('card game rules'), findsOneWidget);
    expect(find.text('1995'), findsOneWidget, reason: 'total impressions');
    // Site CTR 225 / 1995 = 11.3%: rules, solitaire and deckbuilder are under half of it.
    expect(find.text('!'), findsNWidgets(3));

    await tester.scrollUntilVisible(
      find.byType(SuggestionList),
      300,
      scrollable: find.descendant(of: find.byKey(const Key('website-list')), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('Improve page: card game rules'), findsOneWidget);
    expect(find.textContaining('New post: how to play solitaire'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('only-opportunities')),
      -300,
      scrollable: find.descendant(of: find.byKey(const Key('website-list')), matching: find.byType(Scrollable)).first,
    );

    await tester.tap(find.byKey(const Key('only-opportunities')));
    await tester.pumpAndSettle();
    expect(find.text('kestrel cards'), findsNothing);
    expect(find.text('how to play solitaire'), findsOneWidget);

    await tester.tap(find.byKey(const Key('website-country')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('US').last);
    await _settle(tester);
    expect(find.textContaining('· US'), findsOneWidget);
    expect(find.text('how to play solitaire'), findsNothing);

    await tester.tap(find.text('7 days'));
    await _settle(tester);
    expect(find.textContaining('2026-11-28 to 2026-12-04'), findsOneWidget);
  });

  testWidgets('without Search Console data the page says how to get it', (tester) async {
    await _open(tester, () async => KestrelDatabase.memory());
    expect(find.textContaining('connect Google Search Console'), findsOneWidget);
  });
}
