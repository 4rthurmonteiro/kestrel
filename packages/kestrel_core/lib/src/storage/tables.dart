import 'package:drift/drift.dart';

import '../model.dart';

/// Columns for daily rows, stored as `YYYY-MM-DD` text. See [dayKey].
mixin _Daily on Table {
  TextColumn get day => text().withLength(min: 10, max: 10)();
}

/// The apps from `kestrel.yaml`, mirrored so history can reference them.
@DataClassName('AppRow')
class Apps extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get model => text()();
  TextColumn get appStoreId => text().nullable()();
  TextColumn get playPackage => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A keyword in one country and one channel.
@DataClassName('KeywordRow')
class Keywords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get keyword => text()();
  TextColumn get country => text().withLength(min: 2, max: 2)();
  TextColumn get channel => textEnum<Channel>()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {keyword, country, channel},
  ];
}

/// Popularity, difficulty and opportunity of a keyword per day.
@DataClassName('KeywordSnapshotRow')
class KeywordSnapshots extends Table with _Daily {
  IntColumn get keywordId => integer().references(Keywords, #id, onDelete: KeyAction.cascade)();
  IntColumn get popularity => integer().nullable()();
  TextColumn get popularityType => textEnum<MetricType>().nullable()();
  IntColumn get difficulty => integer().nullable()();
  IntColumn get opportunity => integer().nullable()();

  @override
  Set<Column> get primaryKey => {keywordId, day};
}

/// Position of an app for a keyword per day. A null position means not
/// ranked within the first [searchedDepth] results.
@DataClassName('RankingRow')
class Rankings extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  IntColumn get keywordId => integer().references(Keywords, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer().nullable()();

  /// How many results were checked. Google Play search shows fewer than the
  /// App Store, so "not ranked" means "not in the first N". Added in v3.
  IntColumn get searchedDepth => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, keywordId, day};

  @override
  List<String> get customConstraints => ['CHECK (position IS NULL OR position BETWEEN 1 AND 200)'];
}

/// The top search results for a keyword per day.
@DataClassName('CompetitorRow')
class Competitors extends Table with _Daily {
  IntColumn get keywordId => integer().references(Keywords, #id, onDelete: KeyAction.cascade)();
  IntColumn get rank => integer()();
  TextColumn get storeAppId => text()();
  TextColumn get title => text()();
  TextColumn get developer => text().nullable()();
  IntColumn get ratingsCount => integer().nullable()();
  RealColumn get rating => real().nullable()();

  @override
  Set<Column> get primaryKey => {keywordId, day, rank};
}

/// Raw responses from external services, kept for a limited time to
/// recompute metrics after a formula change and to debug a source.
@DataClassName('RawResponseRow')
class RawResponses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => text()();
  TextColumn get requestKey => text()();
  IntColumn get statusCode => integer()();
  TextColumn get body => text()();
  DateTimeColumn get fetchedAt => dateTime()();
}

/// How a keyword relates to an app, as decided by the user. Applies in every
/// country and channel. Keywords marked irrelevant are hidden from
/// opportunity lists.
@DataClassName('KeywordRelevanceRow')
class KeywordRelevances extends Table {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get keyword => text()();
  TextColumn get relevance => textEnum<Relevance>()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {appId, keyword};
}

/// A change to an app's store listing (title, subtitle, keywords...), to
/// compare rankings before and after it. Added in v3.
@DataClassName('MetadataChangeRow')
class MetadataChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();

  /// The store where the change went live.
  TextColumn get channel => textEnum<Channel>()();

  /// The day the change went live, `YYYY-MM-DD`.
  TextColumn get day => text().withLength(min: 10, max: 10)();

  /// What changed, in the user's words.
  TextColumn get note => text()();
  DateTimeColumn get createdAt => dateTime()();
}
