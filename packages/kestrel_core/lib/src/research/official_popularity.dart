import 'package:meta/meta.dart';

/// Popularity a service reports itself, 0 to 100. See docs/METRICS.md,
/// section Popularity.
@immutable
class OfficialPopularity {
  const OfficialPopularity(this.value, {this.searchVolume, this.period});

  /// 0 to 100.
  final int value;

  /// Average monthly searches, when the service gives a volume.
  final int? searchVolume;

  /// The period the number covers, like `week of 2026-11-22`.
  final String? period;
}

/// A service that suggests keywords related to seeds, beyond the ones that
/// contain them.
abstract interface class KeywordIdeaSource {
  /// Shown in progress messages, like `Google Ads Keyword Planner`.
  String get label;

  /// Up to [limit] normalized ideas for [seeds] in [country], most searched
  /// first.
  Future<List<String>> ideas(List<String> seeds, String country, {int limit = 20});
}

/// A service that gives official popularity for many keywords at once.
abstract interface class PopularitySource {
  /// Shown as the metric's source, like `Apple Ads search popularity`.
  String get label;

  /// Popularity per normalized keyword in [country]. Keywords the service
  /// has no number for are left out; Kestrel keeps its estimate for them.
  Future<Map<String, OfficialPopularity>> popularity(List<String> keywords, String country);
}
