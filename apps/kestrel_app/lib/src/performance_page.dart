import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_model.dart';
import 'country_section.dart';
import 'daily_chart.dart';
import 'reply_dialog.dart';
import 'reviews_section.dart';
import 'sync_button.dart';

/// App performance for one app, period and country, read from data saved by
/// `kestrel sync`. Paid and free apps get different figures and charts.
class PerformancePage extends StatefulWidget {
  const PerformancePage({super.key, required this.model, this.reportCurrency, this.now});

  final AppModel model;

  KestrelDatabase get db => model.db;

  /// Overrides the currency the last sync converted to.
  final String? reportCurrency;

  /// Today, for tests.
  final DateTime? now;

  @override
  State<PerformancePage> createState() => _PerformancePageState();
}

/// The quick periods offered next to the custom range.
const periodPresets = [7, 30, 90];

class _PerformancePageState extends State<PerformancePage> {
  List<AppRow> _apps = const [];
  String? _appId;
  late DateTimeRange _range;
  int? _preset = 30;
  String? _country;
  List<String> _countries = const [];
  String _currency = 'USD';

  PerformanceReport? _report;
  CampaignReport? _campaigns;
  List<DailySeries> _series = const [];
  List<ReviewRow> _reviews = const [];
  CountryBreakdown? _breakdown;
  bool _loading = true;
  Object? _error;

  DateTime get _yesterday {
    final now = widget.now ?? DateTime.now();
    return DateTime(now.year, now.month, now.day - 1);
  }

  @override
  void initState() {
    super.initState();
    _revision = widget.model.revision;
    widget.model.addListener(_onModel);
    _range = _presetRange(30);
    _load();
  }

  DateTimeRange _presetRange(int days) => DateTimeRange(
    start: _yesterday.subtract(Duration(days: days - 1)),
    end: _yesterday,
  );

  late int _revision;

  @override
  void dispose() {
    widget.model.removeListener(_onModel);
    super.dispose();
  }

  void _onModel() {
    if (widget.model.revision == _revision) return;
    _revision = widget.model.revision;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final db = widget.db;
      final apps = await db.storedApps();
      final appId = apps.any((a) => a.id == _appId) ? _appId : apps.firstOrNull?.id;
      final currency = widget.reportCurrency ?? await db.storedReportCurrency() ?? 'USD';
      PerformanceReport? report;
      CampaignReport? campaigns;
      var series = const <DailySeries>[];
      var reviews = const <ReviewRow>[];
      var countries = const <String>[];
      CountryBreakdown? breakdown;
      if (appId != null) {
        final app = db.appConfigOf(apps.firstWhere((a) => a.id == appId));
        countries = await db.performanceCountries(appId);
        final from = dayKey(_range.start);
        final to = dayKey(_range.end);
        final scope = _country == null || !countries.contains(_country) ? const <String>{} : {_country!};
        report = await PerformanceReport.build(
          db,
          app,
          from: from,
          to: to,
          reportCurrency: currency,
          countries: scope,
          now: widget.now,
        );
        series = await db.dailySeries(app, from: from, to: to, reportCurrency: currency, countries: scope);
        reviews = await db.reviewsOf(appId);
        breakdown = await CountryBreakdown.build(db, appId, from: from, to: to);
        campaigns = await CampaignReport.build(db, app, from: from, to: to, reportCurrency: currency, now: widget.now);
      }
      if (!mounted) return;
      setState(() {
        _apps = apps;
        _appId = appId;
        _currency = currency;
        _countries = countries;
        if (!countries.contains(_country)) _country = null;
        _report = report;
        _campaigns = campaigns;
        _series = series;
        _reviews = reviews;
        _breakdown = breakdown;
        _error = null;
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: _yesterday,
      initialDateRange: _range,
    );
    if (picked == null) return;
    setState(() {
      _range = picked;
      _preset = null;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance'),
        actions: [
          SyncButton(model: widget.model),
          const SizedBox(width: 8),
          IconButton(tooltip: 'Reload', icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading && _report == null && _apps.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _Message('Could not read the database: $_error');
    if (_apps.isEmpty) {
      return const _Message('No apps yet. Add one on the Settings page.');
    }
    final report = _report;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: _filters(context)),
        const Divider(height: 1),
        Expanded(
          child: report == null
              ? const SizedBox()
              : ListView(
                  key: const Key('performance-list'),
                  padding: const EdgeInsets.all(16),
                  children: _content(context, report),
                ),
        ),
      ],
    );
  }

  Widget _filters(BuildContext context) {
    final label = '${dayKey(_range.start)} to ${dayKey(_range.end)}';
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DropdownMenu<String>(
          key: const Key('app'),
          requestFocusOnTap: false,
          label: const Text('App'),
          initialSelection: _appId,
          dropdownMenuEntries: [for (final a in _apps) DropdownMenuEntry(value: a.id, label: a.name)],
          onSelected: (id) {
            setState(() => _appId = id);
            _load();
          },
        ),
        SegmentedButton<int?>(
          key: const Key('period'),
          segments: [
            for (final d in periodPresets) ButtonSegment(value: d, label: Text('$d days')),
            ButtonSegment(
              value: null,
              label: Text(_preset == null ? label : 'Custom'),
              icon: const Icon(Icons.date_range),
            ),
          ],
          selected: {_preset},
          showSelectedIcon: false,
          onSelectionChanged: (s) {
            final days = s.single;
            if (days == null) {
              _pickRange();
              return;
            }
            setState(() {
              _preset = days;
              _range = _presetRange(days);
            });
            _load();
          },
        ),
        DropdownMenu<String?>(
          key: const Key('country'),
          requestFocusOnTap: false,
          label: const Text('Country'),
          initialSelection: _country,
          dropdownMenuEntries: [
            const DropdownMenuEntry(value: null, label: 'All countries'),
            for (final c in _countries) DropdownMenuEntry(value: c, label: c == 'zz' ? 'Unknown' : c.toUpperCase()),
          ],
          onSelected: (c) {
            setState(() => _country = c);
            _load();
          },
        ),
      ],
    );
  }

