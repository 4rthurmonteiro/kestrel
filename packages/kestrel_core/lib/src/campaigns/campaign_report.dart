import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../config/config.dart';
import '../model.dart';
import '../performance/performance_report.dart';
import '../reports/keyword_report.dart' show ReportFormat, csvCell;
import '../storage/database.dart';
import 'campaigns.dart';

/// One campaign's results over a period.
@immutable
class CampaignResult {
  const CampaignResult({required this.name, required this.figures, this.campaign});

  final String name;

  /// The saved campaign, or null for a campaign only seen in reports.
  final CampaignRow? campaign;
  final List<Figure> figures;

  Figure? operator [](String key) => figures.where((f) => f.key == key).firstOrNull;

  Map<String, Object?> toJson() => {
    'name': name,
    'saved': campaign != null,
    if (campaign != null) ...{
      'source': campaign!.source,
      'medium': campaign!.medium,
      'app_store_url': campaign!.appStoreUrl,
      'google_play_url': campaign!.googlePlayUrl,
    },
    'figures': [for (final f in figures) f.toJson()],
  };
}

/// Page views, downloads, conversion and revenue per campaign of one app.
/// See docs/METRICS.md, section 5.
@immutable
class CampaignReport {
  const CampaignReport({
    required this.app,
    required this.from,
    required this.to,
    required this.currency,
    required this.campaigns,
    required this.notes,
    required this.generatedAt,
  });

  final AppConfig app;
  final String from;
  final String to;
  final String currency;
  final List<CampaignResult> campaigns;
  final List<String> notes;
  final DateTime generatedAt;

  CampaignResult? operator [](String name) => campaigns.where((c) => c.name == name).firstOrNull;

  Map<String, Object?> toJson() => {
    'app': app.id,
    'from': from,
    'to': to,
    'currency': currency,
    'generated_at': generatedAt.toUtc().toIso8601String(),
    'campaigns': [for (final c in campaigns) c.toJson()],
    'notes': notes,
  };

  static const appStoreSource = 'App Store Connect detailed analytics';
  static const ga4Source = 'Google Analytics (Firebase), first-user campaign on Android';

