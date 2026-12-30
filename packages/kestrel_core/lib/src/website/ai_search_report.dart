import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../sources/google_apis/search_console_client.dart';
import '../storage/database.dart';
import 'search_console_report.dart';

/// One page inside Google's AI answers over a period.
@immutable
class AiSearchPage {
  const AiSearchPage({required this.url, required this.impressions, required this.clicks});

  final String url;
  final int impressions;
  final int clicks;

  double get ctr => impressions == 0 ? 0 : clicks / impressions;

  Map<String, Object?> toJson() => {
    'page': url,
    'impressions': impressions,
    'clicks': clicks,
    'ctr': double.parse(ctr.toStringAsFixed(4)),
  };
}

/// Which pages Google shows in its AI answers, most impressions first.
@immutable
class AiSearchReport {
  const AiSearchReport({
    required this.property,
    required this.from,
    required this.to,
    required this.country,
    required this.pages,
    required this.absent,
  });

  final String property;
  final String from;
  final String to;

  /// Two letters, or null for every country.
  final String? country;
  final List<AiSearchPage> pages;

  /// Indexed pages that no AI answer showed in the period, sorted. Known
  /// only after `kestrel website index`.
  final List<String> absent;

  int get impressions => pages.fold(0, (s, p) => s + p.impressions);
  int get clicks => pages.fold(0, (s, p) => s + p.clicks);

  /// The last day synced for [property], or null. AI answers can be empty
  /// for days, so the website's queries count too.
  static Future<String?> latestDay(KestrelDatabase db, String property) async {
    final max = db.aiSearchPages.day.max();
    final row =
        await (db.selectOnly(db.aiSearchPages)
              ..addColumns([max])
              ..where(db.aiSearchPages.property.equals(property)))
            .getSingle();
    final days = [?row.read(max), ?await SearchConsoleReport.latestDay(db, property)]..sort();
    return days.lastOrNull;
  }

  static Future<AiSearchReport> build(
    KestrelDatabase db,
    String property, {
    required String from,
    required String to,
    String? country,
  }) async {
    final select = db.select(db.aiSearchPages)
      ..where((r) => r.property.equals(property) & r.day.isBetweenValues(from, to));
    if (country != null) select.where((r) => r.country.equals(country));
    final totals = <String, (int, int)>{};
    for (final r in await select.get()) {
      final (impressions, clicks) = totals[r.page] ?? (0, 0);
      totals[r.page] = (impressions + r.impressions, clicks + r.clicks);
    }
    final pages =
        [
          for (final MapEntry(key: url, value: (impressions, clicks)) in totals.entries)
            AiSearchPage(url: url, impressions: impressions, clicks: clicks),
        ]..sort((a, b) {
          final byImpressions = b.impressions.compareTo(a.impressions);
          return byImpressions != 0 ? byImpressions : a.url.compareTo(b.url);
        });
    final indexed =
        await (db.select(db.pageIndexStatuses)
              ..where((r) => r.property.equals(property) & r.verdict.equals(PageInspection.indexed))
              ..orderBy([(r) => OrderingTerm.asc(r.url)]))
            .get();
    return AiSearchReport(
      property: property,
      from: from,
      to: to,
      country: country,
      pages: pages,
      absent: [
        for (final r in indexed)
          if (!totals.containsKey(r.url)) r.url,
      ],
    );
  }

  Map<String, Object?> toJson() => {
    'property': property,
    'from': from,
    'to': to,
    'country': country,
    'source': 'Google Search Console, generative AI performance',
    'type': 'official',
    'totals': {'impressions': impressions, 'clicks': clicks},
    'pages': [for (final p in pages) p.toJson()],
    'indexed_but_absent': absent,
  };
}
