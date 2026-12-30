import 'dart:io';

import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

import 'content_draft.dart';

/// Words that do not change what a search is about, in English and
/// Portuguese, without accents.
const _fillers = {
  'a', 'o', 'e', 'as', 'os', 'um', 'uma', 'de', 'do', 'da', 'dos', 'das', 'em', 'no', 'na', 'nos', 'nas', //
  'para', 'pra', 'pro', 'por', 'pelo', 'pela', 'com', 'que', 'se', 'ao', 'tem', 'ter', 'sao', 'ser', //
  'como', 'qual', 'quais', 'quando', 'quanto', 'quanta', 'quantos', 'quantas', 'onde', 'porque', //
  'the', 'an', 'of', 'to', 'in', 'on', 'for', 'with', 'by', 'at', 'and', 'or', 'is', 'are', 'be', 'it', //
  'does', 'can', 'you', 'i', 'my', 'your', 'how', 'what', 'why', 'when', 'where', 'which', 'many', 'much',
};

/// The words that say what [keyword] is about: no accents, no filler words,
/// and simple plurals folded, so "quantos decibéis" and "decibel" match.
Set<String> topicWords(String keyword) => {
  for (final word in slugify(keyword, maxLength: null).split('-'))
    if (word.isNotEmpty && !_fillers.contains(word)) _singular(word),
};

String _singular(String word) {
  if (word.length <= 3) return word;
  if (word.endsWith('eis')) return '${word.substring(0, word.length - 3)}el';
  if (word.endsWith('s') && !word.endsWith('ss')) return word.substring(0, word.length - 1);
  return word;
}

/// Whether one page would answer both keywords. True when they are about the
/// same words, when one narrows the other and they share two words or more,
/// or when they share at least 60% of their words. See docs/METRICS.md,
/// section 7.
bool sameTopic(String a, String b) {
  final x = topicWords(a);
  final y = topicWords(b);
  if (x.isEmpty || y.isEmpty) return slugify(a) == slugify(b);
  final shared = x.intersection(y).length;
  if (shared == x.length && shared == y.length) return true;
  final smaller = x.length < y.length ? x.length : y.length;
  return shared >= 2 && (shared == smaller || shared / x.union(y).length >= 0.6);
}

/// A post or draft that already exists, as Markdown with front matter.
@immutable
class ExistingPost {
  const ExistingPost({required this.path, required this.keyword});

  final String path;

  /// The `keyword` of its front matter, or its title, or its file name.
  final String keyword;
}

/// Every Markdown post in [directories], subfolders left out. A folder that
/// does not exist throws, since skipping it would suggest repeated posts.
Future<List<ExistingPost>> readExistingPosts(List<String> directories) async {
  final posts = <ExistingPost>[];
  for (final directory in directories) {
    final files = [
      await for (final e in Directory(directory).list())
        if (e is File && e.path.endsWith('.md')) e,
    ]..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final front = readFrontMatter(await file.readAsString());
      final named = [front['keyword'], front['title']].nonNulls.where((v) => v.isNotEmpty).firstOrNull;
      posts.add(
        ExistingPost(path: file.path, keyword: named ?? p.basenameWithoutExtension(file.path).replaceAll('-', ' ')),
      );
    }
  }
  return posts;
}