  static Future<CampaignReport> build(
    KestrelDatabase db,
    AppConfig app, {
    required String from,
    required String to,
    required String reportCurrency,
    DateTime? now,
  }) async {
    final saved = {for (final c in await db.storedCampaigns(appId: app.id)) c.name: c};
    final rows = await (db.select(
      db.campaignResults,
    )..where((r) => r.appId.equals(app.id) & r.day.isBetweenValues(from, to))).get();
    final notes = <String>[];

    // Average App Store revenue per first-time download in the period, to
    // estimate what App Store campaigns earned: Apple does not report
    // revenue per campaign.
    final m = db.storeMetrics;
    final downloads =
        await (db.selectOnly(m)
              ..addColumns([m.downloads.sum()])
              ..where(
                m.appId.equals(app.id) &
                    m.channel.equalsValue(Channel.appStore) &
                    m.source.equals('') &
                    m.day.isBetweenValues(from, to),
              ))
            .map((r) => r.read(m.downloads.sum()))
            .getSingle();
    final r = db.revenues;
    final gross =
        await (db.selectOnly(r)
              ..addColumns([r.grossConvertedMicros.sum()])
              ..where(
                r.appId.equals(app.id) &
                    r.channel.equalsValue(Channel.appStore) &
                    r.day.isBetweenValues(from, to) &
                    r.reportCurrency.equals(reportCurrency),
              ))
            .map((row) => row.read(r.grossConvertedMicros.sum()))
            .getSingle();
    final revenuePerDownload = downloads == null || downloads == 0 || gross == null ? null : gross / 1e6 / downloads;

    var unconverted = 0;
    final results = <CampaignResult>[];
    for (final name in {...saved.keys, ...rows.map((r) => r.campaign)}) {
      List<CampaignResultRow> of(Channel c) => rows.where((r) => r.campaign == name && r.channel == c).toList();
      double? sum(List<CampaignResultRow> list, int? Function(CampaignResultRow) f) {
        final values = list.map(f).whereType<int>().toList();
        return values.isEmpty ? null : values.fold<int>(0, (a, b) => a + b).toDouble();
      }

      final apple = of(Channel.appStore);
      final play = of(Channel.googlePlay);
      final pageViews = sum(apple, (r) => r.pageViews);
      final appleDownloads = sum(apple, (r) => r.downloads);
      final appleRevenue = appleDownloads == null || revenuePerDownload == null
          ? null
          : appleDownloads * revenuePerDownload;
      unconverted += play.where((r) => r.revenueMicros != null && r.reportCurrency != reportCurrency).length;
      final converted = play.where((r) => r.reportCurrency == reportCurrency).toList();
      final playRevenue = sum(converted, (r) => r.revenueConvertedMicros);
      final playMoney = playRevenue == null ? null : playRevenue / 1e6;
      final total = appleRevenue == null && playMoney == null ? null : (appleRevenue ?? 0) + (playMoney ?? 0);

      results.add(
        CampaignResult(
          name: name,
          campaign: saved[name],
          figures: [
            if (app.onAppStore) ...[
              Figure(
                'page_views',
                'App Store page views',
                pageViews,
                FigureUnit.count,
                MetricType.official,
                appStoreSource,
              ),
              Figure(
                'downloads',
                'App Store downloads',
                appleDownloads,
                FigureUnit.count,
                MetricType.official,
                appStoreSource,
              ),
              Figure(
                'conversion',
                'App Store conversion',
                pageViews == null || pageViews == 0 || appleDownloads == null ? null : appleDownloads / pageViews,
                FigureUnit.percent,
                MetricType.derived,
                'downloads / page views',
              ),
              Figure(
                'app_store_revenue',
                'App Store revenue',
                appleRevenue,
                FigureUnit.money,
                MetricType.estimated,
                'campaign downloads × App Store revenue per download in the period',
                note: 'Apple does not report revenue per campaign',
              ),
            ],
            if (app.onGooglePlay) ...[
              Figure(
                'first_opens',
                'Google Play first opens',
                sum(play, (r) => r.downloads),
                FigureUnit.count,
                MetricType.official,
                ga4Source,
              ),
              Figure(
                'google_play_revenue',
                'Google Play revenue',
                playMoney,
                FigureUnit.money,
                MetricType.official,
                '$ga4Source, total revenue of the users it brought',
              ),
            ],
            Figure(
              'total_revenue',
              'Total revenue',
              total,
              FigureUnit.money,
              appleRevenue != null ? MetricType.estimated : MetricType.derived,
              'App Store + Google Play revenue',
            ),
          ],
        ),
      );
    }
    double score(CampaignResult c) => (c['downloads']?.value ?? 0) + (c['first_opens']?.value ?? 0);
    results.sort((a, b) {
      final byDownloads = score(b).compareTo(score(a));
      return byDownloads != 0 ? byDownloads : a.name.compareTo(b.name);
    });

    if (results.any((c) => c.campaign == null)) {
      notes.add('Campaigns marked * were found in store data but not made with "kestrel campaign link".');
    }
    if (unconverted > 0) {
      notes.add('$unconverted Google Play row(s) have no $reportCurrency amount yet and are left out of revenue.');
    }
    if (app.onAppStore) {
      notes.add(
        'App Store figures come from detailed reports, which leave out rows under Apple\'s privacy thresholds, '
        'so small campaigns can read lower than they are.',
      );
    }
    return CampaignReport(
      app: app,
      from: from,
      to: to,
      currency: reportCurrency,
      campaigns: results,
      notes: notes,
      generatedAt: now ?? DateTime.now(),
    );
  }
}

String renderCampaignReport(CampaignReport report, ReportFormat format) => switch (format) {
  ReportFormat.json => const JsonEncoder.withIndent('  ').convert(report.toJson()),
  ReportFormat.csv => _csv(report),
  ReportFormat.html => _html(report),
  ReportFormat.terminal => _terminal(report),
};

List<String> _columns(CampaignReport r) => [
  for (final f in r.campaigns.firstOrNull?.figures ?? const <Figure>[]) f.key,
];

String _label(CampaignReport r, String key) => r.campaigns.first[key]!.label;

