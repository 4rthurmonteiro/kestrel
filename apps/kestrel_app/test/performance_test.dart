import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:kestrel_app/main.dart';
import 'package:kestrel_app/src/daily_chart.dart';
import 'package:kestrel_app/src/performance_page.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

const _paid = AppConfig(id: 'cards', name: 'Cards', model: BusinessModel.paid, appStoreId: '1', playPackage: 'a.b');
const _free = AppConfig(
  id: 'puzzle',
  name: 'Puzzle',
  model: BusinessModel.free,
  monetization: {Monetization.ads, Monetization.subscription},
  playPackage: 'c.d',
);

/// A week of synthetic performance data for one paid and one free app.
Future<KestrelDatabase> seededPerformance() async {
  final db = KestrelDatabase.memory();
  await db.syncApps(const [_paid, _free]);
  for (var i = 0; i < 7; i++) {
    final day = '2026-12-0${i + 1}';
    await db.saveStoreMetrics([
      for (final (country, scale) in [('br', 2), ('us', 1)])
        StoreMetricRecord(
          appId: 'cards',
          channel: Channel.appStore,
          day: day,
          country: country,
          impressions: 900 * scale + i * 40,
          pageViews: 200 * scale + i * 10,
          downloads: 12 * scale + i,
        ),
    ]);
    await db.saveRevenue([
      RevenueRecord(
        appId: 'cards',
        channel: Channel.googlePlay,
        day: day,
        country: 'br',
        kind: RevenueKind.app,
        currency: 'BRL',
        units: 3 + i % 3,
        grossMicros: (3 + i % 3) * 9900000,
        proceedsMicros: ((3 + i % 3) * 9900000 * 0.85).round(),
        proceedsCurrency: 'BRL',
        proceedsType: MetricType.estimated,
      ),
    ]);
    await db
        .into(db.engagements)
        .insert(EngagementsCompanion.insert(appId: 'puzzle', day: day, dau: Value(800 + i * 25), mau: Value(9000)));
    await db
        .into(db.adRevenues)
        .insert(
          AdRevenuesCompanion.insert(
            appId: 'puzzle',
            day: day,
            country: 'br',
            earningsMicros: 4000000 + i * 300000,
            currency: 'BRL',
            impressions: Value(5000 + i * 200),
          ),
        );
  }
  await db.saveSubscriptions(const [
    SubscriptionRecord(
      appId: 'puzzle',
      channel: Channel.googlePlay,
      day: '2026-12-01',
      country: 'br',
      activePaid: 120,
      newPaid: 9,
      newTrial: 20,
      trialConverted: 6,
      cancelled: 4,
    ),
  ]);
  await db
      .into(db.retentions)
      .insert(
        RetentionsCompanion.insert(
          appId: 'puzzle',
          cohortDay: '2026-12-01',
          cohortSize: 100,
          day1: const Value(42),
          day7: const Value(18),
        ),
      );
  await db.saveCampaign(appId: 'cards', name: 'launch', source: 'newsletter', medium: 'email');
  await db.saveCampaignResults(const [
    CampaignResultRecord(
      appId: 'cards',
      campaign: 'launch',
      channel: Channel.appStore,
      day: '2026-12-02',
      pageViews: 50,
      downloads: 5,
    ),
    CampaignResultRecord(appId: 'cards', campaign: 'ig', channel: Channel.appStore, day: '2026-12-03', downloads: 2),
  ]);
  // What "kestrel sync" does after downloading: convert to the report
  // currency. BRL to BRL needs no rate.
  await db.customStatement(
    "UPDATE revenues SET report_currency = 'BRL', gross_converted_micros = gross_micros, "
    'proceeds_converted_micros = proceeds_micros',
  );
  await db.customStatement(
    "UPDATE ad_revenues SET report_currency = 'BRL', earnings_converted_micros = earnings_micros",
  );
  return db;
}

Future<KestrelDatabase> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = (await tester.runAsync(seededPerformance))!;
  addTearDown(() => tester.runAsync(db.close));
  await tester.pumpWidget(KestrelApp(databasePath: 'memory', database: db, initialPage: 1, now: DateTime(2026, 12, 8)));
  await _settle(tester);
  return db;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder finder, {double delta = 200}) => tester.scrollUntilVisible(
  finder,
  delta,
  scrollable: find.descendant(of: find.byKey(const Key('performance-list')), matching: find.byType(Scrollable)),
);

