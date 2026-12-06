import '../sources/source.dart';

/// Turns seed keywords into a list of candidate keywords using autocomplete.
///
/// For each seed it asks for suggestions for the seed itself and for the
/// seed followed by a space. With [alphabet], it also asks for the seed
/// followed by each letter, which finds many more long-tail keywords at the
/// cost of 26 extra requests per seed.
class KeywordExpander {
  const KeywordExpander({this.alphabet = false, this.maxKeywords = 20});

  final bool alphabet;

  /// The most keywords returned per country and channel, seeds included.
  final int maxKeywords;

  static const _letters = 'abcdefghijklmnopqrstuvwxyz';

  /// Seeds come first, then suggestions in the order found, without
  /// duplicates.
  Future<List<String>> expand(AutocompleteSource source, List<String> seeds, String country) async {
    final result = <String>[];
    final seen = <String>{};
    void add(String keyword) {
      final k = normalizeKeyword(keyword);
      if (k.isNotEmpty && result.length < maxKeywords && seen.add(k)) result.add(k);
    }

    final normalizedSeeds = seeds.map(normalizeKeyword).where((s) => s.isNotEmpty).toList();
    normalizedSeeds.forEach(add);
    for (final seed in normalizedSeeds) {
      final prefixes = [
        '$seed ',
        if (alphabet)
          for (final l in _letters.split('')) '$seed $l',
      ];
      for (final s in await source.suggest(seed, country)) {
        add(s);
      }
      for (final prefix in prefixes) {
        if (result.length >= maxKeywords) return result;
        for (final s in await source.suggest(prefix, country)) {
          add(s);
        }
      }
    }
    return result;
  }
}
