import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' show SqliteException;
import 'package:test/test.dart';

void main() {
  // Each test opens its own database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late KestrelDatabase db;

  setUp(() => db = KestrelDatabase.memory());
  tearDown(() => db.close());

  const app = AppConfig(id: 'my-app', name: 'My App', model: BusinessModel.paid, appStoreId: '1');

  test('the first migration creates every table', () async {
    final rows = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get();
    final tables = rows.map((r) => r.read<String>('name')).toSet();
    expect(
      tables,
      containsAll([
        'apps',
        'keywords',
        'keyword_snapshots',
        'rankings',
        'competitors',
        'raw_responses',
        'keyword_relevances',
        'metadata_changes',
        'store_metrics',
        'revenues',
        'ad_revenues',
        'subscription_metrics',
        'engagements',
        'retentions',
        'acquisitions',
        'campaigns',
        'campaign_results',
        'exchange_rates',
        'imported_files',
        'search_queries',
        'ai_search_pages',
        'page_index_statuses',
        'sitemap_submissions',
      ]),
    );
    expect(db.schemaVersion, 9);
  });

  test('foreign keys are enforced', () async {
    final pragma = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(pragma.data.values.single, 1);
    expect(
      () => db.into(db.rankings).insert(RankingsCompanion.insert(appId: 'nope', keywordId: 99, day: '2026-12-06')),
      throwsA(isA<SqliteException>()),
    );
  });

  test('syncApps inserts and updates apps from config', () async {
    await db.syncApps([app]);
    await db.syncApps([
      const AppConfig(id: 'my-app', name: 'Renamed', model: BusinessModel.paid, playPackage: 'com.a.b'),
    ]);
    final row = await db.select(db.apps).getSingle();
    expect(row.name, 'Renamed');
    expect(row.appStoreId, isNull);
    expect(row.playPackage, 'com.a.b');
  });

  test('keywordId normalizes and reuses keywords', () async {
    final a = await db.keywordId('Card Game ', 'br', Channel.appStore);
    final b = await db.keywordId('card game', 'br', Channel.appStore);
    final c = await db.keywordId('card game', 'us', Channel.appStore);
    final d = await db.keywordId('card game', 'br', Channel.googlePlay);
    expect(a, b);
    expect({a, c, d}, hasLength(3));
  });

  test('stores daily snapshots, rankings and competitors', () async {
    await db.syncApps([app]);
    final id = await db.keywordId('roguelike', 'us', Channel.appStore);
    final day = dayKey(DateTime(2026, 12, 6));
    expect(day, '2026-12-06');

    await db
        .into(db.keywordSnapshots)
        .insert(
          KeywordSnapshotsCompanion.insert(
            keywordId: id,
            day: day,
            popularity: const Value(42),
            popularityType: const Value(MetricType.estimated),
            difficulty: const Value(30),
            opportunity: const Value(29),
          ),
        );
    await db
        .into(db.rankings)
        .insert(RankingsCompanion.insert(appId: 'my-app', keywordId: id, day: day, position: const Value(12)));
    await db.into(db.rankings).insert(RankingsCompanion.insert(appId: 'my-app', keywordId: id, day: '2026-12-07'));
    await db
        .into(db.competitors)
        .insert(CompetitorsCompanion.insert(keywordId: id, day: day, rank: 1, storeAppId: '9', title: 'Rival'));

    final snapshot = await db.select(db.keywordSnapshots).getSingle();
    expect(snapshot.popularityType, MetricType.estimated);
    final rankings = await (db.select(db.rankings)..orderBy([(r) => OrderingTerm(expression: r.day)])).get();
    expect(rankings.map((r) => r.position), [12, null]);
  });

  test('one snapshot per keyword and day', () async {
    final id = await db.keywordId('roguelike', 'us', Channel.appStore);
    await db.into(db.keywordSnapshots).insert(KeywordSnapshotsCompanion.insert(keywordId: id, day: '2026-12-06'));
    expect(
      () => db.into(db.keywordSnapshots).insert(KeywordSnapshotsCompanion.insert(keywordId: id, day: '2026-12-06')),
      throwsA(isA<SqliteException>()),
    );
  });

  test('ranking position must be between 1 and 200', () async {
    await db.syncApps([app]);
    final id = await db.keywordId('roguelike', 'us', Channel.appStore);
    expect(
      () => db
          .into(db.rankings)
          .insert(
            RankingsCompanion.insert(appId: 'my-app', keywordId: id, day: '2026-12-06', position: const Value(201)),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('pruneRawResponses keeps only recent responses', () async {
    final now = DateTime.utc(2026, 12, 6);
    await db.saveRawResponse(
      source: 'itunes',
      requestKey: 'old',
      statusCode: 200,
      body: '{}',
      fetchedAt: now.subtract(const Duration(days: 31)),
    );
    await db.saveRawResponse(
      source: 'itunes',
      requestKey: 'new',
      statusCode: 200,
      body: '{}',
      fetchedAt: now.subtract(const Duration(days: 1)),
    );
    expect(await db.pruneRawResponses(30, now: now), 1);
    expect((await db.select(db.rawResponses).getSingle()).requestKey, 'new');
    expect(await db.pruneRawResponses(0, now: now), 1);
  });

  test('pathFor uses the config or the default location', () {
    final env = {'KESTREL_HOME': '/k', 'HOME': '/home/me'};
    expect(KestrelDatabase.pathFor(const StorageConfig(), environment: env), p.join('/k', 'kestrel.db'));
    expect(KestrelDatabase.pathFor(const StorageConfig(databasePath: '/data/k.db'), environment: env), '/data/k.db');
    if (!Platform.isWindows) {
      expect(KestrelDatabase.pathFor(const StorageConfig(databasePath: '~/k.db'), environment: env), '/home/me/k.db');
    }
  });

  test('opens a database file and keeps data', () async {
    final dir = await Directory.systemTemp.createTemp('kestrel_db');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'nested', 'kestrel.db');

    final first = KestrelDatabase.open(path);
    await first.keywordId('solitaire', 'br', Channel.google);
    await first.close();

    final second = KestrelDatabase.open(path);
    addTearDown(second.close);
    expect(await second.select(second.keywords).get(), hasLength(1));
  });
}
