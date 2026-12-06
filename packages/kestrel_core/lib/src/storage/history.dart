import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../model.dart';
import 'database.dart';

/// The latest known metrics and ranking of one keyword in one country and
/// channel. Any part can be missing: a tracked keyword may never have been
/// researched, and a researched one may never have been tracked.
@immutable
class KeywordOverview {
  const KeywordOverview({
    required this.keywordId,
    required this.keyword,
    required this.country,
    required this.channel,
    this.snapshotDay,
    this.popularity,
    this.popularityType,
    this.difficulty,
    this.opportunity,
    this.relevance,
    this.position,
    this.searchedDepth,
    this.rankingDay,
  });

  final int keywordId;
  final String keyword;
  final String country;
  final Channel channel;

  final String? snapshotDay;
  final int? popularity;
  final MetricType? popularityType;
  final int? difficulty;
  final int? opportunity;

  /// Set for the app the overview was asked for, if any.
  final Relevance? relevance;

  /// The app's latest ranking. Null [position] with a [rankingDay] means it
  /// was not in the first [searchedDepth] results that day.
  final int? position;
  final int? searchedDepth;
  final String? rankingDay;

  bool get isTracked => rankingDay != null;
}

/// One day of a keyword's history for an app.
@immutable
class RankingPoint {
  const RankingPoint(this.day, this.position, this.searchedDepth);

  final String day;
  final int? position;
  final int? searchedDepth;
}

extension HistoryQueries on KestrelDatabase {
  /// The apps last synced from kestrel.yaml, by id.
  Future<List<AppRow>> storedApps() => (select(apps)..orderBy([(a) => OrderingTerm.asc(a.id)])).get();

  /// Every keyword with a snapshot or, when [appId] is given, a ranking of
  /// that app, with the latest of each.
  Future<List<KeywordOverview>> keywordOverview({String? appId}) async {
    final snapshots = await customSelect(
      'SELECT s.* FROM keyword_snapshots s '
      'WHERE s.day = (SELECT MAX(day) FROM keyword_snapshots WHERE keyword_id = s.keyword_id)',
      readsFrom: {keywordSnapshots},
    ).asyncMap((r) => keywordSnapshots.mapFromRow(r)).get();
    final latestRankings = appId == null
        ? const <RankingRow>[]
        : await customSelect(
            'SELECT r.* FROM rankings r WHERE r.app_id = ?1 '
            'AND r.day = (SELECT MAX(day) FROM rankings WHERE app_id = r.app_id AND keyword_id = r.keyword_id)',
            variables: [Variable.withString(appId)],
            readsFrom: {rankings},
          ).asyncMap((r) => rankings.mapFromRow(r)).get();
    final relevanceByKeyword = appId == null ? const <String, Relevance>{} : await relevances(appId);

    final snapshotById = {for (final s in snapshots) s.keywordId: s};
    final rankingById = {for (final r in latestRankings) r.keywordId: r};
    final ids = {...snapshotById.keys, ...rankingById.keys};
    if (ids.isEmpty) return const [];
    final keywordRows = await (select(keywords)..where((k) => k.id.isIn(ids))).get();

    return [
      for (final k in keywordRows)
        KeywordOverview(
          keywordId: k.id,
          keyword: k.keyword,
          country: k.country,
          channel: k.channel,
          snapshotDay: snapshotById[k.id]?.day,
          popularity: snapshotById[k.id]?.popularity,
          popularityType: snapshotById[k.id]?.popularityType,
          difficulty: snapshotById[k.id]?.difficulty,
          opportunity: snapshotById[k.id]?.opportunity,
          relevance: relevanceByKeyword[k.keyword],
          position: rankingById[k.id]?.position,
          searchedDepth: rankingById[k.id]?.searchedDepth,
          rankingDay: rankingById[k.id]?.day,
        ),
    ]..sort((a, b) => a.keyword.compareTo(b.keyword));
  }

  /// The rankings of [appId] for [keywordId], oldest first, between [from]
  /// and [to] inclusive (`YYYY-MM-DD`).
  Future<List<RankingPoint>> rankingHistory(String appId, int keywordId, {String? from, String? to}) async {
    final query = select(rankings)
      ..where((r) => r.appId.equals(appId) & r.keywordId.equals(keywordId))
      ..orderBy([(r) => OrderingTerm.asc(r.day)]);
    if (from != null) query.where((r) => r.day.isBiggerOrEqualValue(from));
    if (to != null) query.where((r) => r.day.isSmallerOrEqualValue(to));
    return [for (final r in await query.get()) RankingPoint(r.day, r.position, r.searchedDepth)];
  }

  /// The snapshots of [keywordId], oldest first.
  Future<List<KeywordSnapshotRow>> snapshotHistory(int keywordId) =>
      (select(keywordSnapshots)
            ..where((s) => s.keywordId.equals(keywordId))
            ..orderBy([(s) => OrderingTerm.asc(s.day)]))
          .get();

  /// Every ranking of [appId] between [from] and [to] inclusive, with its
  /// keyword.
  Future<List<(KeywordRow, RankingRow)>> rankingsBetween(String appId, String from, String to) async {
    final query = select(rankings).join([innerJoin(keywords, keywords.id.equalsExp(rankings.keywordId))])
      ..where(rankings.appId.equals(appId) & rankings.day.isBetweenValues(from, to))
      ..orderBy([OrderingTerm.asc(rankings.day)]);
    return [for (final row in await query.get()) (row.readTable(keywords), row.readTable(rankings))];
  }
}
