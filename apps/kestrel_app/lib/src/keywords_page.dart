import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'keyword_table_model.dart';
import 'ranking_chart.dart';

/// Keyword research and ranking history, read from the Kestrel database.
class KeywordsPage extends StatefulWidget {
  const KeywordsPage({super.key, required this.db, this.databasePath});

  final KestrelDatabase db;
  final String? databasePath;

  @override
  State<KeywordsPage> createState() => _KeywordsPageState();
}

class _KeywordsPageState extends State<KeywordsPage> {
  List<AppRow> _apps = const [];
  String? _appId;
  List<KeywordOverview> _rows = const [];
  bool _loading = true;
  Object? _error;

  KeywordFilter _filter = const KeywordFilter();
  KeywordColumn _sortColumn = KeywordColumn.opportunity;
  bool _ascending = false;

  KeywordOverview? _selected;
  List<RankingPoint> _history = const [];
  bool _showTable = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final apps = await widget.db.storedApps();
      final appId = _appId ?? (apps.isEmpty ? null : apps.first.id);
      final rows = await widget.db.keywordOverview(appId: appId);
      final selected = _selected == null ? null : rows.where((r) => r.keywordId == _selected!.keywordId).firstOrNull;
      final history = selected == null || appId == null
          ? const <RankingPoint>[]
          : await widget.db.rankingHistory(appId, selected.keywordId);
      if (!mounted) return;
      setState(() {
        _apps = apps;
        _appId = appId;
        _rows = rows;
        _selected = selected;
        _history = history;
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

  Future<void> _select(KeywordOverview? row) async {
    final appId = _appId;
    final history = row == null || appId == null
        ? const <RankingPoint>[]
        : await widget.db.rankingHistory(appId, row.keywordId);
    if (!mounted) return;
    setState(() {
      _selected = row;
      _history = history;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keywords'),
        actions: [
          if (widget.databasePath != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(child: Text(widget.databasePath!, style: Theme.of(context).textTheme.bodySmall)),
            ),
          IconButton(tooltip: 'Reload', icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading && _rows.isEmpty && _apps.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _Message('Could not read the database: $_error');
    if (_rows.isEmpty && _apps.isEmpty) {
      return const _Message(
        'No keywords yet. Run "kestrel keywords research --app <id>" or "kestrel keywords track" in a terminal, '
        'then reload.',
      );
    }
    final visible = filterAndSort(_rows, _filter, _sortColumn, ascending: _ascending);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), child: _filters(context)),
        const Divider(height: 1),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final table = _table(context, visible);
              final details = _details(context);
              if (constraints.maxWidth >= 1100) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: table),
                    const VerticalDivider(width: 1),
                    SizedBox(width: 500, child: details),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: table),
                  const Divider(height: 1),
                  SizedBox(height: 380, child: details),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _filters(BuildContext context) {
    final countries = {for (final r in _rows) r.country}.toList()..sort();
    final channels = {for (final r in _rows) r.channel}.toList()..sort((a, b) => a.index.compareTo(b.index));
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _dropdown<String?>(
          key: const Key('app-filter'),
          value: _appId,
          items: {for (final a in _apps) a.id: a.name},
          onChanged: (v) {
            _appId = v;
            _selected = null;
            _load();
          },
        ),
        _dropdown<String?>(
          key: const Key('country-filter'),
          value: _filter.country,
          items: {null: 'All countries', for (final c in countries) c: c.toUpperCase()},
          onChanged: (v) => setState(() => _filter = _filter.copyWith(country: () => v)),
        ),
        _dropdown<Channel?>(
          key: const Key('channel-filter'),
          value: _filter.channel,
          items: {null: 'All channels', for (final c in channels) c: c.label},
          onChanged: (v) => setState(() => _filter = _filter.copyWith(channel: () => v)),
        ),
        _dropdown<RelevanceFilter>(
          key: const Key('relevance-filter'),
          value: _filter.relevance,
          items: {for (final r in RelevanceFilter.values) r: r.label},
          onChanged: (v) => setState(() => _filter = _filter.copyWith(relevance: v)),
        ),
        SizedBox(
          width: 220,
          child: TextField(
            key: const Key('search'),
            decoration: const InputDecoration(
              isDense: true,
              prefixIcon: Icon(Icons.search),
              hintText: 'Search keywords',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _filter = _filter.copyWith(query: v)),
          ),
        ),
      ],
    );
  }

  Widget _dropdown<T>({
    required Key key,
    required T value,
    required Map<T, String> items,
    required ValueChanged<T> onChanged,
  }) => DropdownButton<T>(
    key: key,
    value: items.containsKey(value) ? value : null,
    items: [for (final e in items.entries) DropdownMenuItem<T>(value: e.key, child: Text(e.value))],
    onChanged: (v) => onChanged(v as T),
  );

  Widget _table(BuildContext context, List<KeywordOverview> rows) {
    if (rows.isEmpty) return const _Message('No keywords match these filters.');
    final columns = KeywordColumn.values;
    return Scrollbar(
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            showCheckboxColumn: false,
            columnSpacing: 24,
            horizontalMargin: 16,
            dataRowMinHeight: 36,
            dataRowMaxHeight: 40,
            sortColumnIndex: columns.indexOf(_sortColumn),
            sortAscending: _ascending,
            columns: [
              for (final c in columns)
                DataColumn(
                  label: Text(c.label),
                  numeric: c.numeric,
                  onSort: (_, ascending) => setState(() {
                    // Text columns start A to Z, metrics start highest first,
                    // position starts at the top rank.
                    ascending = _sortColumn == c ? !_ascending : (!c.numeric || c == KeywordColumn.position);
                    _sortColumn = c;
                    _ascending = ascending;
                  }),
                ),
            ],
            rows: [
              for (final r in rows)
                DataRow(
                  key: ValueKey(r.keywordId),
                  selected: r.keywordId == _selected?.keywordId,
                  onSelectChanged: (_) => _select(r),
                  cells: [
                    DataCell(Text(r.keyword)),
                    DataCell(Text(r.country.toUpperCase())),
                    DataCell(Text(r.channel.label)),
                    DataCell(Text(_metric(r.popularity, r.popularityType))),
                    DataCell(Text(r.difficulty?.toString() ?? '')),
                    DataCell(Text(r.opportunity?.toString() ?? '')),
                    DataCell(Text(r.relevance?.name ?? '')),
                    DataCell(Text(positionLabel(r))),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Estimated values are marked, so they never pass for official numbers.
  static String _metric(int? value, MetricType? type) =>
      value == null ? '' : (type == MetricType.estimated ? '~$value' : '$value');

  Widget _details(BuildContext context) {
    final theme = Theme.of(context);
    final row = _selected;
    if (row == null) return const _Message('Select a keyword to see its ranking history.');
    final appName = _apps.where((a) => a.id == _appId).firstOrNull?.name ?? _appId ?? '';
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ranking for "${row.keyword}"', style: theme.textTheme.titleMedium),
                    Text(
                      '$appName, ${row.channel.label} ${row.country.toUpperCase()}. Position 1 is the top result.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, icon: Icon(Icons.show_chart), tooltip: 'Chart'),
                  ButtonSegment(value: true, icon: Icon(Icons.table_rows), tooltip: 'Table'),
                ],
                selected: {_showTable},
                onSelectionChanged: (s) => setState(() => _showTable = s.single),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _history.isEmpty
                ? const _Message(
                    'No rankings for this keyword yet. Add it under "track" in kestrel.yaml '
                    'and run "kestrel keywords track" daily.',
                  )
                : _showTable
                ? _historyTable()
                : RankingChart(key: ValueKey(row.keywordId), points: _history),
          ),
        ],
      ),
    );
  }

  Widget _historyTable() => SingleChildScrollView(
    child: DataTable(
      columns: const [
        DataColumn(label: Text('Day')),
        DataColumn(label: Text('Position'), numeric: true),
      ],
      rows: [
        for (final p in _history.reversed)
          DataRow(
            cells: [
              DataCell(Text(p.day)),
              DataCell(
                Text(p.position?.toString() ?? (p.searchedDepth == null ? 'Not ranked' : '>${p.searchedDepth}')),
              ),
            ],
          ),
      ],
    ),
  );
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
