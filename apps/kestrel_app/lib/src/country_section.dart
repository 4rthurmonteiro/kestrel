import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

/// Where an app's store visitors and buyers are, by language and by
/// country, and in which store: which languages deserve a localized store
/// listing, and where each store's experiments are worth running.
class CountrySection extends StatefulWidget {
  const CountrySection({super.key, required this.breakdown});

  /// Every store.
  final CountryBreakdown breakdown;

  @override
  State<CountrySection> createState() => _CountrySectionState();
}

class _CountrySectionState extends State<CountrySection> {
  static const _limit = 15;
  static const _stores = [Channel.appStore, Channel.googlePlay];

  bool _allCountries = false;

  /// Null for every store.
  Channel? _store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final everything = widget.breakdown;
    final stores = [
      for (final s in _stores)
        if (everything.stores.contains(s)) s,
    ];
    final store = stores.contains(_store) ? _store : null;
    final b = everything.forStore(store);
    final total = b.pageViews;
    final countries = _allCountries ? b.countries : b.countries.take(_limit).toList();
    String share(int pageViews) => total == 0 ? '–' : _percent(pageViews / total);
    // Side by side when both stores show, so a country's store stands out.
    final split = store == null && stores.length > 1;
    final columns = [
      if (split)
        for (final s in stores) '${s.label}\npage views',
      if (store != Channel.googlePlay) 'Impressions',
      'Page views',
      'Share',
      'Downloads',
      'Conversion',
      'Units sold',
    ];
    List<String> figures(CountryRow r) => [
      if (split)
        for (final s in stores)
          r.storeShare(s) == null ? '–' : '${r.pageViewsByStore[s] ?? 0} (${_percent(r.storeShare(s)!, digits: 0)})',
      if (store != Channel.googlePlay) '${r.impressions}',
      '${r.pageViews}',
      share(r.pageViews),
      '${r.downloads}',
      r.conversion == null ? '–' : _percent(r.conversion!),
      '${r.units}',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Where visitors are', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          [
            switch (store) {
              null when split =>
                'Every country in the period. Each store\'s column is its part of the country\'s page views. '
                    'Impressions are App Store only.',
              null => 'Every country in the period.',
              final s => 'Every country in the period, ${s.label} only.',
            },
            if (b.unknown case final u? when u.pageViews > 0)
              'Google Play groups countries with few visitors as "Other": '
                  '${u.pageViews} page views (${share(u.pageViews)}) have no country.',
          ].join(' '),
          style: muted,
        ),
        if (stores.length > 1) ...[
          const SizedBox(height: 8),
          SegmentedButton<Channel?>(
            key: const Key('country-store'),
            showSelectedIcon: false,
            segments: [
              const ButtonSegment(value: null, label: Text('All stores')),
              for (final s in stores) ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {store},
            onSelectionChanged: (selection) => setState(() => _store = selection.single),
          ),
        ],
        if (b.countries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'No store traffic or sales by country in this period. Press Sync to look for them.',
              style: muted,
            ),
          )
        else ...[
          const SizedBox(height: 12),
          Text('By language', style: theme.textTheme.titleSmall),
          _table(
            key: const Key('language-table'),
            first: const ['Language', 'Countries'],
            columns: columns,
            rows: [
              for (final l in b.languages)
                ([l.language, l.countries.map((c) => c.toUpperCase()).join(', ')], figures(l.total)),
            ],
          ),
          const SizedBox(height: 16),
          Text('By country', style: theme.textTheme.titleSmall),
          _table(
            key: const Key('country-table'),
            first: const ['Country', 'Language'],
            columns: columns,
            rows: [
              for (final c in countries)
                (
                  c.isUnknown ? ['Other (Google Play)', '–'] : ['${c.name} (${c.code.toUpperCase()})', c.language],
                  figures(c),
                ),
            ],
          ),
          if (!_allCountries && b.countries.length > _limit)
            TextButton(
              onPressed: () => setState(() => _allCountries = true),
              child: Text('Show all ${b.countries.length} countries'),
            ),
        ],
      ],
    );
  }

  Widget _table({
    required Key key,
    required List<String> first,
    required List<String> columns,
    required List<(List<String>, List<String>)> rows,
  }) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      key: key,
      columnSpacing: 28,
      headingRowHeight: 64,
      columns: [
        for (final label in first) DataColumn(label: Text(label)),
        for (final label in columns) DataColumn(numeric: true, label: Text(label, textAlign: TextAlign.right)),
      ],
      rows: [
        for (final (labels, figures) in rows)
          DataRow(
            cells: [
              for (final text in [...labels, ...figures]) DataCell(Text(text)),
            ],
          ),
      ],
    ),
  );

  static String _percent(double ratio, {int digits = 1}) => '${(ratio * 100).toStringAsFixed(digits)}%';
}
