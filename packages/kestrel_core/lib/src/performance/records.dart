import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../model.dart';
import '../storage/database.dart';

/// Store funnel counts for one app, store, day, country and source. Null
/// fields are left as they are in the database, so two reports can each
/// fill their own columns of the same row.
@immutable
class StoreMetricRecord {
  const StoreMetricRecord({
    required this.appId,
    required this.channel,
    required this.day,
    required this.country,
    this.source = '',
    this.impressions,
    this.pageViews,
    this.downloads,
    this.installs,
  });

  final String appId;
  final Channel channel;
  final String day;
  final String country;
  final String source;
  final int? impressions;
  final int? pageViews;
  final int? downloads;
  final int? installs;
}

@immutable
class RevenueRecord {
  const RevenueRecord({
    required this.appId,
    required this.channel,
    required this.day,
    required this.country,
    required this.kind,
    required this.currency,
    required this.units,
    required this.grossMicros,
    this.proceedsMicros,
    this.proceedsCurrency,
    this.proceedsType,
  });

  final String appId;
  final Channel channel;
  final String day;
  final String country;
  final RevenueKind kind;
  final String currency;
  final int units;
  final int grossMicros;
  final int? proceedsMicros;
  final String? proceedsCurrency;
  final MetricType? proceedsType;

  /// The key rows are summed on.
  String get key => '$appId|${channel.name}|$day|$country|${kind.name}|$currency';

  RevenueRecord operator +(RevenueRecord o) => RevenueRecord(
    appId: appId,
    channel: channel,
    day: day,
    country: country,
    kind: kind,
    currency: currency,
    units: units + o.units,
    grossMicros: grossMicros + o.grossMicros,
    proceedsMicros: proceedsMicros == null && o.proceedsMicros == null
        ? null
        : (proceedsMicros ?? 0) + (o.proceedsMicros ?? 0),
    proceedsCurrency: proceedsCurrency ?? o.proceedsCurrency,
    proceedsType: proceedsType ?? o.proceedsType,
  );
}

@immutable
class SubscriptionRecord {
  const SubscriptionRecord({
    required this.appId,
    required this.channel,
    required this.day,
    required this.country,
    this.activePaid,
    this.activeTrial,
    this.newPaid,
    this.newTrial,
    this.trialConverted,
    this.cancelled,
  });

  final String appId;
  final Channel channel;
  final String day;
  final String country;
  final int? activePaid;
  final int? activeTrial;
  final int? newPaid;
  final int? newTrial;
  final int? trialConverted;
  final int? cancelled;

  String get key => '$appId|${channel.name}|$day|$country';

  /// Sums counts, keeping null only where both sides are null.
  SubscriptionRecord operator +(SubscriptionRecord o) {
    int? add(int? a, int? b) => a == null && b == null ? null : (a ?? 0) + (b ?? 0);
    return SubscriptionRecord(
      appId: appId,
      channel: channel,
      day: day,
      country: country,
      activePaid: add(activePaid, o.activePaid),
      activeTrial: add(activeTrial, o.activeTrial),
      newPaid: add(newPaid, o.newPaid),
      newTrial: add(newTrial, o.newTrial),
      trialConverted: add(trialConverted, o.trialConverted),
      cancelled: add(cancelled, o.cancelled),
    );
  }
}

/// Sums [records] that share a key.
List<T> sumByKey<T>(Iterable<T> records, String Function(T) key, T Function(T, T) add) {
  final out = <String, T>{};
  for (final r in records) {
    final k = key(r);
    final existing = out[k];
    out[k] = existing == null ? r : add(existing, r);
  }
  return out.values.toList();
}

/// Adds, per day, country and channel, a total row with an empty source.
List<StoreMetricRecord> withSourceTotals(Iterable<StoreMetricRecord> records) {
  int? add(int? a, int? b) => a == null && b == null ? null : (a ?? 0) + (b ?? 0);
  final bySource = <String, StoreMetricRecord>{};
  final totals = <String, StoreMetricRecord>{};
  for (final r in records) {
    final k = '${r.appId}|${r.channel.name}|${r.day}|${r.country}|${r.source}';
    final t = '${r.appId}|${r.channel.name}|${r.day}|${r.country}';
    for (final (map, key, source) in [(bySource, k, r.source), (totals, t, '')]) {
      if (source == '' && map == bySource) continue;
      final e = map[key];
      map[key] = StoreMetricRecord(
        appId: r.appId,
        channel: r.channel,
        day: r.day,
        country: r.country,
        source: source,
        impressions: add(e?.impressions, r.impressions),
        pageViews: add(e?.pageViews, r.pageViews),
        downloads: add(e?.downloads, r.downloads),
        installs: add(e?.installs, r.installs),
      );
    }
  }
  return [...bySource.values, ...totals.values];
}

