import 'package:meta/meta.dart';

import '../config/config.dart';
import '../model.dart';
import '../storage/database.dart';

/// What one source sync gets: the apps to sync and the days to cover.
@immutable
class SyncWindow {
  const SyncWindow({required this.apps, required this.from, required this.to});

  /// The [days] days that end yesterday, since store reports lag a day.
  factory SyncWindow.lastDays(List<AppConfig> apps, int days, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final to = DateTime.utc(today.year, today.month, today.day - 1);
    return SyncWindow(
      apps: apps,
      from: dayKey(to.subtract(Duration(days: days - 1))),
      to: dayKey(to),
    );
  }

  final List<AppConfig> apps;

  /// First and last day, `YYYY-MM-DD`, inclusive.
  final String from;
  final String to;

  /// Every day from [from] to [to].
  Iterable<String> get days sync* {
    for (var d = DateTime.parse(from); !d.isAfter(DateTime.parse(to)); d = d.add(const Duration(days: 1))) {
      yield dayKey(d);
    }
  }
}

@immutable
class SyncResult {
  const SyncResult(this.source, {this.rows = 0, this.notes = const []});

  final String source;

  /// Rows written to the database.
  final int rows;

  /// Things the user should know, like "reports start in 1 to 2 days".
  final List<String> notes;
}

/// One external service `kestrel sync` pulls from.
abstract interface class PerformanceSync {
  String get name;

  Future<SyncResult> run(KestrelDatabase db, SyncWindow window, {void Function(String)? onProgress});
}
