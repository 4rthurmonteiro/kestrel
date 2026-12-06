import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../runner.dart';

/// Content suggestions from keyword and website data, and local drafts for
/// a person to write and publish. Kestrel never publishes.
class ContentCommand extends Command<int> {
  ContentCommand() {
    addSubcommand(_Suggest());
    addSubcommand(_Draft());
    addSubcommand(_List());
  }

  @override
  String get name => 'content';

  @override
  String get description =>
      'Suggest website content from your data and save drafts for you to review. Kestrel never publishes.';
}

abstract class _ContentSubcommand extends KestrelCommand {
  void addCountry() => argParser.addOption('country', help: 'Only this country, two letters.');

  String? country() {
    final value = (argResults!['country'] as String?)?.trim().toLowerCase();
    if (value != null && !RegExp(r'^[a-z]{2}$').hasMatch(value)) {
      throw UsageException('Invalid country "$value". Use two letters, like br.', usage);
    }
    return value;
  }

  /// `website.drafts_dir` from kestrel.yaml, relative to it, or --dir.
  String draftsDir(KestrelConfig? config) {
    final given = argResults!['dir'] as String?;
    final base = config == null ? context.workingDirectory : p.dirname(configPath);
    final dir = expandHome(
      given ?? config?.website?.draftsDir ?? WebsiteConfig.defaultDraftsDir,
      environment: context.environment,
    );
    return p.normalize(p.isAbsolute(dir) ? dir : p.join(given == null ? base : context.workingDirectory, dir));
  }

  void addDir() => argParser.addOption('dir', help: 'Drafts folder. Defaults to website.drafts_dir in kestrel.yaml.');
}

class _Suggest extends _ContentSubcommand {
  _Suggest() {
    addCountry();
    argParser
      ..addOption('limit', help: 'Most suggestions to show.', defaultsTo: '20')
      ..addOption('format', abbr: 'f', allowed: ReportFormat.values.map((f) => f.name), defaultsTo: 'terminal')
      ..addOption('output', abbr: 'o', help: 'Write to this file instead of the terminal.');
  }

  @override
  String get name => 'suggest';

  @override
  String get description =>
      'Pages to improve and posts to write, from Search Console content opportunities and Google keywords '
      'your website gets no impressions for. Reads saved data only.';

  @override
  Future<int> run() async {
    final args = argResults!;
    final limit = int.tryParse(args['limit'] as String);
    if (limit == null || limit < 1) throw UsageException('--limit must be a whole number, 1 or more.', usage);
    final config = await loadConfigIfPresent();
    final db = openDatabase(config);
    try {
      final suggestions = await ContentPlanner(db)
          .suggest(property: config?.website?.searchConsoleProperty, country: country(), limit: limit);
      final rendered = renderContentSuggestions(suggestions, ReportFormat.values.byName(args['format'] as String));
      final output = args['output'] as String?;
      if (output == null) {
        context.out.write(rendered);
      } else {
        final file = File(p.isAbsolute(output) ? output : p.join(context.workingDirectory, output));
        await file.parent.create(recursive: true);
        await file.writeAsString(rendered);
        context.out.writeln('Wrote ${suggestions.length} suggestion(s) to ${file.path}');
      }
      return ExitCode.ok;
    } finally {
      await db.close();
    }
  }
}

class _Draft extends _ContentSubcommand {
  _Draft() {
    addCountry();
    addDir();
    argParser.addFlag('force', negatable: false, help: 'Replace a draft that already exists.');
  }

  @override
  String get name => 'draft';

  @override
  String get description =>
      'Save a Markdown draft for a keyword: the data behind it, title ideas, an outline from related searches '
      'and a checklist. You write, check and publish it; Kestrel never publishes.';

  @override
  String get invocation => 'kestrel content draft <keyword> [--country br]';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.isEmpty) throw UsageException('Give the keyword to write about.', usage);
    final keyword = args.rest.join(' ').trim();
    final countryCode = country();
    final config = await loadConfigIfPresent();
    final property = config?.website?.searchConsoleProperty;
    final db = openDatabase(config);
    final String markdown;
    final ContentSuggestion suggestion;
    try {
      final planner = ContentPlanner(db);
      final all = await planner.suggest(property: property, country: countryCode, limit: 1000);
      suggestion =
          all.where((s) => s.keyword.toLowerCase() == keyword.toLowerCase()).firstOrNull ??
          ContentSuggestion(
            kind: ContentKind.newPost,
            keyword: keyword,
            country: countryCode,
            score: 0,
            reason: 'You asked for this post; Kestrel has no data that suggests it yet.',
            source: 'none',
          );
      final related = await planner.related(keyword, property: property, country: countryCode);
      markdown = buildContentDraft(suggestion, related: related, now: context.clock());
    } finally {
      await db.close();
    }

    final file = File(draftPath(draftsDir(config), keyword, countryCode));
    if (await file.exists() && !(args['force'] as bool)) {
      throw CommandFailure('${file.path} already exists. It may hold your edits; use --force to replace it.');
    }
    await file.parent.create(recursive: true);
    await file.writeAsString(markdown);
    context.out
      ..writeln('Saved a draft for review: ${file.path}')
      ..writeln(
        suggestion.score == 0
            ? 'No data behind this keyword yet; the outline uses related searches only.'
            : 'Why: ${suggestion.reason}',
      )
      ..writeln('Kestrel never publishes. Write it, check it and publish it yourself.');
    return ExitCode.ok;
  }
}

class _List extends _ContentSubcommand {
  _List() {
    addDir();
  }

  @override
  String get name => 'list';

  @override
  String get description => 'List the drafts in the drafts folder, with their status.';

  @override
  Future<int> run() async {
    final dir = Directory(draftsDir(await loadConfigIfPresent()));
    final files = await dir.exists()
        ? (await dir.list().where((e) => e is File && e.path.endsWith('.md')).cast<File>().toList())
        : <File>[];
    files.sort((a, b) => a.path.compareTo(b.path));
    if (files.isEmpty) {
      context.out.writeln('No drafts in ${dir.path}. Make one with "kestrel content draft <keyword>".');
      return ExitCode.ok;
    }
    for (final f in files) {
      final front = readFrontMatter(await f.readAsString());
      context.out.writeln(
        '${(front['status'] ?? '?').padRight(8)} ${p.basename(f.path)}  '
        '${front['keyword'] ?? ''}${front['generated'] == null ? '' : ', ${front['generated']}'}',
      );
    }
    context.out.writeln('${files.length} draft(s) in ${dir.path}');
    return ExitCode.ok;
  }
}
