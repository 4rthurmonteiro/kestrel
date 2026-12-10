import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

/// Where an app's store visitors and buyers are, by language and by
/// country, to show which languages deserve a localized store listing.
class CountrySection extends StatefulWidget {
  const CountrySection({super.key, required this.breakdown});

  final CountryBreakdown breakdown;

  @override
  State<CountrySection> createState() => _CountrySectionState();
}

class _CountrySectionState extends State<CountrySection> {
  static const _limit = 15;

  bool _allCountries = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final b = widget.breakdown;
    final total = b.pageViews;
    final languages = b.languages;
    final countries = _allCountries ? b.countries : b.countries.take(_limit).toList();
    String share(int pageViews) => total == 0 ? '–' : _percent(pageViews / total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Where visitors are', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          [
            'Every country in the period, both stores together. Impressions are App Store only.',
            if (b.unknown case final u? when u.pageViews > 0)
              'Google Play groups countries with few visitors as "Other": '
                  '${u.pageViews} page views (${share(u.pageViews)}) have no country.',
          ].join(' '),
          style: muted,
        ),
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
            rows: [
              for (final l in languages)
                ([l.language, l.countries.map((c) => c.toUpperCase()).join(', ')], l.total, share(l.total.pageViews)),
            ],
          ),
          const SizedBox(height: 16),
          Text('By country', style: theme.textTheme.titleSmall),
          _table(
            key: const Key('country-table'),
            first: const ['Country', 'Language'],
            rows: [
              for (final c in countries)
                (
                  c.isUnknown ? ['Other (Google Play)', '–'] : ['${c.name} (${c.code.toUpperCase()})', c.language],
                  c,
                  share(c.pageViews),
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
    required List<(List<String>, CountryRow, String)> rows,
  }) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      key: key,
      columnSpacing: 28,
      columns: [
        for (final label in first) DataColumn(label: Text(label)),
        for (final label in const ['Impressions', 'Page views', 'Share', 'Downloads', 'Conversion', 'Units sold'])
          DataColumn(numeric: true, label: Text(label)),
      ],
      rows: [
        for (final (labels, r, share) in rows)
          DataRow(
            cells: [
              for (final l in labels) DataCell(Text(l)),
              DataCell(Text('${r.impressions}')),
              DataCell(Text('${r.pageViews}')),
              DataCell(Text(share)),
              DataCell(Text('${r.downloads}')),
              DataCell(Text(r.conversion == null ? '–' : _percent(r.conversion!))),
              DataCell(Text('${r.units}')),
            ],
          ),
      ],
    ),
  );

  static String _percent(double ratio) => '${(ratio * 100).toStringAsFixed(1)}%';
}
