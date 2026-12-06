import 'package:kestrel_core/kestrel_core.dart';

/// Filter on relevance. [unset] matches keywords with no relevance set.
enum RelevanceFilter {
  any('Any relevance'),
  core('Core'),
  related('Related'),
  irrelevant('Irrelevant'),
  unset('Not set');

  const RelevanceFilter(this.label);

  final String label;

  bool matches(Relevance? relevance) => switch (this) {
    any => true,
    unset => relevance == null,
    core => relevance == Relevance.core,
    related => relevance == Relevance.related,
    irrelevant => relevance == Relevance.irrelevant,
  };
}

enum KeywordColumn {
  keyword('Keyword'),
  country('Country'),
  channel('Channel'),
  popularity('Popularity', numeric: true),
  difficulty('Difficulty', numeric: true),
  opportunity('Opportunity', numeric: true),
  relevance('Relevance'),
  position('Position', numeric: true);

  const KeywordColumn(this.label, {this.numeric = false});

  final String label;
  final bool numeric;
}

class KeywordFilter {
  const KeywordFilter({this.country, this.channel, this.relevance = RelevanceFilter.any, this.query = ''});

  final String? country;
  final Channel? channel;
  final RelevanceFilter relevance;
  final String query;

  KeywordFilter copyWith({
    String? Function()? country,
    Channel? Function()? channel,
    RelevanceFilter? relevance,
    String? query,
  }) => KeywordFilter(
    country: country == null ? this.country : country(),
    channel: channel == null ? this.channel : channel(),
    relevance: relevance ?? this.relevance,
    query: query ?? this.query,
  );

  bool matches(KeywordOverview row) =>
      (country == null || row.country == country) &&
      (channel == null || row.channel == channel) &&
      relevance.matches(row.relevance) &&
      (query.trim().isEmpty || row.keyword.contains(normalizeKeyword(query)));
}

/// Filters then sorts. Missing values always sort last, in both directions,
/// so "not measured" never looks like the best or worst value.
List<KeywordOverview> filterAndSort(
  Iterable<KeywordOverview> rows,
  KeywordFilter filter,
  KeywordColumn column, {
  required bool ascending,
}) {
  Comparable<Object>? key(KeywordOverview r) => switch (column) {
    KeywordColumn.keyword => r.keyword,
    KeywordColumn.country => r.country,
    KeywordColumn.channel => r.channel.index,
    KeywordColumn.popularity => r.popularity,
    KeywordColumn.difficulty => r.difficulty,
    KeywordColumn.opportunity => r.opportunity,
    KeywordColumn.relevance => r.relevance?.index,
    // Tracked but not ranked sorts after every ranked position.
    KeywordColumn.position => r.position ?? (r.isTracked ? 1000 : null),
  } as Comparable<Object>?;

  final result = rows.where(filter.matches).toList();
  result.sort((a, b) {
    final ka = key(a);
    final kb = key(b);
    if (ka == null || kb == null) {
      if (ka == null && kb == null) return a.keyword.compareTo(b.keyword);
      return ka == null ? 1 : -1;
    }
    final c = ascending ? ka.compareTo(kb) : kb.compareTo(ka);
    return c != 0 ? c : a.keyword.compareTo(b.keyword);
  });
  return result;
}

/// How a position reads in the table.
String positionLabel(KeywordOverview row) {
  if (row.position != null) return '${row.position}';
  if (row.isTracked) return row.searchedDepth == null ? 'Not ranked' : '>${row.searchedDepth}';
  return '';
}
