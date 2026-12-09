import 'package:kestrel_core/kestrel_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_model.dart';
import 'keyword_table_model.dart';
import 'ranking_chart.dart';
import 'research_dialog.dart';

/// Keyword research and ranking history, read from the Kestrel database.
class KeywordsPage extends StatefulWidget {
  const KeywordsPage({super.key, required this.model});

  final AppModel model;

  KestrelDatabase get db => model.db;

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

  late int _revision;

  @override
  void initState() {
    super.initState();
    _revision = widget.model.revision;
    widget.model.addListener(_onModel);
    _load();
  }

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

  /// The selected app in the config. Null when it was removed from there.
  AppConfig? get _app => _appId == null ? null : widget.model.config.appById(_appId!);

  void _research(AppConfig app) => showDialog<void>(
    context: context,
    builder: (_) => ResearchDialog(model: widget.model, app: app),
  );

  Future<void> _trackSelected(AppConfig app, String keyword) async {
    try {
      await widget.model.updateConfig(
        (c) => c.copyWith(
          apps: [
            for (final a in c.apps)
              a.id == app.id && !a.track.contains(keyword) ? a.copyWith(track: [...a.track, keyword]) : a,
          ],
        ),
      );
    } on Object catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(describeError(e))));
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final apps = await widget.db.storedApps();
      // Apps removed from the config stay for their history, but come last.
      final config = widget.model.config;
      final first = apps.where((a) => config.appById(a.id) != null).firstOrNull ?? apps.firstOrNull;
      final appId = _appId ?? first?.id;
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
          ListenableBuilder(listenable: widget.model, builder: (context, _) => _actions()),
          IconButton(tooltip: 'Copy table', icon: const Icon(Icons.copy), onPressed: _rows.isEmpty ? null : _copyTable),
          IconButton(tooltip: 'Reload', icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _body(context),
    );
  }

  List<KeywordOverview> get _visible => filterAndSort(_rows, _filter, _sortColumn, ascending: _ascending);

  /// Copies the rows shown, separated by tabs so spreadsheets paste them
  /// into columns.
  Future<void> _copyTable() async {
    final rows = _visible;
    final text = [
      [for (final c in KeywordColumn.values) c.label],
      for (final r in rows) _cells(r),
    ].map((cells) => cells.join('\t')).join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    final count = rows.length == 1 ? '1 keyword' : '${rows.length} keywords';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Copied $count')));
  }

  /// The text of each column of [r].
  static List<String> _cells(KeywordOverview r) => [
    r.keyword,
    r.country.toUpperCase(),
    r.channel.label,
    _metric(r.popularity, r.popularityType),
    r.difficulty?.toString() ?? '',
    r.opportunity?.toString() ?? '',
    r.relevance?.name ?? '',
    positionLabel(r),
  ];

  Widget _body(BuildContext context) {
    if (_loading && _rows.isEmpty && _apps.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _Message('Could not read the database: $_error');
    if (_rows.isEmpty && _apps.isEmpty) {
      return const _Message('No keywords yet. Add your app on the Settings page, then press Research.');
    }
    final visible = _visible;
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
                  // Leaves the room to the table until there is something to show.
                  SizedBox(height: _selected == null ? 72 : 380, child: details),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _actions() {
    final app = _app;
    final idle = widget.model.job == null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: app != null && app.track.isEmpty ? 'This app has no tracked keywords yet' : '',
          child: TextButton.icon(
            onPressed: app != null && app.track.isNotEmpty && idle ? () => widget.model.track(app) : null,
            icon: const Icon(Icons.leaderboard_outlined),
            label: const Text('Update rankings'),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: app != null && idle ? () => _research(app) : null,
          icon: const Icon(Icons.travel_explore),
          label: const Text('Research'),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  /// Why [row] has no ranking history, and a way to start one.
  Widget _noHistory(KeywordOverview row) {
    final app = _app;
    if (app == null || !row.channel.isStore) return const _Message('Rankings are tracked on your apps\' stores only.');
    if (app.track.contains(row.keyword)) {
      return const _Message('No rankings for this keyword yet. Press "Update rankings", once a day for a history.');
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const _Message('This keyword is not tracked.'),
        FilledButton.tonal(onPressed: () => _trackSelected(app, row.keyword), child: const Text('Track this keyword')),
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
    if (_rows.isEmpty) return const _Message('No keywords yet. Press Research to find some.');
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
                  cells: [for (final text in _cells(r)) DataCell(Text(text))],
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
                ? _noHistory(row)
                : _showTable
                ? _historyTable()
                : _history.every((p) => p.position == null)
                ? _neverRanked(row, appName)
                : RankingChart(key: ValueKey(row.keywordId), points: _history),
          ),
        ],
      ),
    );
  }

  /// Shown in place of a chart that would have no line.
  Widget _neverRanked(KeywordOverview row, String appName) {
    final last = _history.last;
    final results = last.searchedDepth == null ? 'results' : 'top ${last.searchedDepth} results';
    return _Message(
      '$appName is not in the $results for "${row.keyword}" yet.\n\n'
      'Last checked on ${last.day}. The chart appears once it ranks.',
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