String _tileValue(WidgetTester tester, String label) {
  final tile = find.ancestor(of: find.text(label), matching: find.byType(FigureTile));
  return tester.widget<FigureTile>(tile.first).figure.value.toString();
}

void main() {
  testWidgets('paid view shows the funnel, sales and estimated net revenue', (tester) async {
    await _open(tester);
    expect(find.text('Paid app'), findsOneWidget);
    expect(find.textContaining('2026-11-08 to 2026-12-07'), findsOneWidget);
    expect(find.text('Sales'), findsOneWidget);
    expect(find.text('Ads'), findsNothing);
    expect(find.byType(DailyChart), findsNWidgets(2));
    // 7 days of 24 + 12 downloads plus 0..6 twice.
    expect(_tileValue(tester, 'First-time downloads'), '294.0');
    expect(find.text('Estimated'), findsWidgets, reason: 'Google Play net revenue is estimated');
    final tiles = find.byType(FigureTile, skipOffstage: false);
    final heights = {for (final e in tiles.evaluate()) e.size!.height};
    expect(heights, hasLength(1), reason: 'every tile has the same height');

    await tester.tap(find.byKey(const Key('country')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('US').last);
    await _settle(tester);
    expect(_tileValue(tester, 'First-time downloads'), '105.0');
    expect(find.textContaining('· US ·'), findsOneWidget);
  });

  testWidgets('campaigns table lists saved and found campaigns', (tester) async {
    await _open(tester);
    await _reveal(tester, find.byType(CampaignTable));
    expect(find.text('launch'), findsOneWidget);
    expect(find.text('ig *'), findsOneWidget);
    expect(find.text('10.0%'), findsOneWidget, reason: 'launch conversion');
    expect(find.text('App Store\nrevenue (est.)'), findsOneWidget);
  });

  testWidgets('free view shows ads, subscriptions and engagement', (tester) async {
    await _open(tester);
    await tester.tap(find.byKey(const Key('app')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Puzzle').last);
    await _settle(tester);
    expect(find.text('Free app'), findsOneWidget);
    expect(find.text('Sales'), findsNothing);
    expect(find.text('Daily active users'), findsOneWidget, reason: 'DAU chart');
    for (final title in ['Ads', 'Subscriptions', 'Engagement']) {
      await _reveal(tester, find.text(title));
      expect(find.text(title), findsOneWidget);
    }
    await _reveal(tester, find.text('Retention D1'));
    expect(_tileValue(tester, 'Retention D1'), '0.42');
    await _reveal(tester, find.text('Trial conversion'));
    expect(find.text('~30.0%'), findsOneWidget, reason: 'trial conversion is estimated');

    await tester.tap(find.text('7 days'));
    await _settle(tester);
    await _reveal(tester, find.textContaining('2026-12-01 to 2026-12-07'), delta: -200);
    expect(find.textContaining('2026-12-01 to 2026-12-07'), findsOneWidget);
  });

  testWidgets('the daily chart paints empty and hovered in both themes', (tester) async {
    const series = DailySeries(
      'dau',
      'Daily active users',
      [(day: '2026-12-01', value: 10), (day: '2026-12-03', value: 25)],
      type: MetricType.official,
      source: 'GA4',
    );
    for (final brightness in Brightness.values) {
      for (final s in [series, const DailySeries('x', 'X', [], type: MetricType.official, source: 's')]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: Scaffold(
              body: SizedBox(
                width: 500,
                child: DailyChart(series: s, from: '2026-12-01', to: '2026-12-05', format: (v) => '$v'),
              ),
            ),
          ),
        );
        final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await gesture.addPointer(location: tester.getCenter(find.byType(DailyChart)));
        await gesture.moveTo(tester.getCenter(find.byType(DailyChart)));
        await tester.pump();
        await gesture.removePointer();
        expect(tester.takeException(), isNull);
      }
    }
  });
}
