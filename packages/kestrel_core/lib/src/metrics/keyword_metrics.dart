import 'dart:math';

import 'package:meta/meta.dart';

import '../model.dart';
import '../sources/source.dart';

/// A metric value with where it came from. See docs/METRICS.md.
@immutable
class Metric {
  const Metric(this.value, this.type, this.source);

  /// 0 to 100.
  final int value;
  final MetricType type;

  /// Human readable origin, like `App Store autocomplete depth`.
  final String source;

  Map<String, Object?> toJson() => {'value': value, 'type': type.name, 'source': source};
}

/// Where a keyword first appears while typing it one character at a time.
@immutable
class AutocompleteDepth {
  const AutocompleteDepth({required this.depth, required this.position, required this.length});

  /// Characters typed until the keyword appears, or null if it never does.
  final int? depth;

  /// Its index in the suggestion list at that moment (0 = first).
  final int? position;

  /// Characters in the keyword.
  final int length;
}

/// Estimated popularity from autocomplete depth, 5 to 100.
///
/// ```
/// popularity = clamp(100 × (1 − (depth − 1) / length) − 2 × position, 5, 100)
/// popularity = 5 when depth is null
/// ```
int autocompletePopularity(AutocompleteDepth d) {
  final depth = d.depth;
  if (depth == null || d.length == 0) return 5;
  final raw = 100 * (1 - (depth - 1) / d.length) - 2 * (d.position ?? 0);
  return raw.clamp(5, 100).round();
}

/// Types [keyword] one character at a time into [source] and records where
/// it first appears. Stops as soon as it does.
Future<AutocompleteDepth> measureAutocompleteDepth(AutocompleteSource source, String keyword, String country) async {
  final k = normalizeKeyword(keyword);
  for (var i = 1; i <= k.length; i++) {
    final prefix = k.substring(0, i);
    // A prefix ending in a space suggests the same as without it.
    if (prefix.endsWith(' ')) continue;
    final suggestions = await source.suggest(prefix, country);
    final position = suggestions.indexOf(k);
    if (position >= 0) return AutocompleteDepth(depth: i, position: position, length: k.length);
  }
  return AutocompleteDepth(depth: null, position: null, length: k.length);
}

/// One of the top results, as difficulty sees it.
@immutable
class Competitor {
  const Competitor({required this.title, required this.ratingsCount});

  factory Competitor.fromApp(StoreApp app) => Competitor(title: app.title, ratingsCount: app.ratingsCount ?? 0);

  final String title;
  final int ratingsCount;
}

/// Estimated difficulty from the top results, 0 to 100. Stores only.
///
/// ```
/// strength_i  = clamp(log10(ratings_i + 1) / 6, 0, 1)
/// strength    = average of strength_i
/// title_match = share of the top 10 whose title contains every word of the keyword
/// difficulty  = round(100 × (0.7 × strength + 0.3 × title_match))
/// ```
///
/// Uses at most the first 10 results. No results means difficulty 0.
int difficulty(String keyword, List<Competitor> results) {
  final top = results.take(10).toList();
  if (top.isEmpty) return 0;
  final strength =
      top.map((c) => (log(c.ratingsCount + 1) / ln10 / 6).clamp(0.0, 1.0)).reduce((a, b) => a + b) / top.length;
  final titleMatch = top.where((c) => titleContainsAllWords(c.title, keyword)).length / top.length;
  return (100 * (0.7 * strength + 0.3 * titleMatch)).round();
}

/// Whether [title] contains every word of [keyword], ignoring case and
/// punctuation.
bool titleContainsAllWords(String title, String keyword) {
  final titleWords = _words(title).toSet();
  return _words(keyword).every(titleWords.contains);
}

Iterable<String> _words(String text) =>
    text.toLowerCase().split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)).where((w) => w.isNotEmpty);

/// Opportunity, 0 to 100: `popularity × (100 − difficulty) / 100`.
///
/// On Google, where there is no difficulty yet, opportunity equals
/// popularity (pass a null [difficulty]).
int opportunity(int popularity, int? difficulty) =>
    difficulty == null ? popularity : (popularity * (100 - difficulty) / 100).round();
