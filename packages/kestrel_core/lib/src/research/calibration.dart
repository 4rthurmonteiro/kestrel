import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' show Variable;
import 'package:meta/meta.dart';

import '../model.dart';
import '../reports/keyword_report.dart';
import '../storage/database.dart';

/// A keyword with both Kestrel's autocomplete estimate and an official
/// popularity, on the same day.
@immutable
class CalibrationPair {
  const CalibrationPair({
    required this.keyword,
    required this.country,
    required this.channel,
    required this.day,
    required this.estimate,
    required this.official,
    this.searchVolume,
  });

  final String keyword;
  final String country;
  final Channel channel;
  final String day;
  final int estimate;
  final int official;
  final int? searchVolume;

  Map<String, Object?> toJson() => {
    'keyword': keyword,
    'country': country,
    'channel': channel.name,
    'day': day,
    'estimate': estimate,
    'official': official,
    if (searchVolume != null) 'monthly_searches': searchVolume,
  };
}

/// How well the estimate follows the official number on one channel.
@immutable
class CalibrationSummary {
  const CalibrationSummary({
    required this.channel,
    required this.pairs,
    required this.pearson,
    required this.spearman,
    required this.meanAbsoluteDifference,
    required this.slope,
    required this.intercept,
    required this.buckets,
  });

  final Channel channel;
  final int pairs;

  /// Linear correlation, -1 to 1. Null with fewer than 3 pairs or no spread.
  final double? pearson;

  /// Rank correlation, -1 to 1: does a higher estimate mean a higher
  /// official number? Null like [pearson].
  final double? spearman;

  /// Average of |official − estimate|.
  final double meanAbsoluteDifference;

  /// Least squares line `official ≈ slope × estimate + intercept`. Null
  /// like [pearson].
  final double? slope;
  final double? intercept;

  /// Mean official popularity per estimate range of 20.
  final List<CalibrationBucket> buckets;

  Map<String, Object?> toJson() => {
    'channel': channel.name,
    'pairs': pairs,
    'pearson': pearson,
    'spearman': spearman,
    'mean_absolute_difference': meanAbsoluteDifference,
    'fit': slope == null ? null : {'slope': slope, 'intercept': intercept},
    'buckets': [for (final b in buckets) b.toJson()],
  };
}

@immutable
class CalibrationBucket {
  const CalibrationBucket(this.from, this.to, this.count, this.meanOfficial);

  /// Estimate range, inclusive.
  final int from;
  final int to;
  final int count;
  final double? meanOfficial;

  Map<String, Object?> toJson() => {
    'estimate_from': from,
    'estimate_to': to,
    'count': count,
    'mean_official': meanOfficial,
  };
}

/// The latest pair per keyword, from snapshots where the popularity was
/// official and the estimate was kept.
Future<List<CalibrationPair>> calibrationPairs(KestrelDatabase db, {Channel? channel, String? country}) async {
  final rows = await db
      .customSelect(
        'SELECT k.keyword, k.country, k.channel, s.day, s.popularity, s.estimated_popularity, s.search_volume '
        'FROM keyword_snapshots s JOIN keywords k ON k.id = s.keyword_id '
        "WHERE s.popularity_type = 'official' AND s.estimated_popularity IS NOT NULL AND s.popularity IS NOT NULL "
        '${channel == null ? '' : 'AND k.channel = ? '}${country == null ? '' : 'AND k.country = ? '}'
        'AND s.day = (SELECT MAX(s2.day) FROM keyword_snapshots s2 WHERE s2.keyword_id = s.keyword_id '
        "AND s2.popularity_type = 'official' AND s2.estimated_popularity IS NOT NULL) "
        'ORDER BY k.channel, k.country, k.keyword',
        variables: [
          if (channel != null) Variable.withString(channel.name),
          if (country != null) Variable.withString(country),
        ],
      )
      .get();
  return [
    for (final r in rows)
      CalibrationPair(
        keyword: r.read<String>('keyword'),
        country: r.read<String>('country'),
        channel: Channel.values.byName(r.read<String>('channel')),
        day: r.read<String>('day'),
        estimate: r.read<int>('estimated_popularity'),
        official: r.read<int>('popularity'),
        searchVolume: r.read<int?>('search_volume'),
      ),
  ];
}

/// Summaries per channel, in [Channel] order, for channels with pairs.
List<CalibrationSummary> summarizeCalibration(List<CalibrationPair> pairs) => [
  for (final channel in Channel.values)
    if (pairs.any((p) => p.channel == channel)) _summarize(channel, pairs.where((p) => p.channel == channel).toList()),
];

