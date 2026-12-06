import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../config/config.dart';
import '../model.dart';
import '../reports/keyword_report.dart' show ReportFormat, csvCell;
import '../storage/database.dart';

enum FigureUnit { count, money, percent, ratio }

/// One number in a performance report, with where it comes from.
@immutable
class Figure {
  const Figure(this.key, this.label, this.value, this.unit, this.type, this.source, {this.note});

  final String key;
  final String label;

  /// Null when there is no data for the period.
  final double? value;
  final FigureUnit unit;
  final MetricType type;
  final String source;
  final String? note;

  Map<String, Object?> toJson() => {
    'key': key,
    'label': label,
    'value': value,
    'unit': unit.name,
    'type': type.name,
    'source': source,
    'note': ?note,
  };
}

@immutable
class FigureSection {
  const FigureSection(this.title, this.figures);

  final String title;
  final List<Figure> figures;

  Figure? operator [](String key) => figures.where((f) => f.key == key).firstOrNull;
}

/// App performance for a period, built from what `kestrel sync` stored.
/// See docs/METRICS.md, sections 2 to 4.
@immutable
class PerformanceReport {
  const PerformanceReport({
    required this.app,
    required this.from,
    required this.to,
    required this.countries,
    required this.currency,
    required this.sections,
    required this.notes,
    required this.generatedAt,
  });

  final AppConfig app;
  final String from;
  final String to;

  /// Empty means every country.
  final Set<String> countries;
  final String currency;
  final List<FigureSection> sections;
  final List<String> notes;
  final DateTime generatedAt;

  FigureSection? section(String title) => sections.where((s) => s.title == title).firstOrNull;

  Map<String, Object?> toJson() => {
    'app': app.id,
    'model': app.model.name,
    'from': from,
    'to': to,
    'countries': countries.isEmpty ? 'all' : (countries.toList()..sort()),
    'currency': currency,
    'generated_at': generatedAt.toUtc().toIso8601String(),
    'sections': [
      for (final s in sections)
        {
          'title': s.title,
          'figures': [for (final f in s.figures) f.toJson()],
        },
    ],
    'notes': notes,
  };

  static Future<PerformanceReport> build(
    KestrelDatabase db,
    AppConfig app, {
    required String from,
    required String to,
    required String reportCurrency,
    Set<String> countries = const {},
    DateTime? now,
  }) => _Builder(db, app, from, to, reportCurrency, countries).build(now ?? DateTime.now());
}

class _Builder {
  _Builder(this.db, this.app, this.from, this.to, this.currency, this.countries);

  final KestrelDatabase db;
  final AppConfig app;
  final String from;
  final String to;
  final String currency;
  final Set<String> countries;
  final notes = <String>[];

  Expression<bool> _inCountries(GeneratedColumn<String> country) =>
      countries.isEmpty ? const Constant(true) : country.isIn(countries);

  static double? _ratio(num? a, num? b) => a == null || b == null || b == 0 ? null : a / b;

