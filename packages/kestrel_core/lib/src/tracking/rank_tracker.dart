import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../config/config.dart';
import '../model.dart';
import '../sources/source.dart';
import '../storage/database.dart';

/// Where one app ranks for one keyword today, with the last earlier result.
@immutable
class RankResult {
  const RankResult({
    required this.appId,
    required this.keyword,
    required this.country,
    required this.channel,
    required this.position,
    required this.searchedDepth,
    this.previousPosition,
    this.previousDay,
    this.hadPrevious = false,
  });

  final String appId;
  final String keyword;
  final String country;
  final Channel channel;

  /// 1-based, or null when not in the first [searchedDepth] results.
  final int? position;
  final int searchedDepth;

  /// The most recent earlier result, if any.
  final int? previousPosition;
  final String? previousDay;
  final bool hadPrevious;

  /// Positive when the app moved up. Null when either side is not ranked or
  /// there is no earlier result.
  int? get change => position == null || previousPosition == null ? null : previousPosition! - position!;

  Map<String, Object?> toJson() => {
    'app': appId,
    'keyword': keyword,
    'country': country,
    'channel': channel.name,
    'position': position,
    'searched_depth': searchedDepth,
    'previous_position': previousPosition,
    'previous_day': previousDay,
    'change': change,
  };
}

@immutable
class TrackError {
  const TrackError({
    required this.appId,
    required this.keyword,
    required this.country,
    required this.channel,
    required this.message,
  });

  final String appId;
  final String keyword;
  final String country;
  final Channel channel;
  final String message;

  Map<String, Object?> toJson() => {
    'app': appId,
    'keyword': keyword,
    'country': country,
    'channel': channel.name,
    'message': message,
  };

  @override
  String toString() => '$appId "$keyword" ${channel.label} ${country.toUpperCase()}: $message';
}

@immutable
class TrackReport {
  const TrackReport({required this.day, required this.results, required this.errors});

  final String day;
  final List<RankResult> results;
  final List<TrackError> errors;

  Map<String, Object?> toJson() => {
    'day': day,
    'results': [for (final r in results) r.toJson()],
    'errors': [for (final e in errors) e.toJson()],
  };
}

/// Records where each app ranks for its tracked keywords, once per day.
///
/// Running it again the same day updates the day's rows. Each store search
/// is shared by every app tracking the same keyword. A failure skips that
/// keyword and is reported. See docs/METRICS.md, section Ranking.
class RankTracker {
  RankTracker({required this.db, required this.sources, DateTime Function()? clock, this.onProgress, this.isCancelled})
    : _clock = clock ?? DateTime.now;

  final KestrelDatabase db;
  final Map<Channel, RankingSource> sources;
  final DateTime Function() _clock;
  final void Function(String message)? onProgress;

  /// Asked before each keyword. When true, the run stops with what it has.
  final bool Function()? isCancelled;

  Future<TrackReport> run(List<AppConfig> apps, List<String> countries) async {
    final now = _clock();
    final day = dayKey(now);
    await db.syncApps(apps, now: now);
    final results = <RankResult>[];
    final errors = <TrackError>[];
    // One search per keyword, country and channel, shared by every app.
    final searches = <String, Future<List<String>>>{};

    for (final app in apps) {
      for (final keyword in app.track) {
        for (final country in countries) {
          for (final channel in [if (app.onAppStore) Channel.appStore, if (app.onGooglePlay) Channel.googlePlay]) {
            final source = sources[channel];
            if (source == null) continue;
            if (isCancelled?.call() ?? false) break;
            final storeId = channel == Channel.appStore ? app.appStoreId! : app.playPackage!;
            onProgress?.call('${app.id}: "$keyword" ${channel.label} ${country.toUpperCase()}');
            try {
              final ids = await searches.putIfAbsent(
                '$channel $country $keyword',
                () => source.rankedIds(keyword, country),
              );
              final index = ids.indexOf(storeId);
              final position = index < 0 ? null : index + 1;
              final keywordId = await db.keywordId(keyword, country, channel, now: now);
              final previous = await db.lastRankingBefore(app.id, keywordId, day);
              await db.saveRanking(app.id, keywordId, day, position, source.rankingDepth);
              results.add(
                RankResult(
                  appId: app.id,
                  keyword: keyword,
                  country: country,
                  channel: channel,
                  position: position,
                  searchedDepth: source.rankingDepth,
                  previousPosition: previous?.position,
                  previousDay: previous?.day,
                  hadPrevious: previous != null,
                ),
              );
            } on Object catch (e) {
              errors.add(
                TrackError(appId: app.id, keyword: keyword, country: country, channel: channel, message: '$e'),
              );
            }
          }
        }
      }
    }
    return TrackReport(day: day, results: results, errors: errors);
  }
}

extension RankingQueries on KestrelDatabase {
  Future<void> saveRanking(String appId, int keywordId, String day, int? position, int searchedDepth) =>
      into(rankings).insertOnConflictUpdate(
        RankingsCompanion.insert(
          appId: appId,
          keywordId: keywordId,
          day: day,
          position: Value(position),
          searchedDepth: Value(searchedDepth),
        ),
      );

  /// The latest ranking of [appId] for [keywordId] strictly before [day].
  Future<RankingRow?> lastRankingBefore(String appId, int keywordId, String day) =>
      (select(rankings)
            ..where((r) => r.appId.equals(appId) & r.keywordId.equals(keywordId) & r.day.isSmallerThanValue(day))
            ..orderBy([(r) => OrderingTerm.desc(r.day)])
            ..limit(1))
          .getSingleOrNull();
}
