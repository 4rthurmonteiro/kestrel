/// Where a keyword is searched.
enum Channel {
  appStore,
  googlePlay,
  google;

  bool get isStore => this != google;

  /// The name people know, like `App Store`.
  String get label => switch (this) {
    appStore => 'App Store',
    googlePlay => 'Google Play',
    google => 'Google',
  };
}

/// How a keyword relates to an app. Set by the user. See docs/METRICS.md.
enum Relevance { core, related, irrelevant }

/// Where a number comes from. See docs/METRICS.md.
enum MetricType {
  /// Reported by the store or service itself.
  official,

  /// Calculated from official numbers.
  derived,

  /// Kestrel's own approximation. Reports always label these.
  estimated,
}

/// Formats a date as `YYYY-MM-DD`, the key used for daily rows in storage.
///
/// Only the calendar date of [date] is used, in its own time zone.
String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// What a revenue row is for. Ads live in their own table.
enum RevenueKind {
  /// Paid app downloads.
  app,

  /// One-time in-app purchases.
  inApp,

  /// Subscription payments.
  subscription,
}