  List<Widget> _content(BuildContext context, PerformanceReport report) {
    final theme = Theme.of(context);
    final paid = report.app.model == BusinessModel.paid;
    final hasData = report.sections.any((s) => s.figures.any((f) => f.value != null));
    final chartKeys = paid
        ? const ['downloads', 'store_revenue']
        : const ['dau', 'ad_revenue', 'store_revenue', 'downloads'];
    final charts = [
      for (final k in chartKeys) ..._series.where((s) => s.key == k && (!s.isEmpty || k == chartKeys.first)),
    ];
    return [
      Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(report.app.name, style: theme.textTheme.titleLarge),
          Chip(label: Text(paid ? 'Paid app' : 'Free app')),
          Text(
            '${report.from} to ${report.to} · ${report.countries.isEmpty ? 'all countries' : report.countries.join(', ').toUpperCase()} · '
            'money in ${report.currency}',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        '~ and "Estimated" mark values Kestrel estimates. Hover a figure for its source.',
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      if (!hasData) ...[
        const SizedBox(height: 24),
        Text(
          'No performance data for this period. Connect your stores on the Settings page, then press Sync.',
          style: theme.textTheme.bodyLarge,
        ),
      ],
      const SizedBox(height: 16),
      if (charts.isNotEmpty)
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900 ? 2 : 1;
            final width = (constraints.maxWidth - 16 * (columns - 1)) / columns;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [for (final s in charts) SizedBox(width: width, child: _chartCard(context, s))],
            );
          },
        ),
      for (final section in report.sections) ...[const SizedBox(height: 20), _section(context, section, report)],
      if (_breakdown case final b?) ...[
        const SizedBox(height: 20),
        CountrySection(key: ValueKey((report.app.id, report.from, report.to)), breakdown: b),
      ],
      const SizedBox(height: 20),
      ReviewsSection(
        // Another app or period starts with the short list again.
        key: ValueKey((report.app.id, report.from, report.to, _country)),
        reviews: [
          for (final r in _reviews)
            if (_inPeriod(r.day, report) && (_country == null || r.country == _country)) r,
        ],
        everything: _reviews,
        onReply: (r) => showDialog<bool>(
          context: context,
          builder: (_) =>
              ReplyDialog(model: widget.model, app: widget.model.config.appById(r.appId) ?? report.app, review: r),
        ),
        onIssue: (r) {
          final url = ReviewIssues.newIssueUrl(widget.model.config.appById(r.appId) ?? report.app, r);
          if (url == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Add the GitHub repository of ${report.app.name} in Settings to open issues.')),
            );
          } else {
            widget.model.openUrl(url);
          }
        },
      ),
      if (_campaigns case final c? when c.campaigns.isNotEmpty) ...[
        const SizedBox(height: 20),
        CampaignTable(report: c),
      ],
      if (report.notes.isNotEmpty) ...[
        const SizedBox(height: 20),
        for (final n in report.notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(n, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
      ],
    ];
  }

  /// Periods end yesterday, the last day with sales, but today's reviews
  /// count too.
  bool _inPeriod(String day, PerformanceReport report) =>
      day.compareTo(report.from) >= 0 && (report.to == dayKey(_yesterday) || day.compareTo(report.to) <= 0);

  Widget _chartCard(BuildContext context, DailySeries s) {
    final theme = Theme.of(context);
    String format(double v) =>
        s.money ? _compact(v, decimals: v.abs() < 10 && v != v.roundToDouble() ? 2 : 0) : _compact(v);
    return Card.filled(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.money ? '${s.label} · $_currency' : s.label, style: theme.textTheme.titleSmall),
            Text(s.source, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            DailyChart(series: s, from: dayKey(_range.start), to: dayKey(_range.end), format: format),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, FigureSection section, PerformanceReport report) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(section.title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [for (final f in section.figures) FigureTile(figure: f, currency: report.currency)],
        ),
      ],
    );
  }
}

