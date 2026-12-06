import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../model.dart';
import '../storage/database.dart';
import '../storage/history.dart';

/// How one keyword ranked before and after a metadata change.
///
/// The "before" window is the [MetadataComparison.window] days before the
/// change. The "after" window starts on the day of the change, since a store
/// update can go live that same day. Averages count only the days the app
/// was ranked; [daysBefore] and [daysAfter] count every day with a result.
@immutable
class KeywordComparison {
  const KeywordComparison({
    required this.keyword,
    required this.country,
    required this.daysBefore,
    required this.rankedBefore,
    required this.averageBefore,
    required this.daysAfter,
    required this.rankedAfter,
    required this.averageAfter,
  });

  final String keyword;
  final String country;
  final int daysBefore;
  final int rankedBefore;
  final double? averageBefore;
  final int daysAfter;
  final int rankedAfter;
  final double? averageAfter;

  /// Positive when the app moved up. Null without a ranked day on each side.
  double? get change => averageBefore == null || averageAfter == null ? null : averageBefore! - averageAfter!;

  Map<String, Object?> toJson() => {
    'keyword': keyword,
    'country': country,
    'days_before': daysBefore,
    'ranked_before': rankedBefore,
    'average_before': averageBefore,
    'days_after': daysAfter,
    'ranked_after': rankedAfter,
    'average_after': averageAfter,
    'change': change,
  };
}

@immutable
class MetadataComparison {
  const MetadataComparison({required this.change, required this.window, required this.keywords});

  final MetadataChangeRow change;
  final int window;
  final List<KeywordComparison> keywords;

  Map<String, Object?> toJson() => {
    'change': {
      'id': change.id,
      'app': change.appId,
      'channel': change.channel.name,
      'day': change.day,
      'note': change.note,
    },
    'window_days': window,
    'keywords': [for (final k in keywords) k.toJson()],
  };
}

extension MetadataChangeQueries on KestrelDatabase {
  /// Records that [appId]'s metadata on [channel] changed on [day].
  Future<MetadataChangeRow> recordMetadataChange(
    String appId,
    Channel channel,
    String day,
    String note, {
    DateTime? now,
  }) {
    if (!channel.isStore) throw ArgumentError.value(channel, 'channel', 'metadata changes apply to a store');
    if (DateTime.tryParse(day) == null || day.length != 10) {
      throw ArgumentError.value(day, 'day', 'use YYYY-MM-DD');
    }
    return into(metadataChanges).insertReturning(
      MetadataChangesCompanion.insert(
        appId: appId,
        channel: channel,
        day: day,
        note: note.trim(),
        createdAt: now ?? DateTime.now(),
      ),
    );
  }

  /// [appId]'s recorded changes, newest first.
  Future<List<MetadataChangeRow>> metadataChangesFor(String appId) =>
      (select(metadataChanges)
            ..where((c) => c.appId.equals(appId))
            ..orderBy([(c) => OrderingTerm.desc(c.day), (c) => OrderingTerm.desc(c.id)]))
          .get();

  Future<MetadataChangeRow?> metadataChange(int id) =>
      (select(metadataChanges)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<bool> deleteMetadataChange(int id) async =>
      await (delete(metadataChanges)..where((c) => c.id.equals(id))).go() > 0;

  /// Compares [change]'s app rankings in the [window] days before it with
  /// the [window] days from it on, for every keyword of its store ranked on
  /// at least one of those days.
  Future<MetadataComparison> compareAroundChange(MetadataChangeRow change, {int window = 14}) async {
    if (window < 1) throw ArgumentError.value(window, 'window', 'must be 1 or more');
    final day = DateTime.parse(change.day);
    final from = dayKey(day.subtract(Duration(days: window)));
    final to = dayKey(day.add(Duration(days: window - 1)));
    final rows = await rankingsBetween(change.appId, from, to);

    final byKeyword = <int, (KeywordRow, List<RankingRow>)>{};
    for (final (keyword, ranking) in rows) {
      if (keyword.channel != change.channel) continue;
      byKeyword.putIfAbsent(keyword.id, () => (keyword, <RankingRow>[])).$2.add(ranking);
    }

    final comparisons =
        [
          for (final (keyword, rankings) in byKeyword.values)
            _compare(
              keyword,
              rankings.where((r) => r.day.compareTo(change.day) < 0),
              rankings.where((r) => r.day.compareTo(change.day) >= 0),
            ),
        ]..sort((a, b) {
          // Biggest moves first, keywords without a comparison last.
          final byChange = (b.change?.abs() ?? -1).compareTo(a.change?.abs() ?? -1);
          return byChange != 0 ? byChange : a.keyword.compareTo(b.keyword);
        });
    return MetadataComparison(change: change, window: window, keywords: comparisons);
  }
}

KeywordComparison _compare(KeywordRow keyword, Iterable<RankingRow> before, Iterable<RankingRow> after) {
  double? average(Iterable<RankingRow> rows) {
    final ranked = [for (final r in rows) ?r.position];
    return ranked.isEmpty ? null : ranked.reduce((a, b) => a + b) / ranked.length;
  }

  return KeywordComparison(
    keyword: keyword.keyword,
    country: keyword.country,
    daysBefore: before.length,
    rankedBefore: before.where((r) => r.position != null).length,
    averageBefore: average(before),
    daysAfter: after.length,
    rankedAfter: after.where((r) => r.position != null).length,
    averageAfter: average(after),
  );
}