  Future<PerformanceReport> build(DateTime now) async {
    final sections = <FigureSection>[];
    final funnels = <Channel, ({int? pageViews, int? downloads})>{};
    if (app.onAppStore) sections.add(await _funnel(Channel.appStore, funnels));
    if (app.onGooglePlay) sections.add(await _funnel(Channel.googlePlay, funnels));

    final revenue = await _revenueRows();
    final unconverted = revenue.where((r) => r.reportCurrency != currency || r.grossConvertedMicros == null).length;
    double? money(Iterable<int?> micros) {
      final list = micros.toList();
      return list.isEmpty ? null : list.fold<int>(0, (a, b) => a + (b ?? 0)) / 1e6;
    }

    final converted = revenue.where((r) => r.reportCurrency == currency && r.grossConvertedMicros != null).toList();
    final proceedsType = converted.any((r) => r.proceedsType == MetricType.estimated)
        ? MetricType.estimated
        : MetricType.official;
    const storeSource = 'App Store Connect sales reports, Google Play sales reports';
    final pageViews = funnels.values.fold<int?>(null, (a, f) => f.pageViews == null ? a : (a ?? 0) + f.pageViews!);
    final downloads = funnels.values.fold<int?>(null, (a, f) => f.downloads == null ? a : (a ?? 0) + f.downloads!);

    List<RevenueRow> ofKind(RevenueKind k) => converted.where((r) => r.kind == k).toList();
    final appSales = ofKind(RevenueKind.app);
    final subscriptionSales = ofKind(RevenueKind.subscription);
    final inAppSales = ofKind(RevenueKind.inApp);
    final storeGross = money(converted.map((r) => r.grossConvertedMicros));

    if (app.model == BusinessModel.paid) {
      final units = appSales.isEmpty ? null : appSales.fold<int>(0, (a, r) => a + r.units).toDouble();
      sections.add(
        FigureSection('Sales', [
          Figure('units', 'Units', units, FigureUnit.count, MetricType.official, storeSource),
          Figure('gross_revenue', 'Gross revenue', storeGross, FigureUnit.money, MetricType.official, storeSource),
          Figure(
            'net_revenue',
            'Net revenue',
            money(converted.map((r) => r.proceedsConvertedMicros)),
            FigureUnit.money,
            proceedsType,
            storeSource,
            note: proceedsType == MetricType.estimated ? 'Google Play fees estimated at 15%' : null,
          ),
          Figure(
            'purchase_conversion',
            'Purchase conversion',
            _ratio(units, pageViews),
            FigureUnit.percent,
            MetricType.derived,
            'units / page views',
          ),
        ]),
      );
    }

    // Ads, subscriptions and engagement apply to free apps, and to any app
    // that has their data.
    final ads = await _adRows();
    final engagement =
        await (db.select(db.engagements)
              ..where((e) => e.appId.equals(app.id) & e.day.isBetweenValues(from, to))
              ..orderBy([(e) => OrderingTerm.asc(e.day)]))
            .get();
    final dauSum = engagement.isEmpty ? null : engagement.fold<int>(0, (a, e) => a + (e.dau ?? 0));
    final adRevenue = money(ads.where((a) => a.reportCurrency == currency).map((a) => a.earningsConvertedMicros));
    final adImpressions = ads.isEmpty ? null : ads.fold<int>(0, (a, r) => a + r.impressions).toDouble();
    final unconvertedAds = ads.where((a) => a.reportCurrency != currency || a.earningsConvertedMicros == null).length;

    if (app.monetization.contains(Monetization.ads) || ads.isNotEmpty) {
      sections.add(
        FigureSection('Ads', [
          Figure(
            'ad_revenue',
            'Ad revenue',
            adRevenue,
            FigureUnit.money,
            MetricType.official,
            'AdMob estimated earnings',
          ),
          Figure('ad_impressions', 'Ad impressions', adImpressions, FigureUnit.count, MetricType.official, 'AdMob'),
          Figure(
            'ecpm',
            'eCPM',
            _ratio(adRevenue == null ? null : adRevenue * 1000, adImpressions),
            FigureUnit.money,
            MetricType.derived,
            'ad revenue / impressions × 1,000',
          ),
          Figure(
            'ad_arpdau',
            'Ad ARPDAU',
            _ratio(adRevenue, dauSum),
            FigureUnit.money,
            MetricType.derived,
            'ad revenue / daily active users',
          ),
        ]),
      );
    }

    final subscriptions = await _subscriptionRows();
    if (app.monetization.contains(Monetization.subscription) ||
        subscriptions.isNotEmpty ||
        subscriptionSales.isNotEmpty) {
      sections.add(await _subscriptions(subscriptions, subscriptionSales, money, proceedsType));
    }

    final subscriptionGross = money(subscriptionSales.map((r) => r.grossConvertedMicros));
    if (app.ga4Property != null || engagement.isNotEmpty) {
      final retention = await (db.select(
        db.retentions,
      )..where((r) => r.appId.equals(app.id) & r.cohortDay.isBetweenValues(from, to))).get();
      double? rate(int? Function(RetentionRow) at) {
        final rows = retention.where((r) => at(r) != null).toList();
        final users = rows.fold<int>(0, (a, r) => a + r.cohortSize);
        return users == 0 ? null : rows.fold<int>(0, (a, r) => a + at(r)!) / users;
      }

      final revenueForArpdau = adRevenue == null && subscriptionGross == null
          ? null
          : (adRevenue ?? 0) + (subscriptionGross ?? 0) + (money(inAppSales.map((r) => r.grossConvertedMicros)) ?? 0);
      const ga4 = 'Google Analytics (Firebase)';
      sections.add(
        FigureSection('Engagement', [
          Figure(
            'dau',
            'Daily active users (average)',
            engagement.isEmpty ? null : dauSum! / engagement.length,
            FigureUnit.count,
            MetricType.official,
            ga4,
          ),
          Figure(
            'wau',
            'Weekly active users (last day)',
            engagement.lastOrNull?.wau?.toDouble(),
            FigureUnit.count,
            MetricType.official,
            ga4,
          ),
          Figure(
            'mau',
            'Monthly active users (last day)',
            engagement.lastOrNull?.mau?.toDouble(),
            FigureUnit.count,
            MetricType.official,
            ga4,
            note: 'GA4 counts 28 days',
          ),
          Figure(
            'retention_d1',
            'Retention D1',
            rate((r) => r.day1),
            FigureUnit.percent,
            MetricType.official,
            '$ga4 cohorts',
          ),
          Figure(
            'retention_d7',
            'Retention D7',
            rate((r) => r.day7),
            FigureUnit.percent,
            MetricType.official,
            '$ga4 cohorts',
          ),
          Figure(
            'retention_d30',
            'Retention D30',
            rate((r) => r.day30),
            FigureUnit.percent,
            MetricType.official,
            '$ga4 cohorts',
          ),
          Figure(
            'arpdau',
            'ARPDAU',
            _ratio(revenueForArpdau, dauSum),
            FigureUnit.money,
            MetricType.derived,
            '(ad revenue + store revenue) / daily active users',
            note: 'gross store revenue',
          ),
        ]),
      );
      if (countries.isNotEmpty) {
        notes.add('Engagement covers every country: GA4 figures are not split by country here.');
      }
    }

    final allRevenue = (storeGross ?? 0) + (adRevenue ?? 0);
    if (storeGross != null || adRevenue != null) {
      sections.add(
        FigureSection('Totals', [
          Figure(
            'total_revenue',
            'Total revenue (gross)',
            allRevenue,
            FigureUnit.money,
            MetricType.derived,
            'store sales + ad revenue',
          ),
          Figure(
            'revenue_per_install',
            'Revenue per download',
            _ratio(allRevenue, downloads),
            FigureUnit.money,
            MetricType.estimated,
            'period revenue / period downloads',
            note: 'not tied to install date; see docs/METRICS.md',
          ),
        ]),
      );
    }

    if (unconverted + unconvertedAds > 0) {
      notes.add(
        '${unconverted + unconvertedAds} revenue row(s) have no $currency amount yet (no ECB rate for their currency, or '
        'not synced since report_currency changed) and are left out of money totals.',
      );
    }
    return PerformanceReport(
      app: app,
      from: from,
      to: to,
      countries: countries,
      currency: currency,
      sections: sections,
      notes: notes,
      generatedAt: now,
    );
  }

