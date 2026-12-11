import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kestrel_app/main.dart';
import 'package:kestrel_app/src/app_model.dart';
import 'package:kestrel_app/src/connections.dart';
import 'package:kestrel_app/src/form_text.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

/// Records what it was asked for and finishes when told to.
class _FakeJobs implements KestrelJobs {
  final finish = Completer<void>();
  final researched = <String>[];
  List<AppConfig>? tracked;
  SyncWindow? synced;
  SyncReport Function(SyncWindow)? syncReport;

  @override
  final MemoryCredentialStore credentials = MemoryCredentialStore();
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
  Future<SyncReport> sync(
    KestrelConfig config,
    SyncWindow window, {
    bool website = true,
    void Function(String message)? onProgress,
    bool Function()? isCancelled,
  }) async {
    synced = window;
    return syncReport!(window);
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

  testWidgets('keeps the app description and its GitHub repository', (tester) async {
    await open(tester);
    await addApp(tester);
    await tester.tap(find.text('Jogo de Cartão'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('app-about')), 'A solitaire roguelike.');
    await tester.enterText(find.byKey(const Key('app-github')), 'not a repository');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await settle(tester);
    expect(find.textContaining('should be its URL'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('app-github')), 'https://github.com/am2-studio/cards.git');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await settle(tester);
    expect((saved().apps.single.about, saved().apps.single.githubRepo), ('A solitaire roguelike.', 'am2-studio/cards'));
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

  testWidgets('connects and disconnects a service without showing saved values', (tester) async {
    final jobs = await open(tester);
    final tile = find.byKey(const Key('connection-app_store_connect'));
    Finder status(String text) => find.descendant(of: tile, matching: find.text(text));
    Future<void> tapTile() async {
      await tester.ensureVisible(tile);
      await settle(tester);
      await tester.tap(tile);
      await settle(tester);
    }

    expect(status('Connect'), findsOneWidget);
    await tapTile();
    final save = find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Save'));
    await tester.enterText(find.byKey(const Key('app_store_connect.issuer_id')), 'test-issuer');
    await tester.tap(save);
    await settle(tester);
    expect(find.textContaining('Fill in: Key ID, Private key'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('app_store_connect.key_id')), ' test-key ');
    await tester.enterText(find.byKey(const Key('app_store_connect.private_key_path')), '${dir.path}/no.p8');
    await tester.tap(save);
    await settle(tester);
    expect(find.textContaining('There is no file at'), findsOneWidget);
    expect(await jobs.credentials.keys(), isEmpty);

    final key = File('${dir.path}/key.p8')..writeAsStringSync('x');
    await tester.enterText(find.byKey(const Key('app_store_connect.private_key_path')), key.path);
    await tester.tap(save);
    await settle(tester);
    expect((await jobs.credentials.read('app_store_connect.key_id'))!.reveal(), 'test-key');
    expect(status('Connected'), findsOneWidget);

    await tapTile();
    expect(find.text('test-issuer'), findsNothing);
    expect(find.text('Saved. Leave empty to keep it.'), findsNWidgets(3));
    await tester.tap(save);
    await settle(tester);
    expect((await jobs.credentials.read('app_store_connect.issuer_id'))!.reveal(), 'test-issuer');

    await tapTile();
    await tester.ensureVisible(find.text('Disconnect'));
    await tester.tap(find.text('Disconnect'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Disconnect'));
    await settle(tester);
    expect(await jobs.credentials.keys(), isEmpty);
    expect(status('Connect'), findsOneWidget);
  });

  testWidgets('syncs a period and reports problems', (tester) async {
    final jobs = await open(tester);
    jobs.syncReport = (w) => SyncReport(
      window: w,
      outcomes: const [
        SyncOutcome.ok(SyncResult('App Store Connect', rows: 3)),
        SyncOutcome.failed('AdMob', 'no access'),
      ],
      skipped: const [SkippedService('Google Analytics', 'missing a key')],
      unconverted: 0,
    );
    await tester.tap(find.text('Performance'));
    await settle(tester);
    Future<void> sync() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Sync'));
      await settle(tester);
      await tester.tap(find.text('Last 30 days'));
      await settle(tester);
    }

    await sync();
    expect(jobs.synced!.days, hasLength(30));
    expect(find.text('Sync finished: 3 rows.'), findsOneWidget);
    await tester.tap(find.text('Problems (1)'));
    await settle(tester);
    expect(find.textContaining('AdMob: no access'), findsOneWidget);
    expect(find.textContaining('Google Analytics was skipped'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await settle(tester);

    jobs.syncReport = (w) => SyncReport(
      window: w,
      outcomes: const [],
      skipped: const [SkippedService('AdMob', 'missing a key')],
      unconverted: 0,
    );
    await sync();
    expect(find.textContaining('Nothing is connected yet'), findsOneWidget);
  });

  testWidgets('saves AdMob, Analytics and website settings', (tester) async {
    await open(tester);
    await tester.tap(find.text('Add app'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('app-name')), 'Cards');
    await tester.enterText(find.byKey(const Key('app-play')), 'com.a.b');
    await tester.tap(find.text('Ads'));
    await settle(tester);
    await tester.ensureVisible(find.text('Performance data, optional'));
    await tester.tap(find.text('Performance data, optional'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('app-ga4')), '42');
    await tester.enterText(find.byKey(const Key('app-admob')), 'ca-app-pub-1~2');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await settle(tester);
    expect(saved().apps.single.ga4Property, '42');
    expect(saved().apps.single.admobAppIds, ['ca-app-pub-1~2']);

    Future<void> saveWebsite(String value) async {
      await tester.enterText(find.byKey(const Key('website')), value);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await settle(tester);
    }

    await saveWebsite('sc-domain:example.com');
    expect(saved().website!.searchConsoleProperty, 'sc-domain:example.com');
    await saveWebsite('');
    expect(saved().website, isNull);
  });

  test('connections ask for the keys each service needs', () {
    for (final r in credentialRequirements) {
      final c = connections.singleWhere((c) => c.service == r.service);
      expect({...c.requiredKeys, ...c.fields.map(c.keyOf)}, containsAll(r.keys), reason: r.service);
    }
    expect(connections, hasLength(credentialRequirements.length));
    for (final c in connections) {
      expect(c.steps, isNotEmpty, reason: c.service);
      expect(c.docs, isNotEmpty, reason: c.service);
      for (final url in [...c.steps.map((s) => s.url).nonNulls, ...c.docs.values]) {
        expect(Uri.parse(url).scheme, 'https', reason: url);
      }
    }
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
