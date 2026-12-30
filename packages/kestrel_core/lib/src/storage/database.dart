import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import '../config/config.dart';
import '../model.dart';
import '../paths.dart';
import 'database.steps.dart';
import 'tables.dart';

export 'tables.dart';

part 'database.g.dart';

/// The Kestrel SQLite database.
///
/// One file, `~/.kestrel/kestrel.db` by default. Works in pure Dart and in
/// Flutter. See docs/ARCHITECTURE.md, section Storage.
@DriftDatabase(
  tables: [
    Apps,
    Keywords,
    KeywordSnapshots,
    Rankings,
    Competitors,
    RawResponses,
    KeywordRelevances,
    MetadataChanges,
    StoreMetrics,
    Revenues,
    AdRevenues,
    SubscriptionMetrics,
    Engagements,
    Retentions,
    Acquisitions,
    ExchangeRates,
    ImportedFiles,
    Campaigns,
    CampaignResults,
    SearchQueries,
    Reviews,
    AiSearchPages,
    PageIndexStatuses,
    SitemapSubmissions,
  ],
)
class KestrelDatabase extends _$KestrelDatabase {
  KestrelDatabase(super.executor);

  /// Opens the database file at [path], creating it and its folder if needed.
  factory KestrelDatabase.open(String path) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    return KestrelDatabase(NativeDatabase.createInBackground(file));
  }

  /// An in-memory database, for tests.
  factory KestrelDatabase.memory() => KestrelDatabase(NativeDatabase.memory());

  /// The database path for [config]: `storage.database`, or the default.
  static String pathFor(StorageConfig config, {Map<String, String>? environment}) {
    final custom = config.databasePath;
    if (custom != null) return expandHome(custom, environment: environment);
    return p.join(kestrelHome(environment: environment), fileName);
  }

  static const fileName = 'kestrel.db';

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    // One step per schema version. After changing a table, bump
    // schemaVersion and run `dart run drift_dev make-migrations`.
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.keywordRelevances);
      },
      from2To3: (m, schema) async {
        await m.addColumn(schema.rankings, schema.rankings.searchedDepth);
        await m.createTable(schema.metadataChanges);
      },
      from3To4: (m, schema) async {
        for (final table in [
          schema.storeMetrics,
          schema.revenues,
          schema.adRevenues,
          schema.subscriptionMetrics,
          schema.engagements,
          schema.retentions,
          schema.acquisitions,
          schema.exchangeRates,
          schema.importedFiles,
        ]) {
          await m.createTable(table);
        }
      },
      from4To5: (m, schema) async {
        await m.createTable(schema.campaigns);
        await m.createTable(schema.campaignResults);
      },
      from5To6: (m, schema) async {
        await m.createTable(schema.searchQueries);
      },
      from6To7: (m, schema) async {
        await m.addColumn(schema.keywordSnapshots, schema.keywordSnapshots.estimatedPopularity);
        await m.addColumn(schema.keywordSnapshots, schema.keywordSnapshots.searchVolume);
      },
      from7To8: (m, schema) async {
        await m.createTable(schema.reviews);
      },
      from8To9: (m, schema) async {
        await m.createTable(schema.aiSearchPages);
        await m.createTable(schema.pageIndexStatuses);
        await m.createTable(schema.sitemapSubmissions);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Mirrors the apps from the config so history rows can reference them.
  Future<void> syncApps(Iterable<AppConfig> configured, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    await batch((b) {
      b.insertAllOnConflictUpdate(apps, [
        for (final a in configured)
          AppsCompanion.insert(
            id: a.id,
            name: a.name,
            model: a.model.name,
            appStoreId: Value(a.appStoreId),
            playPackage: Value(a.playPackage),
            updatedAt: at,
          ),
      ]);
    });
  }

  /// Returns the id of a keyword, inserting it if needed.
  Future<int> keywordId(String keyword, String country, Channel channel, {DateTime? now}) async {
    final normalized = keyword.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final existing =
        await (select(keywords)
              ..where((k) => k.keyword.equals(normalized) & k.country.equals(country) & k.channel.equalsValue(channel)))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    return into(keywords).insert(
      KeywordsCompanion.insert(
        keyword: normalized,
        country: country,
        channel: channel,
        createdAt: now ?? DateTime.now(),
      ),
    );
  }

  /// Sets how [keyword] relates to [appId]. A null [relevance] clears it.
  Future<void> setRelevance(String appId, String keyword, Relevance? relevance, {DateTime? now}) async {
    final k = keyword.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    if (relevance == null) {
      await (delete(keywordRelevances)..where((r) => r.appId.equals(appId) & r.keyword.equals(k))).go();
      return;
    }
    await into(keywordRelevances).insertOnConflictUpdate(
      KeywordRelevancesCompanion.insert(
        appId: appId,
        keyword: k,
        relevance: relevance,
        updatedAt: now ?? DateTime.now(),
      ),
    );
  }

  /// Every relevance set for [appId], by keyword.
  Future<Map<String, Relevance>> relevances(String appId) async {
    final rows = await (select(keywordRelevances)..where((r) => r.appId.equals(appId))).get();
    return {for (final r in rows) r.keyword: r.relevance};
  }

  /// Saves the metrics of a keyword for [day], replacing any earlier run
  /// on the same day.
  Future<void> saveSnapshot({
    required int keywordId,
    required String day,
    required int popularity,
    required MetricType popularityType,
    int? difficulty,
    required int opportunity,
    int? estimatedPopularity,
    int? searchVolume,
  }) => into(keywordSnapshots).insertOnConflictUpdate(
    KeywordSnapshotsCompanion.insert(
      keywordId: keywordId,
      day: day,
      popularity: Value(popularity),
      popularityType: Value(popularityType),
      difficulty: Value(difficulty),
      opportunity: Value(opportunity),
      estimatedPopularity: Value(estimatedPopularity),
      searchVolume: Value(searchVolume),
    ),
  );

  /// Saves the top results of a keyword for [day], replacing earlier ones.
  Future<void> saveCompetitors(int keywordId, String day, List<CompetitorsCompanion> rows) => transaction(() async {
    await (delete(competitors)..where((c) => c.keywordId.equals(keywordId) & c.day.equals(day))).go();
    await batch((b) => b.insertAll(competitors, rows));
  });

  Future<void> saveRawResponse({
    required String source,
    required String requestKey,
    required int statusCode,
    required String body,
    DateTime? fetchedAt,
  }) => into(rawResponses).insert(
    RawResponsesCompanion.insert(
      source: source,
      requestKey: requestKey,
      statusCode: statusCode,
      body: body,
      fetchedAt: fetchedAt ?? DateTime.now(),
    ),
  );

  /// Deletes raw responses older than [retentionDays]. Returns how many.
  Future<int> pruneRawResponses(int retentionDays, {DateTime? now}) {
    final cutoff = (now ?? DateTime.now()).subtract(Duration(days: retentionDays));
    return (delete(rawResponses)..where((r) => r.fetchedAt.isSmallerThanValue(cutoff))).go();
  }
}