  Future<FigureSection> _funnel(Channel channel, Map<Channel, ({int? pageViews, int? downloads})> out) async {
    final m = db.storeMetrics;
    final query = db.selectOnly(m)
      ..addColumns([m.impressions.sum(), m.pageViews.sum(), m.downloads.sum(), m.installs.sum()])
      ..where(
        m.appId.equals(app.id) &
            m.channel.equalsValue(channel) &
            m.source.equals('') &
            m.day.isBetweenValues(from, to) &
            _inCountries(m.country),
      );
    final row = await query.getSingle();
    final impressions = row.read(m.impressions.sum());
    final pageViews = row.read(m.pageViews.sum());
    final downloads = row.read(m.downloads.sum());
    final installs = row.read(m.installs.sum());
    out[channel] = (pageViews: pageViews, downloads: downloads);
    final appStore = channel == Channel.appStore;
    final source = appStore ? 'App Store Connect analytics' : 'Google Play Console statistics';
    return FigureSection('${channel.label} funnel', [
      if (appStore)
        Figure('impressions', 'Impressions', impressions?.toDouble(), FigureUnit.count, MetricType.official, source),
      Figure(
        'page_views',
        appStore ? 'Product page views' : 'Store listing visitors',
        pageViews?.toDouble(),
        FigureUnit.count,
        MetricType.official,
        source,
      ),
      Figure(
        'downloads',
        appStore ? 'First-time downloads' : 'Store listing acquisitions',
        downloads?.toDouble(),
        FigureUnit.count,
        MetricType.official,
        source,
      ),
      Figure(
        'conversion',
        'Conversion rate',
        _ratio(downloads, pageViews),
        FigureUnit.percent,
        MetricType.derived,
        'downloads / page views',
      ),
      if (!appStore)
        Figure(
          'installs',
          'Installs (all sources)',
          installs?.toDouble(),
          FigureUnit.count,
          MetricType.official,
          source,
        ),
    ]);
  }