/// A number with its label, type and source. Estimated values carry a
/// visible tag, not only a color.
class FigureTile extends StatelessWidget {
  const FigureTile({super.key, required this.figure, required this.currency});

  final Figure figure;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = figure;
    final estimated = f.type == MetricType.estimated && f.value != null;
    final muted = theme.colorScheme.onSurfaceVariant;
    return Tooltip(
      message: ['Source: ${f.source}', 'Type: ${f.type.name}', if (f.note != null) f.note!].join('\n'),
      child: SizedBox(
        width: 200,
        child: Card.outlined(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f.label,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // The empty texts keep every tile the same height: a value that
                // is scaled down or a one-line source takes as much room.
                Row(
                  children: [
                    Text('', style: theme.textTheme.headlineSmall),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(formatFigure(f, currency), style: theme.textTheme.headlineSmall, maxLines: 1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectionContainer.disabled(child: Text('\n', style: theme.textTheme.labelSmall)),
                    if (estimated)
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          border: Border.all(color: theme.colorScheme.tertiary),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Estimated',
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.tertiary),
                        ),
                      )
                    else if (f.type == MetricType.derived)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text('Derived', style: theme.textTheme.labelSmall?.copyWith(color: muted)),
                      ),
                    Expanded(
                      child: Text(
                        f.source,
                        style: theme.textTheme.labelSmall?.copyWith(color: muted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _compact(double v, {int decimals = 0}) {
  final a = v.abs();
  if (a >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}M';
  if (a >= 1e4) return '${(v / 1e3).toStringAsFixed(1)}k';
  return v.toStringAsFixed(decimals);
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
    ),
  );
}

/// Results per campaign for the period. Campaigns are not split by country.
class CampaignTable extends StatelessWidget {
  const CampaignTable({super.key, required this.report});

  final CampaignReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final columns = report.campaigns.first.figures;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Campaigns', style: theme.textTheme.titleMedium),
        Text('Every country. * found in store data but not made with "kestrel campaign link".', style: muted),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            key: const Key('campaigns'),
            columnSpacing: 28,
            headingRowHeight: 64,
            columns: [
              const DataColumn(label: Text('Campaign')),
              for (final f in columns)
                DataColumn(
                  numeric: true,
                  label: Tooltip(
                    message: '${f.type.name}: ${f.source}${f.note == null ? '' : '\n${f.note}'}',
                    child: Text(
                      _stacked(f.type == MetricType.estimated ? '${f.label} (est.)' : f.label),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
            ],
            rows: [
              for (final c in report.campaigns)
                DataRow(
                  cells: [
                    DataCell(Text(c.campaign == null ? '${c.name} *' : c.name)),
                    for (final f in columns) DataCell(Text(formatFigure(c[f.key]!, report.currency))),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "App Store page views" to "App Store" over "page views", for narrow
/// table headers.
String _stacked(String label) {
  for (final store in const ['App Store ', 'Google Play ']) {
    if (label.startsWith(store)) return '${store.trim()}\n${label.substring(store.length)}';
  }
  return label;
}