extension PerformanceWrites on KestrelDatabase {
  Future<void> saveStoreMetrics(Iterable<StoreMetricRecord> records) => batch((b) {
    for (final r in records) {
      final row = StoreMetricsCompanion.insert(
        appId: r.appId,
        channel: r.channel,
        day: r.day,
        country: r.country,
        source: Value(r.source),
        impressions: r.impressions == null ? const Value.absent() : Value(r.impressions),
        pageViews: r.pageViews == null ? const Value.absent() : Value(r.pageViews),
        downloads: r.downloads == null ? const Value.absent() : Value(r.downloads),
        installs: r.installs == null ? const Value.absent() : Value(r.installs),
      );
      b.insert(storeMetrics, row, onConflict: DoUpdate((_) => row));
    }
  });

  /// Replaces the revenue of each record's key. Converted amounts are reset
  /// and filled again by the currency converter.
  Future<void> saveRevenue(Iterable<RevenueRecord> records) => batch((b) {
    for (final r in records) {
      b.insert(
        revenues,
        RevenuesCompanion.insert(
          appId: r.appId,
          channel: r.channel,
          day: r.day,
          country: r.country,
          kind: r.kind,
          currency: r.currency,
          units: Value(r.units),
          grossMicros: r.grossMicros,
          proceedsMicros: Value(r.proceedsMicros),
          proceedsCurrency: Value(r.proceedsCurrency),
          proceedsType: Value(r.proceedsType),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  });

  Future<void> saveSubscriptions(Iterable<SubscriptionRecord> records) => batch((b) {
    Value<int?> v(int? x) => x == null ? const Value.absent() : Value(x);
    for (final r in records) {
      final row = SubscriptionMetricsCompanion.insert(
        appId: r.appId,
        channel: r.channel,
        day: r.day,
        country: r.country,
        activePaid: v(r.activePaid),
        activeTrial: v(r.activeTrial),
        newPaid: v(r.newPaid),
        newTrial: v(r.newTrial),
        trialConverted: v(r.trialConverted),
        cancelled: v(r.cancelled),
      );
      b.insert(subscriptionMetrics, row, onConflict: DoUpdate((_) => row));
    }
  });

  /// The version of [name] imported last from [source], or null.
  Future<String?> importedVersion(String source, String name) async => (await (select(
    importedFiles,
  )..where((f) => f.source.equals(source) & f.name.equals(name))).getSingleOrNull())?.version;

  Future<void> markImported(String source, String name, String version, {DateTime? now}) => into(importedFiles)
      .insertOnConflictUpdate(
        ImportedFilesCompanion.insert(source: source, name: name, version: version, importedAt: now ?? DateTime.now()),
      );
}

/// A tab or comma separated report, read by column name.
class ReportTable {
  ReportTable._(this.columns, this.rows, this.source, this.report);

  /// Parses [text]. Throws naming the first [required] column missing.
  factory ReportTable.parse(
    String text, {
    required String source,
    required String report,
    String separator = '\t',
    List<String> required = const [],
  }) {
    final lines = text.split(RegExp(r'\r?\n')).where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) return ReportTable._(const {}, const [], source, report);
    List<String> split(String line) => separator == ',' ? _splitCsv(line) : line.split(separator);
    final header = split(lines.first.replaceFirst('﻿', '')).map((h) => h.trim()).toList();
    final columns = {for (var i = 0; i < header.length; i++) header[i]: i};
    for (final c in required) {
      if (!columns.containsKey(c)) throw ReportFormatException(source, report, 'no "$c" column');
    }
    return ReportTable._(columns, [for (final l in lines.skip(1)) split(l)], source, report);
  }

  final Map<String, int> columns;
  final List<List<String>> rows;
  final String source;
  final String report;

  bool has(String column) => columns.containsKey(column);

  /// The trimmed cell of [column] in [row], empty when absent.
  String cell(List<String> row, String column) {
    final i = columns[column];
    return i == null || i >= row.length ? '' : row[i].trim();
  }

  int intCell(List<String> row, String column) =>
      int.tryParse(cell(row, column).replaceAll(',', '')) ?? double.tryParse(cell(row, column))?.round() ?? 0;

  /// A decimal amount as integer micros, like "1.99" to 1990000.
  int microsCell(List<String> row, String column) => toMicros(cell(row, column));
}

int toMicros(String text) {
  final v = double.tryParse(text.replaceAll(',', '').trim());
  return v == null ? 0 : (v * 1000000).round();
}

/// Splits one CSV line, honoring double quotes.
List<String> _splitCsv(String line) {
  final out = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (quoted) {
      if (ch == '"') {
        if (i + 1 < line.length && line[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(ch);
      }
    } else if (ch == '"') {
      quoted = true;
    } else if (ch == ',') {
      out.add(cell.toString());
      cell.clear();
    } else {
      cell.write(ch);
    }
  }
  out.add(cell.toString());
  return out;
}

/// A report file is not in the format Kestrel expects.
class ReportFormatException implements Exception {
  ReportFormatException(this.source, this.report, this.message);

  final String source;
  final String report;
  final String message;

  @override
  String toString() => '$source $report: $message. The report format may have changed.';
}