  Future<List<RevenueRow>> _revenueRows() => (db.select(
    db.revenues,
  )..where((r) => r.appId.equals(app.id) & r.day.isBetweenValues(from, to) & _inCountries(r.country))).get();

  Future<List<AdRevenueRow>> _adRows() => (db.select(
    db.adRevenues,
  )..where((r) => r.appId.equals(app.id) & r.day.isBetweenValues(from, to) & _inCountries(r.country))).get();

  Future<List<SubscriptionMetricRow>> _subscriptionRows() => (db.select(
    db.subscriptionMetrics,
  )..where((r) => r.appId.equals(app.id) & r.day.isBetweenValues(from, to) & _inCountries(r.country))).get();

  Future<FigureSection> _subscriptions(
    List<SubscriptionMetricRow> rows,
    List<RevenueRow> sales,
    double? Function(Iterable<int?>) money,
    MetricType proceedsType,
  ) async {
    double? sum(int? Function(SubscriptionMetricRow) f) {
      final values = rows.map(f).whereType<int>().toList();
      return values.isEmpty ? null : values.fold<int>(0, (a, b) => a + b).toDouble();
    }

    // Active counts are snapshots: take the first and last day with data.
    final days = rows.where((r) => r.activePaid != null).map((r) => r.day).toSet().toList()..sort();
    double? activeOn(String? day) =>
        day == null ? null : rows.where((r) => r.day == day).fold<int>(0, (a, r) => a + (r.activePaid ?? 0)).toDouble();
    final activeStart = activeOn(days.firstOrNull);
    final activeEnd = activeOn(days.lastOrNull);
    final newTrials = sum((r) => r.newTrial);
    final converted = sum((r) => r.trialConverted);
    const source = 'App Store Connect subscription reports, Google Play subscription reports';
    return FigureSection('Subscriptions', [
      Figure(
        'new_subscriptions',
        'New subscriptions',
        sum((r) => r.newPaid),
        FigureUnit.count,
        MetricType.official,
        source,
      ),
      Figure(
        'new_trials',
        'New trials',
        newTrials,
        FigureUnit.count,
        MetricType.official,
        'App Store Connect subscription events',
      ),
      Figure(
        'trial_conversion',
        'Trial conversion',
        _ratio(converted, newTrials),
        FigureUnit.percent,
        MetricType.estimated,
        'trials converted / trials started, same period',
        note: 'trial endings are not reported; see docs/METRICS.md',
      ),
      Figure(
        'active_subscriptions',
        'Active subscriptions (last day)',
        activeEnd,
        FigureUnit.count,
        MetricType.official,
        source,
      ),
      Figure(
        'churn',
        'Churn',
        _ratio(sum((r) => r.cancelled), activeStart),
        FigureUnit.percent,
        MetricType.derived,
        'cancelled in period / active at start',
      ),
      Figure(
        'subscription_revenue',
        'Subscription revenue (gross)',
        money(sales.map((r) => r.grossConvertedMicros)),
        FigureUnit.money,
        MetricType.official,
        'store sales reports',
      ),
      Figure(
        'subscription_net',
        'Subscription revenue (net)',
        money(sales.map((r) => r.proceedsConvertedMicros)),
        FigureUnit.money,
        proceedsType,
        'store sales reports',
      ),
    ]);
  }
}

// ----------------------------------------------------------------- render

String formatFigure(Figure f, String currency) {
  final v = f.value;
  if (v == null) return '-';
  final text = switch (f.unit) {
    FigureUnit.count => _group(v.round()),
    FigureUnit.money => '$currency ${_money(v)}',
    FigureUnit.percent => '${(v * 100).toStringAsFixed(1)}%',
    FigureUnit.ratio => v.toStringAsFixed(2),
  };
  return f.type == MetricType.estimated ? '~$text' : text;
}

