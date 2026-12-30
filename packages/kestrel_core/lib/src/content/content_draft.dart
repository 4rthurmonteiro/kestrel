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
/// dashes, at most [maxLength] characters.
String slugify(String keyword, {int? maxLength = 60}) {
  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ç': 'c', 'ñ': 'n',
  };
  final plain = keyword.toLowerCase().split('').map((c) => accents[c] ?? c).join();
  final slug = plain.replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  final cut = maxLength == null || slug.length <= maxLength
      ? slug
      : slug.substring(0, maxLength).replaceAll(RegExp(r'-+$'), '');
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
  if (suggestion.trend case final trend?) {
    out
      ..writeln('Google Trends: ${trend.summary} (last 13 weeks against the 13 before).')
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

final _placeholder = RegExp('%([a-z_]+)%');

/// A draft in the website's own format: [template] with its placeholders
/// filled in. In front matter values, text placeholders become quoted YAML
/// strings; in its comments and in the body they are plain text.
///
/// | Placeholder | Value |
/// |---|---|
/// | `%keyword%`, `%title%` | the keyword, as searched and as a sentence |
/// | `%slug%`, `%country%`, `%date%`, `%score%` | plain values |
/// | `%reason%`, `%source%`, `%trend%` | the data behind the suggestion |
/// | `%related%`, `%questions%` | related searches, one per line, as `- ...` and `### ...?` |
///
/// Throws a [FormatException] for a placeholder Kestrel does not know.
String fillDraftTemplate(
  String template,
  ContentSuggestion suggestion, {
  List<String> related = const [],
  required DateTime now,
}) {
  String sentence(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
  final questions = related.where(isQuestion);
  final text = {
    'keyword': suggestion.keyword,
    'title': '${sentence(suggestion.keyword)}${isQuestion(suggestion.keyword) ? '?' : ''}',
    'reason': suggestion.reason,
    'source': suggestion.source,
    'trend': suggestion.trend?.summary ?? 'not checked',
  };
  final plain = {
    'slug': slugify(suggestion.keyword),
    'country': suggestion.country ?? 'all',
    'date': now.toIso8601String().substring(0, 10),
    'score': '${suggestion.score}',
  };
  final blocks = {
    'related': [for (final r in related.where((r) => !isQuestion(r))) '- $r'].join('\n'),
    'questions': [for (final q in questions) '### ${sentence(q)}?\n'].join('\n'),
  };

  final lines = template.replaceAll('\r\n', '\n').split('\n');
  final end = lines.first.trim() == '---' ? lines.indexWhere((l) => l.trim() == '---', 1) : -1;
  return [
    for (final (i, line) in lines.indexed)
      line.replaceAllMapped(_placeholder, (match) {
        final name = match[1]!;
        final inFrontMatter = i < end;
        if (plain[name] case final value?) return value;
        if (text[name] case final value?) {
          return inFrontMatter && !line.trimLeft().startsWith('#') ? _yaml(value) : value;
        }
        if (blocks[name] case final value? when !inFrontMatter) return value;
        throw FormatException('unknown placeholder ${match[0]} on line ${i + 1}');
      }),
  ].join('\n');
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
    } else if (value.length >= 2 && value.startsWith("'") && value.endsWith("'")) {
      value = value.substring(1, value.length - 1).replaceAll("''", "'");
    }
    fields[line.substring(0, i).trim()] = value;
  }
  return fields;
}