String _terminal(CampaignReport r) {
  final out = StringBuffer()
    ..writeln('${r.app.name}: campaigns, ${r.from} to ${r.to}, money in ${r.currency}')
    ..writeln();
  if (r.campaigns.isEmpty) {
    out.writeln('No campaigns yet. Make one with "kestrel campaign link ${r.app.id} <name>".');
    return out.toString();
  }
  final keys = _columns(r);
  final rows = [
    ['Campaign', for (final k in keys) _label(r, k)],
    for (final c in r.campaigns)
      ['${c.name}${c.campaign == null ? ' *' : ''}', for (final k in keys) formatFigure(c[k]!, r.currency)],
  ];
  final widths = [
    for (var i = 0; i < rows.first.length; i++) rows.map((row) => row[i].length).reduce((a, b) => a > b ? a : b),
  ];
  for (final row in rows) {
    out.writeln(
      [for (var i = 0; i < row.length; i++) i == 0 ? row[i].padRight(widths[i]) : row[i].padLeft(widths[i])].join('  '),
    );
  }
  out
    ..writeln()
    ..writeln('Sources:');
  for (final f in r.campaigns.first.figures) {
    out.writeln('  ${f.label}: ${f.type.name}, ${f.source}${f.note == null ? '' : ' (${f.note})'}');
  }
  out.writeln('~ marks estimated values. "-" means no data for the period: run kestrel sync.');
  for (final n in r.notes) {
    out.writeln(n);
  }
  return out.toString();
}

String _csv(CampaignReport r) {
  final out = StringBuffer('campaign,saved,key,label,value,unit,currency,type,source,note\r\n');
  for (final c in r.campaigns) {
    for (final f in c.figures) {
      out.write(
        '${[c.name, c.campaign != null ? 'yes' : 'no', f.key, f.label, f.value?.toString() ?? '', f.unit.name, f.unit == FigureUnit.money ? r.currency : '', f.type.name, f.source, f.note ?? ''].map(csvCell).join(',')}\r\n',
      );
    }
  }
  return out.toString();
}

String _html(CampaignReport r) {
  const e = HtmlEscape();
  final keys = r.campaigns.isEmpty ? const <String>[] : _columns(r);
  final head = [
    'Campaign',
    for (final k in keys) _label(r, k),
  ].map((h) => '<th scope="col">${e.convert(h)}</th>').join();
  final body = StringBuffer();
  for (final c in r.campaigns) {
    body.write('<tr><th scope="row">${e.convert(c.name)}${c.campaign == null ? ' *' : ''}</th>');
    for (final k in keys) {
      final f = c[k]!;
      body.write(
        '<td class="num${f.value == null ? ' muted' : ''}" title="${e.convert('${f.type.name}: ${f.source}')}">'
        '${e.convert(formatFigure(f, r.currency))}</td>',
      );
    }
    body.writeln('</tr>');
  }
  final sources = r.campaigns.isEmpty
      ? ''
      : '<ul class="muted">${[for (final f in r.campaigns.first.figures) '<li>${e.convert('${f.label}: ${f.type.name}, ${f.source}${f.note == null ? '' : ' (${f.note})'}')}</li>'].join()}</ul>';
  final notes = r.notes.map((n) => '<p class="muted">${e.convert(n)}</p>').join();
  final title = '${r.app.name}: campaigns';
  return '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${e.convert(title)}</title>
<style>
:root { color-scheme: light dark; --line: #8884; --muted: #888; }
body { font: 14px/1.5 system-ui, sans-serif; margin: 2rem; }
h1 { font-size: 1.4rem; margin: 0 0 .25rem; }
.muted { color: var(--muted); }
table { border-collapse: collapse; }
th, td { padding: .35rem .6rem; border-bottom: 1px solid var(--line); text-align: left; font-weight: normal; }
thead th { font-weight: 600; }
.num { text-align: right; font-variant-numeric: tabular-nums; white-space: nowrap; }
</style>
</head>
<body>
<h1>${e.convert(title)}</h1>
<p class="muted">${e.convert('${r.from} to ${r.to} · money in ${r.currency}')} · Generated ${e.convert(r.generatedAt.toUtc().toIso8601String())} by Kestrel</p>
${r.campaigns.isEmpty ? '<p>No campaigns yet.</p>' : '<table><thead><tr>$head</tr></thead><tbody>\n$body</tbody></table>'}
$sources
<p class="muted">~ marks estimated values. "-" means no data for the period.</p>
$notes
</body>
</html>
''';
}