String _group(int n) {
  final s = n.abs().toString();
  final out = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
    out.write(s[i]);
  }
  return '$out';
}

String _money(double v) {
  final cents = (v * 100).round();
  return '${_group(cents ~/ 100)}.${(cents.abs() % 100).toString().padLeft(2, '0')}';
}

String renderPerformanceReport(PerformanceReport report, ReportFormat format) => switch (format) {
  ReportFormat.json => const JsonEncoder.withIndent('  ').convert(report.toJson()),
  ReportFormat.csv => _csv(report),
  ReportFormat.html => _html(report),
  ReportFormat.terminal => _terminal(report),
};

String _scope(PerformanceReport r) =>
    '${r.from} to ${r.to} · ${r.countries.isEmpty ? 'all countries' : r.countries.map((c) => c.toUpperCase()).join(', ')} · ${r.currency}';

String _terminal(PerformanceReport r) {
  final out = StringBuffer()
    ..writeln('${r.app.name} (${r.app.model.name}) · ${_scope(r)}')
    ..writeln();
  for (final s in r.sections) {
    out.writeln(s.title);
    final width = s.figures.map((f) => f.label.length).fold(0, (a, b) => a > b ? a : b);
    final values = [for (final f in s.figures) formatFigure(f, r.currency)];
    final valueWidth = values.map((v) => v.length).fold(0, (a, b) => a > b ? a : b);
    for (var i = 0; i < s.figures.length; i++) {
      final f = s.figures[i];
      out.writeln(
        '  ${f.label.padRight(width)}  ${values[i].padLeft(valueWidth)}  ${f.type.name}: ${f.source}'
        '${f.note == null ? '' : ' (${f.note})'}',
      );
    }
    out.writeln();
  }
  out.writeln('~ marks estimated values. "-" means no data for the period: run kestrel sync.');
  for (final n in r.notes) {
    out.writeln('Note: $n');
  }
  return out.toString();
}

String _csv(PerformanceReport r) {
  final out = StringBuffer('section,key,label,value,unit,currency,type,source,note\r\n');
  for (final s in r.sections) {
    for (final f in s.figures) {
      out.write(
        '${[s.title, f.key, f.label, f.value?.toString() ?? '', f.unit.name, f.unit == FigureUnit.money ? r.currency : '', f.type.name, f.source, f.note ?? ''].map(csvCell).join(',')}\r\n',
      );
    }
  }
  return out.toString();
}

String _html(PerformanceReport r) {
  const e = HtmlEscape();
  final body = StringBuffer();
  for (final s in r.sections) {
    body.writeln('<h2>${e.convert(s.title)}</h2><table><tbody>');
    for (final f in s.figures) {
      body.writeln(
        '<tr><th scope="row">${e.convert(f.label)}</th>'
        '<td class="num${f.value == null ? ' muted' : ''}">${e.convert(formatFigure(f, r.currency))}</td>'
        '<td class="muted">${e.convert('${f.type.name}: ${f.source}${f.note == null ? '' : ' (${f.note})'}')}</td></tr>',
      );
    }
    body.writeln('</tbody></table>');
  }
  final notes = r.notes.map((n) => '<p class="muted">${e.convert(n)}</p>').join();
  final title = '${r.app.name}: performance';
  return '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${e.convert(title)}</title>
<style>
:root { color-scheme: light dark; --line: #8884; --muted: #888; }
body { font: 14px/1.5 system-ui, sans-serif; margin: 2rem; max-width: 900px; }
h1 { font-size: 1.4rem; margin: 0 0 .25rem; }
h2 { font-size: 1.05rem; margin: 1.5rem 0 .25rem; }
.muted { color: var(--muted); }
table { border-collapse: collapse; width: 100%; }
th, td { padding: .35rem .6rem; border-bottom: 1px solid var(--line); text-align: left; font-weight: normal; }
.num { text-align: right; font-variant-numeric: tabular-nums; white-space: nowrap; }
</style>
</head>
<body>
<h1>${e.convert(title)}</h1>
<p class="muted">${e.convert(_scope(r))} · Generated ${e.convert(r.generatedAt.toUtc().toIso8601String())} by Kestrel</p>
$body
<p class="muted">~ marks estimated values. "-" means no data for the period.</p>
$notes
</body>
</html>
''';
}