CalibrationSummary _summarize(Channel channel, List<CalibrationPair> pairs) {
  final x = [for (final p in pairs) p.estimate.toDouble()];
  final y = [for (final p in pairs) p.official.toDouble()];
  final r = pearson(x, y);
  double? slope;
  double? intercept;
  if (r != null) {
    final mx = _mean(x);
    final my = _mean(y);
    var sxy = 0.0;
    var sxx = 0.0;
    for (var i = 0; i < x.length; i++) {
      sxy += (x[i] - mx) * (y[i] - my);
      sxx += (x[i] - mx) * (x[i] - mx);
    }
    slope = sxy / sxx;
    intercept = my - slope * mx;
  }
  return CalibrationSummary(
    channel: channel,
    pairs: pairs.length,
    pearson: r,
    spearman: pearson(ranks(x), ranks(y)),
    meanAbsoluteDifference: _mean([for (var i = 0; i < x.length; i++) (y[i] - x[i]).abs()]),
    slope: slope,
    intercept: intercept,
    buckets: [
      for (var from = 0; from <= 80; from += 20)
        () {
          final to = from == 80 ? 100 : from + 19;
          final inside = [
            for (final p in pairs)
              if (p.estimate >= from && p.estimate <= to) p.official.toDouble(),
          ];
          return CalibrationBucket(from, to, inside.length, inside.isEmpty ? null : _mean(inside));
        }(),
    ],
  );
}

double _mean(List<double> v) => v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;

/// Pearson correlation, or null with fewer than 3 values or no spread.
double? pearson(List<double> x, List<double> y) {
  if (x.length < 3 || x.length != y.length) return null;
  final mx = _mean(x);
  final my = _mean(y);
  var sxy = 0.0;
  var sxx = 0.0;
  var syy = 0.0;
  for (var i = 0; i < x.length; i++) {
    sxy += (x[i] - mx) * (y[i] - my);
    sxx += (x[i] - mx) * (x[i] - mx);
    syy += (y[i] - my) * (y[i] - my);
  }
  if (sxx == 0 || syy == 0) return null;
  return sxy / sqrt(sxx * syy);
}

/// Ranks starting at 1, ties sharing their average rank.
List<double> ranks(List<double> v) {
  final order = List.generate(v.length, (i) => i)..sort((a, b) => v[a].compareTo(v[b]));
  final out = List.filled(v.length, 0.0);
  for (var i = 0; i < order.length;) {
    var j = i;
    while (j + 1 < order.length && v[order[j + 1]] == v[order[i]]) {
      j++;
    }
    final rank = (i + j) / 2 + 1;
    for (var k = i; k <= j; k++) {
      out[order[k]] = rank;
    }
    i = j + 1;
  }
  return out;
}

/// The calibration as text, JSON or CSV (the pairs). HTML is not offered.
String renderCalibration(List<CalibrationPair> pairs, ReportFormat format) {
  final summaries = summarizeCalibration(pairs);
  switch (format) {
    case ReportFormat.json:
      return '${const JsonEncoder.withIndent('  ').convert({
        'summaries': [for (final s in summaries) s.toJson()],
        'pairs': [for (final p in pairs) p.toJson()],
      })}\n';
    case ReportFormat.csv:
      final out = StringBuffer('keyword,country,channel,day,estimate,official,monthly_searches\r\n');
      for (final p in pairs) {
        out.write(
          '${[p.keyword, p.country, p.channel.name, p.day, '${p.estimate}', '${p.official}', '${p.searchVolume ?? ''}'].map(csvCell).join(',')}\r\n',
        );
      }
      return out.toString();
    case ReportFormat.terminal || ReportFormat.html:
      final out = StringBuffer();
      if (summaries.isEmpty) {
        return 'No calibration data yet. It is collected when "kestrel keywords research" gets official popularity '
            'from Apple Ads (App Store) or Keyword Planner (Google).\n';
      }
      String f(double? v) => v == null ? 'n/a' : v.toStringAsFixed(2);
      for (final s in summaries) {
        out
          ..writeln('${s.channel.label}: ${s.pairs} keyword(s) with both numbers')
          ..writeln('  Rank correlation (Spearman): ${f(s.spearman)}   Linear (Pearson): ${f(s.pearson)}')
          ..writeln('  Average difference: ${s.meanAbsoluteDifference.toStringAsFixed(1)} points')
          ..writeln(
            s.slope == null
                ? '  Fit: not enough data'
                : '  Fit: official ≈ ${s.slope!.toStringAsFixed(2)} × estimate '
                      '${s.intercept! < 0 ? '−' : '+'} ${s.intercept!.abs().toStringAsFixed(1)}',
          )
          ..writeln('  Estimate   Keywords   Mean official');
        for (final b in s.buckets) {
          out.writeln(
            '  ${'${b.from}-${b.to}'.padRight(9)}  ${'${b.count}'.padLeft(8)}   '
            '${b.meanOfficial == null ? '-' : b.meanOfficial!.toStringAsFixed(1)}',
          );
        }
        out.writeln();
      }
      out.writeln(
        'Fewer than 30 keywords per channel is too few to change the formula. Correlations near 1 mean the estimate '
        'ranks keywords like the official number. See docs/METRICS.md, section Popularity.',
      );
      return out.toString();
  }
}
