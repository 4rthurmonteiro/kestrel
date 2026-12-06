import 'package:path/path.dart' as p;

import '../version.dart';
import '../website/search_console_report.dart';
import 'content_suggestions.dart';

/// Words that start a question, in English and Portuguese.
const _questionStarts = {
  'how', 'what', 'why', 'when', 'where', 'which', 'who', 'can', 'is', 'are', 'does', 'do', 'should', //
  'como', 'qual', 'quais', 'quando', 'onde', 'porque', 'quem', 'pode', 'vale',
};

/// A file name for [keyword]: lowercase ASCII letters and digits joined by
/// dashes, at most 60 characters.
String slugify(String keyword) {
  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ç': 'c', 'ñ': 'n',
  };
  final plain = keyword.toLowerCase().split('').map((c) => accents[c] ?? c).join();
  final slug = plain.replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  final cut = slug.length <= 60 ? slug : slug.substring(0, 60).replaceAll(RegExp(r'-+$'), '');
  return cut.isEmpty ? 'draft' : cut;
}

String _titleCase(String s) =>
    s.split(' ').where((w) => w.isNotEmpty).map((w) => '${w[0].toUpperCase()}${w.substring(1)}').join(' ');

String _yaml(String s) => '"${s.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';

bool isQuestion(String query) => _questionStarts.contains(query.trim().toLowerCase().split(RegExp(r'\s+')).first);

/// A Markdown draft for a person to finish: front matter that marks it as
/// a draft needing review, the data behind it, title ideas, an outline from
/// related searches and a checklist. Kestrel writes no prose for it and
/// never publishes it.
String buildContentDraft(ContentSuggestion suggestion, {List<String> related = const [], required DateTime now}) {
  final keyword = suggestion.keyword;
  final title = _titleCase(keyword);
  final questions = related.where(isQuestion).toList();
  final sections = related.where((r) => !isQuestion(r)).toList();
  final q = suggestion.search;
  final out = StringBuffer()
    ..writeln('---')
    ..writeln('title: ${_yaml(title)}')
    ..writeln('status: draft')
    ..writeln('review: required')
    ..writeln('keyword: ${_yaml(keyword)}')
    ..writeln('country: ${suggestion.country ?? 'all'}')
    ..writeln('kind: ${suggestion.kind.key}')
    ..writeln('score: ${suggestion.score}');
  if (suggestion.page != null) out.writeln('page: ${_yaml(suggestion.page!)}');
  out
    ..writeln('generated: ${now.toIso8601String().substring(0, 10)}')
    ..writeln('generated_by: kestrel $kestrelVersion')
    ..writeln('---')
    ..writeln()
    ..writeln(
      '<!-- Draft made by Kestrel for a person to write, check and publish. '
      'Kestrel never publishes. Delete this comment when the post is ready. -->',
    )
    ..writeln()
    ..writeln('# $title')
    ..writeln()
    ..writeln('## Why this ${suggestion.kind == ContentKind.improvePage ? 'rewrite' : 'post'}')
    ..writeln()
    ..writeln(suggestion.reason)
    ..writeln();
  if (q != null) {
    out
      ..writeln('| Impressions | Clicks | CTR | Position | Page |')
      ..writeln('|---:|---:|---:|---:|---|')
      ..writeln(
        '| ${q.impressions} | ${q.clicks} | ${formatCtr(q.ctr)} | ${q.position.toStringAsFixed(1)} | ${q.topPage} |',
      )
      ..writeln();
  }
  out
    ..writeln('Source: ${suggestion.source}.')
    ..writeln()
    ..writeln('## Title ideas')
    ..writeln()
    ..writeln('- $title: a complete guide')
    ..writeln('- $title: what you need to know')
    ..writeln('- $title, explained step by step')
    ..writeln()
    ..writeln('Keep "$keyword" near the start of the title, under 60 characters.')
    ..writeln()
    ..writeln('## Meta description')
    ..writeln()
    ..writeln('TODO: 140 to 160 characters that answer the search "$keyword" and give a reason to click.')
    ..writeln()
    ..writeln('## Outline')
    ..writeln()
    ..writeln('TODO: open with the answer to "$keyword" in two or three sentences.')
    ..writeln();
  if (sections.isEmpty) {
    out
      ..writeln('### TODO: first section')
      ..writeln();
  }
  for (final s in sections) {
    out
      ..writeln('### ${_titleCase(s)}')
      ..writeln()
      ..writeln('TODO: people also search "$s".')
      ..writeln();
  }
  if (questions.isNotEmpty) {
    out
      ..writeln('## Questions people search')
      ..writeln();
    for (final question in questions) {
      out
        ..writeln('### ${question[0].toUpperCase()}${question.substring(1)}?')
        ..writeln()
        ..writeln('TODO: answer.')
        ..writeln();
    }
  }
  out
    ..writeln('## Before publishing')
    ..writeln()
    ..writeln('- [ ] Written and checked by a person: facts, claims, prices, screenshots')
    ..writeln('- [ ] Title and meta description filled in')
    ..writeln('- [ ] Links to and from related pages${suggestion.page == null ? '' : ', including ${suggestion.page}'}')
    ..writeln('- [ ] `status: draft` changed by you, in your own publishing tool');
  return out.toString();
}

/// The path of the draft for [keyword] in [directory].
String draftPath(String directory, String keyword, String? country) =>
    p.join(directory, '${slugify(keyword)}${country == null ? '' : '-$country'}.md');

/// Front matter fields of a Markdown draft, as plain strings.
Map<String, String> readFrontMatter(String markdown) {
  final lines = markdown.split('\n');
  if (lines.isEmpty || lines.first.trim() != '---') return const {};
  final fields = <String, String>{};
  for (final line in lines.skip(1)) {
    if (line.trim() == '---') break;
    final i = line.indexOf(':');
    if (i <= 0) continue;
    var value = line.substring(i + 1).trim();
    if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
      value = value.substring(1, value.length - 1).replaceAll(r'\"', '"').replaceAll(r'\\', r'\');
    }
    fields[line.substring(0, i).trim()] = value;
  }
  return fields;
}
