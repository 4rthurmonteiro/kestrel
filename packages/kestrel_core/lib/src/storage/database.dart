import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import '../config/config.dart';
import '../model.dart';
import '../paths.dart';
import 'tables.dart';

export 'tables.dart';

part 'database.g.dart';

/// The Kestrel SQLite database.
///
/// One file, `~/.kestrel/kestrel.db` by default. Works in pure Dart and in
/// Flutter. See docs/ARCHITECTURE.md, section Storage.
@DriftDatabase(tables: [Apps, Keywords, KeywordSnapshots, Rankings, Competitors, RawResponses])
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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Add a step per schema version here, generated with
      // `dart run drift_dev make-migrations`.
    },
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
    final normalized = keyword.trim().toLowerCase();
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
