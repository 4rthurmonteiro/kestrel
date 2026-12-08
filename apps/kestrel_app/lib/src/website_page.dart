import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_model.dart';
import 'sync_button.dart';

/// The website's Google Search Console queries, read from data saved by
/// `kestrel sync`, with content opportunities marked.
class WebsitePage extends StatefulWidget {
  const WebsitePage({super.key, required this.model});

  final AppModel model;

  KestrelDatabase get db => model.db;

  @override
  State<WebsitePage> createState() => _WebsitePageState();
}

/// Periods offered, in days, ending on the last day Search Console has.
const websitePeriods = [7, 28, 90];

/// Most rows the table shows. Reports from the CLI have every query.
const websiteRowLimit = 200;

class _WebsitePageState extends State<WebsitePage> {
  List<String> _properties = const [];
  String? _property;
  List<String> _countries = const [];
  String? _country;
  int _days = 28;
  bool _onlyOpportunities = false;
  SearchConsoleReport? _report;
  List<ContentSuggestion> _suggestions = const [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _revision = widget.model.revision;
    widget.model.addListener(_onModel);
    _load();
  }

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
      final properties = await SearchConsoleReport.properties(db);
      final property = properties.contains(_property) ? _property : properties.firstOrNull;
      var countries = const <String>[];
      SearchConsoleReport? report;
      var suggestions = const <ContentSuggestion>[];
      if (property != null) {
        countries = await SearchConsoleReport.countries(db, property);
        final country = countries.contains(_country) ? _country : null;
        report = await SearchConsoleReport.recent(db, property, country: country, days: _days);
        suggestions = await ContentPlanner(db).suggest(property: property, country: country, limit: 10);
      }
      if (!mounted) return;
      setState(() {
        _properties = properties;
        _property = property;
        _countries = countries;
        if (!countries.contains(_country)) _country = null;
        _report = report;
        _suggestions = suggestions;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Website'),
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
    if (_loading && _report == null && _properties.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _Message('Could not read the database: $_error');
    final report = _report;
    if (report == null) {
      return const _Message(
        'No website data yet. Set your website and connect Google Search Console on the Settings page, '
        'then press Sync.',
      );
    }
    final theme = Theme.of(context);
    final queries = _onlyOpportunities ? report.opportunities.toList() : report.queries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: _filters()),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            key: const Key('website-list'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '${report.property} · ${report.from} to ${report.to} · '
                '${report.country == null ? 'all countries' : report.country!.toUpperCase()}',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Tile('Impressions', '${report.impressions}'),
                  _Tile('Clicks', '${report.clicks}'),
                  _Tile('CTR', formatCtr(report.ctr)),
                  _Tile('Content opportunities', '${report.opportunities.length}', highlight: true),
                ],
              ),
              const SizedBox(height: 16),
              QueryTable(queries: queries.take(websiteRowLimit).toList()),
              if (queries.length > websiteRowLimit)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Showing $websiteRowLimit of ${queries.length} queries. '
                    '"kestrel website report -f csv" lists them all.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 24),
              Text('Content suggestions', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'From the last 28 days of Search Console data and Google keyword research. '
                'Save a draft to review with "kestrel content draft <keyword>". Kestrel never publishes.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              SuggestionList(suggestions: _suggestions),
              const SizedBox(height: 12),
              Text(
                '! content opportunity: at least ${report.minImpressions} impressions, and no clicks or a CTR under '
                'half the site CTR. Source: Google Search Console (official); position is averaged by impressions. '
                'Search Console data comes 2 to 3 days late.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filters() => Wrap(
    spacing: 16,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (_properties.length > 1)
        DropdownMenu<String>(
          key: const Key('property'),
          requestFocusOnTap: false,
          label: const Text('Property'),
          initialSelection: _property,
          dropdownMenuEntries: [for (final p in _properties) DropdownMenuEntry(value: p, label: p)],
          onSelected: (p) {
            setState(() => _property = p);
            _load();
          },
        ),
      SegmentedButton<int>(
        key: const Key('website-period'),
        segments: [for (final d in websitePeriods) ButtonSegment(value: d, label: Text('$d days'))],
        selected: {_days},
        showSelectedIcon: false,
        onSelectionChanged: (s) {
          setState(() => _days = s.single);
          _load();
        },
      ),
      DropdownMenu<String?>(
        key: const Key('website-country'),
        requestFocusOnTap: false,
        label: const Text('Country'),
        initialSelection: _country,
        dropdownMenuEntries: [
          const DropdownMenuEntry(value: null, label: 'All countries'),
          for (final c in _countries) DropdownMenuEntry(value: c, label: c.toUpperCase()),
        ],
        onSelected: (c) {
          setState(() => _country = c);
          _load();
        },
      ),
      FilterChip(
        key: const Key('only-opportunities'),
        label: const Text('Only content opportunities'),
        selected: _onlyOpportunities,
        onSelected: (v) => setState(() => _onlyOpportunities = v),
      ),
    ],
  );
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(color: highlight ? theme.colorScheme.tertiary : null),
            ),
          ],
        ),
      ),
    );
  }
}

/// Search Console queries, most impressions first.
class QueryTable extends StatelessWidget {
  const QueryTable({super.key, required this.queries});

  final List<QueryPerformance> queries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (queries.isEmpty) return Text('No queries to show.', style: theme.textTheme.bodyLarge);
    final mark = theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.tertiary, fontWeight: FontWeight.w700);
    DataCell num(String text) => DataCell(Align(alignment: Alignment.centerRight, child: Text(text)));
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        key: const Key('queries'),
        columnSpacing: 28,
        columns: const [
          DataColumn(label: Text('')),
          DataColumn(label: Text('Query')),
          DataColumn(label: Text('Impressions'), numeric: true),
          DataColumn(label: Text('Clicks'), numeric: true),
          DataColumn(label: Text('CTR'), numeric: true),
          DataColumn(label: Text('Position'), numeric: true),
          DataColumn(label: Text('Top page')),
        ],
        rows: [
          for (final q in queries)
            DataRow(
              cells: [
                DataCell(
                  q.contentOpportunity
                      ? Tooltip(
                          message: 'Content opportunity',
                          child: Text('!', style: mark),
                        )
                      : const SizedBox(),
                ),
                DataCell(Text(q.query)),
                num('${q.impressions}'),
                num('${q.clicks}'),
                num(formatCtr(q.ctr)),
                num(q.position.toStringAsFixed(1)),
                DataCell(Text(Uri.tryParse(q.topPage)?.path ?? q.topPage)),
              ],
            ),
        ],
      ),
    );
  }
}

/// Pages to improve and posts to write, best first.
class SuggestionList extends StatelessWidget {
  const SuggestionList({super.key, required this.suggestions});

  final List<ContentSuggestion> suggestions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (suggestions.isEmpty) {
      return Text('No content suggestions for this period.', style: theme.textTheme.bodyMedium);
    }
    return Column(
      key: const Key('suggestions'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in suggestions)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Tooltip(
              message: 'Score, 0 to 100',
              child: CircleAvatar(
                backgroundColor: theme.colorScheme.tertiaryContainer,
                foregroundColor: theme.colorScheme.onTertiaryContainer,
                child: Text('${s.score}'),
              ),
            ),
            title: Text('${s.kind.label}: ${s.keyword}${s.country == null ? '' : ' (${s.country!.toUpperCase()})'}'),
            subtitle: Text('${s.reason}\n${s.source}'),
            isThreeLine: true,
          ),
      ],
    );
  }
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
