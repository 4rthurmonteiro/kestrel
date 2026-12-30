import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../sources/google_apis/search_console_client.dart';
import '../storage/database.dart';
import 'sitemap.dart';

/// Where a page stands with Google.
enum IndexState {
  indexed('indexed'),

  /// Not indexed, and published long enough ago that it should be.
  missing('missing'),

  /// Not indexed yet, and still new.
  waiting('waiting'),

  /// Google was not asked yet.
  unchecked('not checked');

  const IndexState(this.label);

  final String label;
}

@immutable
class PageIndexState {
  const PageIndexState(this.row, this.state);

  final PageIndexRow row;
  final IndexState state;

  Map<String, Object?> toJson() => {
    'url': row.url,
    'state': state.name,
    'verdict': row.verdict,
    'coverage': row.coverage,
    'known_since': row.knownSince.toUtc().toIso8601String(),
    'checked_at': row.checkedAt?.toUtc().toIso8601String(),
    'last_crawl_at': row.lastCrawlAt?.toUtc().toIso8601String(),
  };
}

@immutable
class IndexReport {
  const IndexReport({required this.property, required this.pages, required this.checked, this.error});

  final String property;

  /// Missing pages first, then waiting, not checked and indexed.
  final List<PageIndexState> pages;

  /// Pages Google was asked about in this run.
  final int checked;

  /// Why the run stopped before asking about every page, or null.
  final Object? error;

  List<PageIndexState> of(IndexState state) => [
    for (final p in pages)
      if (p.state == state) p,
  ];

  Map<String, Object?> toJson() => {
    'property': property,
    'source': 'Google Search Console, URL Inspection API',
    'type': 'official',
    'checked': checked,
    'error': error?.toString(),
    for (final s in IndexState.values) s.name: of(s).length,
    'pages': [for (final p in pages) p.toJson()],
  };
}

/// Follows every page of the sitemap until Google indexes it, and then
/// checks it now and again, since Google also drops pages.
class IndexMonitor {
  IndexMonitor({required this.db, required this.sitemaps, required this.searchConsole});

  /// How long a new page has before it counts as missing.
  static const defaultGrace = Duration(days: 5);

  /// How often indexed pages are asked about again.
  static const recheckIndexedAfter = Duration(days: 7);

  /// Pages asked about per run. Google allows 2,000 a day per website.
  static const defaultLimit = 500;

  final KestrelDatabase db;
  final SitemapReader sitemaps;
  final SearchConsoleClient searchConsole;

  /// With [all], indexed pages are asked about again too. When Google
  /// refuses a page the run stops, keeps what it has and reports the error.
  Future<IndexReport> run(
    Uri sitemap, {
    Duration grace = defaultGrace,
    int limit = defaultLimit,
    bool all = false,
    DateTime? now,
    void Function(String message)? onProgress,
  }) async {
    final at = now ?? DateTime.now();
    final property = searchConsole.property;
    await _saveSitemap(property, await sitemaps.read(sitemap), at);

    final due =
        (await _rows(property))
            .where(
              (r) =>
                  all ||
                  r.checkedAt == null ||
                  r.verdict != PageInspection.indexed ||
                  at.difference(r.checkedAt!) >= recheckIndexedAfter,
            )
            .toList()
          ..sort((a, b) {
            final x = a.checkedAt, y = b.checkedAt;
            if (x == null || y == null) return x == y ? a.url.compareTo(b.url) : (x == null ? -1 : 1);
            return x.compareTo(y);
          });

    var checked = 0;
    Object? error;
    for (final row in due.take(limit)) {
      onProgress?.call('Asking Google about ${row.url}');
      final PageInspection result;
      try {
        result = await searchConsole.inspect(row.url);
      } on Exception catch (e) {
        error = e;
        break;
      }
      await (db.update(db.pageIndexStatuses)..where((r) => r.property.equals(property) & r.url.equals(row.url))).write(
        PageIndexStatusesCompanion(
          checkedAt: Value(at),
          verdict: Value(result.verdict),
          coverage: Value(result.coverage),
          lastCrawlAt: Value(result.lastCrawlAt),
        ),
      );
      checked++;
    }

    const order = [IndexState.missing, IndexState.waiting, IndexState.unchecked, IndexState.indexed];
    final pages = [for (final r in await _rows(property)) PageIndexState(r, stateOf(r, now: at, grace: grace))]
      ..sort((a, b) {
        final byState = order.indexOf(a.state).compareTo(order.indexOf(b.state));
        return byState != 0 ? byState : a.row.url.compareTo(b.row.url);
      });
    return IndexReport(property: property, pages: pages, checked: checked, error: error);
  }

  static IndexState stateOf(PageIndexRow row, {required DateTime now, Duration grace = defaultGrace}) {
    if (row.checkedAt == null) return IndexState.unchecked;
    if (row.verdict == PageInspection.indexed) return IndexState.indexed;
    return now.difference(row.knownSince) >= grace ? IndexState.missing : IndexState.waiting;
  }

  Future<List<PageIndexRow>> _rows(String property) =>
      (db.select(db.pageIndexStatuses)..where((r) => r.property.equals(property))).get();

  /// Adds new pages and forgets those no longer in the sitemap.
  Future<void> _saveSitemap(String property, List<SitemapPage> pages, DateTime now) => db.transaction(() async {
    final known = {for (final r in await _rows(property)) r.url: r};
    for (final page in pages) {
      final old = known.remove(page.url);
      final modified = page.lastModified;
      final since = old?.knownSince ?? now;
      final earliest = modified != null && modified.isBefore(since) ? modified : since;
      if (old == null) {
        await db
            .into(db.pageIndexStatuses)
            .insert(PageIndexStatusesCompanion.insert(property: property, url: page.url, knownSince: earliest));
      } else if (earliest != old.knownSince) {
        await (db.update(db.pageIndexStatuses)..where((r) => r.property.equals(property) & r.url.equals(page.url)))
            .write(PageIndexStatusesCompanion(knownSince: Value(earliest)));
      }
    }
    for (final gone in known.keys) {
      await (db.delete(db.pageIndexStatuses)..where((r) => r.property.equals(property) & r.url.equals(gone))).go();
    }
  });
}
