import '../config/config.dart';
import '../model.dart';

/// A relevance guess for [keyword] and [app]. Kestrel suggests, you decide:
/// the guess is only shown, never stored, and it never says irrelevant, so
/// no keyword is hidden without your say.
///
/// - core: the keyword contains every word of one of the app's seeds.
/// - related: it shares a word of three or more letters with the seeds or
///   the app name.
/// - null: no guess.
Relevance? suggestRelevance(String keyword, AppConfig app) {
  final words = _words(keyword).toSet();
  for (final seed in app.seeds) {
    final seedWords = _words(seed);
    if (seedWords.isNotEmpty && seedWords.every(words.contains)) return Relevance.core;
  }
  final known = {...app.seeds.expand(_words), ..._words(app.name)}.where((w) => w.length >= 3);
  if (known.any(words.contains)) return Relevance.related;
  return null;
}

List<String> _words(String text) =>
    text.toLowerCase().split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)).where((w) => w.isNotEmpty).toList();
