import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:kestrel_app/main.dart';
import 'package:kestrel_app/src/daily_chart.dart';
import 'package:kestrel_app/src/performance_page.dart';
import 'package:kestrel_app/src/reply_drafter.dart';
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
  await db.saveReviews([
    for (var i = 1; i <= 12; i++)
      ReviewRecord(
        appId: 'cards',
        channel: Channel.appStore,
        id: 'r$i',
        day: i == 12 ? '2026-12-08' : '2026-12-03',
        rating: i == 12 ? 1 : 5,
        title: 'Title $i',
        body: 'Body $i',
        author: 'Ana',
        country: i == 12 ? 'us' : 'br',
        reply: i == 12 ? 'Sorry' : null,
      ),
    const ReviewRecord(
      appId: 'cards',
      channel: Channel.googlePlay,
      id: '2026-01-01|1|pixel',
      day: '2026-01-01',
      rating: 3,
    ),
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

class _ReplyJobs implements KestrelJobs {
  _ReplyJobs(this.db);

  @override
  final KestrelDatabase db;
  final sent = <(String, String)>[];

  @override
  final credentials = MemoryCredentialStore();

  @override
  Future<void> replyToReview(KestrelConfig config, ReviewRow review, String text) async {
    sent.add((review.reviewId, text));
    await db.saveReviewReply(review, text);
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDrafter implements ReplyDrafter {
  _FakeDrafter([this.reason]);

  final String? reason;
  ReplyPrompt? asked;

  @override
  Future<String?> unavailableReason() async => reason;

  @override
  Future<String> draft(ReplyPrompt prompt) async {
    asked = prompt;
    return 'Thank you, Ana!';
  }
}

Future<KestrelDatabase> _open(
  WidgetTester tester, {
  KestrelJobs Function(KestrelDatabase)? jobs,
  ReplyDrafter? drafter,
  Future<void> Function(Uri url)? openUrl,
}) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = (await tester.runAsync(seededPerformance))!;
  addTearDown(() => tester.runAsync(db.close));
  await tester.pumpWidget(
    KestrelApp(
      databasePath: 'memory',
      database: db,
      jobs: jobs?.call(db),
      replyDrafter: drafter,
      openUrl: openUrl,
      initialPage: 1,
      now: DateTime(2026, 12, 8),
    ),
  );
  await _settle(tester);
  return db;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
  await tester.pumpAndSettle();
}

/// Scrolls [finder] onto the screen: the list builds its items lazily.
Future<void> _show(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder finder, {double delta = 200}) => tester.scrollUntilVisible(
  finder,
  delta,
  // The page scrolls down; tables inside it scroll sideways.
  scrollable: find.descendant(of: find.byKey(const Key('performance-list')), matching: find.byType(Scrollable)).first,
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

  testWidgets('reviews follow the period and country', (tester) async {
    await _open(tester);
    await _reveal(tester, find.text('Show all 12'));
    expect(find.text('4.7 stars on average in 12 reviews. 1 review outside this period or country.'), findsOneWidget);
    expect(find.text('Title 12'), findsOneWidget, reason: 'newest first, and today counts');
    expect(find.text('Your reply: Sorry'), findsOneWidget);
    expect(find.text('App Store · US · 2026-12-08 · Ana'), findsOneWidget);
    expect(find.text('Title 9', skipOffstage: false), findsNothing);
    await tester.ensureVisible(find.text('Show all 12'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show all 12'));
    await tester.pumpAndSettle();
    expect(find.text('Title 9', skipOffstage: false), findsOneWidget);

    await tester.tap(find.byKey(const Key('country')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('US').last);
    await _settle(tester);
    expect(find.textContaining('1.0 stars on average in 1 review.', skipOffstage: false), findsOneWidget);

    final everything = find.text('Show reviews of any date and country', skipOffstage: false);
    await tester.ensureVisible(everything);
    await tester.pumpAndSettle();
    await tester.tap(everything);
    await tester.pumpAndSettle();
    expect(find.text('4.5 stars on average in 13 reviews.', skipOffstage: false), findsOneWidget);
  });

  testWidgets('a reply starts from an Apple Intelligence draft, and is sent after review', (tester) async {
    late _ReplyJobs jobs;
    final drafter = _FakeDrafter();
    await _open(tester, jobs: (db) => jobs = _ReplyJobs(db), drafter: drafter);
    await _reveal(tester, find.text('Reviews'));
    final reply = find.text('Reply').first;
    await _show(tester, reply);
    await tester.tap(reply);
    await _settle(tester);

    expect(find.text('Reply to a review'), findsOneWidget);
    expect(drafter.asked!.instructions, contains('"Cards"'));
    expect(drafter.asked!.prompt, endsWith('Review: Body 1'));
    final field = find.byKey(const Key('reply-text'));
    expect(tester.widget<TextField>(field).controller!.text, 'Thank you, Ana!');
    expect(find.textContaining('fill in About'), findsOneWidget, reason: 'the app has no description');

    await tester.enterText(field, 'Thank you, Ana! More levels soon.');
    await tester.tap(find.byKey(const Key('reply-send')));
    await _settle(tester);
    expect(jobs.sent, [('r1', 'Thank you, Ana! More levels soon.')]);
    expect(find.text('Reply to a review'), findsNothing);
    expect(find.text('Your reply: Thank you, Ana! More levels soon.', skipOffstage: false), findsOneWidget);
  });

  testWidgets('without Apple Intelligence the reply is written by hand', (tester) async {
    await _open(tester, drafter: _FakeDrafter('Turn on Apple Intelligence in System Settings to get a draft.'));
    await _reveal(tester, find.text('Reviews'));
    final reply = find.text('Reply').first;
    await _show(tester, reply);
    await tester.tap(reply);
    await _settle(tester);
    expect(find.text('Turn on Apple Intelligence in System Settings to get a draft.'), findsOneWidget);
    expect(find.byKey(const Key('reply-draft')), findsNothing);
    expect(tester.widget<FilledButton>(find.byKey(const Key('reply-send'))).onPressed, isNull, reason: 'empty');
  });

  testWidgets('an issue needs the app\'s GitHub repository', (tester) async {
    final opened = <Uri>[];
    await _open(tester, openUrl: (url) async => opened.add(url));
    await _reveal(tester, find.text('Reviews'));
    final issue = find.text('Open an issue').first;
    await _show(tester, issue);
    await tester.tap(issue);
    await tester.pumpAndSettle();
    expect(find.text('Add the GitHub repository of Cards in Settings to open issues.'), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('star-only Google Play reviews have no reply button', (tester) async {
    await _open(tester);
    await _reveal(tester, find.text('Reviews'));
    final everything = find.text('Show reviews of any date and country');
    await _show(tester, everything);
    await tester.tap(everything);
    await tester.pumpAndSettle();
    final all = find.text('Show all 13');
    await _show(tester, all);
    await tester.tap(all);
    await tester.pumpAndSettle();
    expect(find.text('Edit reply', skipOffstage: false), findsOneWidget, reason: 'the answered App Store review');
    expect(find.text('Reply', skipOffstage: false), findsNWidgets(11), reason: 'none for the Google Play one');
  });

  testWidgets('visitors by language and country, and in which store', (tester) async {
    await _open(tester);
    final languages = find.byKey(const Key('language-table'));
    await _reveal(tester, languages);
    String cell(DataRow row, int i) => ((row.cells[i].child as Text).data)!;
    List<String> header(Key key) => [
      for (final c in tester.widget<DataTable>(find.byKey(key)).columns) ((c.label as Text).data)!,
    ];
    DataRow brazil() => tester.widget<DataTable>(find.byKey(const Key('country-table'))).rows.first;

    final table = tester.widget<DataTable>(languages);
    expect([for (final r in table.rows) cell(r, 0)], ['Portuguese', 'English'], reason: 'Brazil has more page views');
    expect(header(const Key('country-table')).sublist(2, 4), ['App Store\npage views', 'Google Play\npage views']);
    expect(cell(brazil(), 0), 'Brazil (BR)');
    expect(cell(brazil(), 2), endsWith('(100%)'), reason: 'every page view in Brazil is on the App Store');
    expect(cell(brazil(), 3), '0 (0%)');
    expect(cell(brazil(), 9), isNot('0'), reason: 'Google Play sales in Brazil');
    expect(find.textContaining('have no country'), findsNothing, reason: 'every row has a country');

    await _show(tester, find.byKey(const Key('country-store')));
    await tester.tap(find.text('Google Play').last);
    await tester.pumpAndSettle();
    expect(header(const Key('country-table')), isNot(contains('Impressions')), reason: 'App Store only');
    expect(header(const Key('country-table')), isNot(contains('App Store\npage views')));
    expect(cell(brazil(), 0), 'Brazil (BR)', reason: 'its Google Play sales');
    expect(cell(brazil(), 2), '0', reason: 'no Google Play page views');
    expect(find.textContaining('Google Play only'), findsOneWidget);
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

  testWidgets('the daily chart keeps days below zero inside', (tester) async {
    for (final values in [
      [20.0, -18.0, 12.0],
      [-5.0, -2.0, -0.5],
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 500,
              child: DailyChart(
                series: DailySeries(
                  'store_revenue',
                  'Revenue',
                  [for (final (i, v) in values.indexed) (day: '2026-12-0${i + 1}', value: v)],
                  type: MetricType.official,
                  source: 's',
                  money: true,
                ),
                from: '2026-12-01',
                to: '2026-12-03',
                format: (v) => '$v',
              ),
            ),
          ),
        ),
      );
      final bars = <RRect>[];
      final colors = <Color>[];
      expect(
        find.descendant(of: find.byType(DailyChart), matching: find.byType(CustomPaint)),
        paints..everything((method, arguments) {
          if (method == #drawRRect) {
            bars.add(arguments.first as RRect);
            colors.add((arguments[1] as Paint).color);
          }
          return true;
        }),
      );
      expect(bars, hasLength(3));
      final red = Theme.of(tester.element(find.byType(DailyChart))).colorScheme.error;
      expect([for (final c in colors) c.toARGB32() == red.toARGB32()], [for (final v in values) v < 0]);
      for (final b in bars) {
        expect(b.top, greaterThanOrEqualTo(8));
        expect(b.bottom, lessThanOrEqualTo(180 - 22));
        expect(b.height, greaterThan(0));
      }
      if (values.first > 0) expect(bars[1].top, bars[0].bottom, reason: 'both start at zero');
    }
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
