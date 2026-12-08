import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kestrel_app/main.dart';
import 'package:kestrel_app/src/app_model.dart';
import 'package:kestrel_app/src/form_text.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

/// Records what it was asked for and finishes when told to.
class _FakeJobs implements KeywordJobs {
  final finish = Completer<void>();
  final researched = <String>[];
  List<AppConfig>? tracked;
  bool Function()? isCancelled;

  @override
  Future<ResearchReport> research({
    required List<String> seeds,
    required List<String> countries,
    List<Channel> channels = Channel.values,
    KestrelConfig? config,
    AppConfig? app,
    KeywordExpander expander = const KeywordExpander(),
    bool useOfficial = true,
    void Function(String message)? onProgress,
    void Function(String note)? onNote,
    bool Function()? isCancelled,
  }) async {
    researched.add('${app!.id} $seeds $countries ${[for (final c in channels) c.name]} ${expander.maxKeywords}');
    this.isCancelled = isCancelled;
    onProgress!('App Store BR: 1/2 card game');
    await finish.future;
    return ResearchReport(
      generatedAt: DateTime(2026),
      request: ResearchRequest(seeds: seeds, countries: countries),
      results: const [],
      hiddenIrrelevant: 0,
      errors: const [ResearchError(country: 'br', channel: Channel.google, message: 'offline')],
    );
  }

  @override
  Future<TrackReport> track(
    KestrelConfig config,
    List<AppConfig> apps, {
    void Function(String message)? onProgress,
    bool Function()? isCancelled,
  }) async {
    tracked = apps;
    return const TrackReport(day: '2026-12-08', results: [], errors: []);
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory dir;
  late String configPath;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('kestrel_settings');
    configPath = '${dir.path}/kestrel.yaml';
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// Lets real file and database work finish.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 25; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  KestrelConfig saved() => const ConfigParser().parse(File(configPath).readAsStringSync());

  Future<_FakeJobs> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = KestrelDatabase.memory();
    addTearDown(() => tester.runAsync(db.close));
    final jobs = _FakeJobs();
    await tester.pumpWidget(KestrelApp(configPath: configPath, database: db, jobs: jobs, initialPage: 3));
    await settle(tester);
    return jobs;
  }

  Future<void> addApp(WidgetTester tester) async {
    await tester.tap(find.text('Add app'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('app-name')), 'Jogo de Cartão');
    await tester.enterText(find.byKey(const Key('app-store')), 'https://apps.apple.com/br/app/x/id123456');
    await tester.enterText(find.byKey(const Key('app-seeds')), 'card game\nsolitaire');
    await tester.enterText(find.byKey(const Key('app-track')), 'card game');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await settle(tester);
  }

  testWidgets('adds an app, researches it, cancels and shows problems', (tester) async {
    final jobs = await open(tester);
    await addApp(tester);
    final app = saved().apps.single;
    expect((app.id, app.name, app.appStoreId), ('jogo-de-cartao', 'Jogo de Cartão', '123456'));
    expect(app.seeds, ['card game', 'solitaire']);
    expect(app.track, ['card game']);

    await tester.tap(find.text('Keywords'));
    await settle(tester);
    await tester.tap(find.text('Research'));
    await settle(tester);
    await tester.tap(find.text('Start'));
    await settle(tester);
    expect(jobs.researched, ['jogo-de-cartao [card game, solitaire] [br, us] [appStore, google] 20']);
    expect(find.textContaining('1/2 card game'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Research')).onPressed, isNull);

    expect(jobs.isCancelled!(), isFalse);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    expect(jobs.isCancelled!(), isTrue);
    jobs.finish.complete();
    await settle(tester);
    expect(find.text('Research stopped: 0 keywords.'), findsOneWidget);
    await tester.tap(find.text('Problems (1)'));
    await settle(tester);
    expect(find.textContaining('offline'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await settle(tester);

    await tester.tap(find.text('Update rankings'));
    await settle(tester);
    expect(jobs.tracked!.single.id, 'jogo-de-cartao');
  });

  testWidgets('the Keywords page fits the smallest window', (tester) async {
    await open(tester);
    await addApp(tester);
    tester.view.physicalSize = const Size(800, 700);
    await tester.tap(find.text('Keywords'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byTooltip('Reload').hitTestable()).right, lessThanOrEqualTo(800));
  });

  testWidgets('shows what is wrong and saves nothing', (tester) async {
    await open(tester);
    await tester.tap(find.text('Add app'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('app-name')), 'Cards');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await settle(tester);
    expect(find.textContaining('needs app_store_id, play_package or both'), findsOneWidget);
    expect(File(configPath).existsSync(), isFalse);
  });

  testWidgets('edits and removes an app, and changes countries', (tester) async {
    await open(tester);
    await addApp(tester);
    await tester.tap(find.text('Jogo de Cartão'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('app-name')), 'Cartas');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await settle(tester);
    expect((saved().apps.single.id, saved().apps.single.name), ('jogo-de-cartao', 'Cartas'));

    await tester.enterText(find.byKey(const Key('countries')), 'PT, es');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    expect(saved().countries, ['pt', 'es']);

    await tester.tap(find.byTooltip('Remove Cartas'));
    await settle(tester);
    await tester.tap(find.text('Remove'));
    await settle(tester);
    expect(saved().apps, isEmpty);
  });

  test('a change keeps edits made to the file since it was loaded', () async {
    final db = KestrelDatabase.memory();
    addTearDown(db.close);
    final model = AppModel(db: db, configPath: configPath, jobs: _FakeJobs());
    File(configPath).writeAsStringSync('report_currency: USD\ncountries: [jp]\napps: []\n');
    await model.updateConfig((c) => c.copyWith(reportCurrency: 'EUR'));
    expect(saved().reportCurrency, 'EUR');
    expect(saved().countries, ['jp']);
  });

  test('form text', () {
    expect(splitKeywords(' a  b\n\nA B, c,'), ['a b', 'c']);
    expect(appStoreIdFrom('42'), '42');
    expect(playPackageFrom('https://play.google.com/store/apps/details?id=com.a.b&hl=pt'), 'com.a.b');
    expect(appIdFrom('  Ação & Cia! '), 'acao-cia');
  });
}
