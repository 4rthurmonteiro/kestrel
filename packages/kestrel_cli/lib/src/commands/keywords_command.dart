import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../runner.dart';
import 'track_command.dart';

class KeywordsCommand extends Command<int> {
  KeywordsCommand() {
    addSubcommand(ResearchCommand());
    addSubcommand(RelevanceCommand());
    addSubcommand(TrackCommand());
    addSubcommand(CalibrationCommand());
    addSubcommand(TrendsCommand());
  }

  @override
  String get name => 'keywords';

  @override
  String get description => 'Keyword research, relevance and rank tracking.';
}

const _channelNames = {'app-store': Channel.appStore, 'google-play': Channel.googlePlay, 'google': Channel.google};

class ResearchCommand extends KestrelCommand {
  ResearchCommand() {
    argParser
      ..addOption('app', abbr: 'a', help: 'Use this app\'s seeds and relevance, from kestrel.yaml.')
      ..addMultiOption(
        'country',
        help: 'Countries to research. Defaults to the countries in kestrel.yaml.',
        splitCommas: true,
      )
      ..addMultiOption(
        'channel',
        help: 'Channels to research.',
        allowed: _channelNames.keys,
        defaultsTo: _channelNames.keys,
        splitCommas: true,
      )
      ..addOption('limit', help: 'Most keywords per country and channel, seeds included.', defaultsTo: '20')
      ..addFlag(
        'alphabet',
        negatable: false,
        help: 'Also expand each seed with every letter (a to z). Finds more long-tail keywords, much slower.',
      )
      ..addOption('format', abbr: 'f', allowed: ReportFormat.values.map((f) => f.name), defaultsTo: 'terminal')
      ..addOption('output', abbr: 'o', help: 'Write the report to this file instead of the terminal.')
      ..addFlag(
        'official',
        defaultsTo: true,
        help:
            'Use official popularity when its credentials are set: Apple Ads on the App Store, Keyword Planner on '
            'Google. --no-official uses Kestrel\'s estimates only.',
      )
      ..addFlag('quiet', abbr: 'q', negatable: false, help: 'Do not show progress.');
  }

  @override
  String get name => 'research';

  @override
  String get description =>
      'Expand seed keywords and score popularity, difficulty and opportunity on the App Store, Google Play and Google. '
      'On Google, your website\'s Search Console queries that contain a seed join the list, with their clicks, '
      'impressions and content opportunities.';

  @override
  String get invocation => 'kestrel keywords research [seed ...] [--app <id>]';

  @override
  Future<int> run() async {
    final args = argResults!;
    final appId = args['app'] as String?;
    final countriesArg = (args['country'] as List<String>).map((c) => c.trim().toLowerCase()).toList();

    // Config is optional for a quick research with --country and seeds.
    final config = appId == null && countriesArg.isNotEmpty ? await loadConfigIfPresent() : await loadConfig();
    final app = appId == null ? null : requireApp(config!, appId);

    final seeds = args.rest.isNotEmpty ? args.rest : app?.seeds ?? const <String>[];
    if (seeds.isEmpty) {
      throw UsageException(
        app == null ? 'Give seed keywords or --app.' : 'App "${app.id}" has no seeds in kestrel.yaml.',
        usage,
      );
    }
    final countries = countriesArg.isNotEmpty ? countriesArg : config!.countries;
    for (final c in countries) {
      if (!RegExp(r'^[a-z]{2}$').hasMatch(c)) {
        throw UsageException('Invalid country "$c". Use two letters, like br.', usage);
      }
    }
    final limit = int.tryParse(args['limit'] as String);
    if (limit == null || limit < 1) throw UsageException('--limit must be a whole number, 1 or more.', usage);
    final channels = [for (final name in args['channel'] as List<String>) _channelNames[name]!];
    final format = ReportFormat.values.byName(args['format'] as String);
    final quiet = args['quiet'] as bool;

    final client = cachedClient();
    final db = openDatabase(config);
    try {
      final report =
          await KestrelJobs(
            db: db,
            client: client,
            credentials: credentials,
            home: kestrelHome(environment: context.environment),
            environment: context.environment,
          ).research(
            seeds: seeds,
            countries: countries,
            channels: channels,
            config: config,
            app: app,
            expander: KeywordExpander(alphabet: args['alphabet'] as bool, maxKeywords: limit),
            useOfficial: args['official'] as bool,
            onProgress: quiet ? null : (m) => context.err.writeln(m),
            onNote: quiet ? null : (n) => context.err.writeln('Official popularity, $n. Using Kestrel\'s estimate.'),
          );

      final rendered = renderKeywordReport(report, format);
      final output = args['output'] as String?;
      if (output == null) {
        context.out.write(rendered);
      } else {
        final file = File(p.isAbsolute(output) ? output : p.join(context.workingDirectory, output));
        await file.parent.create(recursive: true);
        await file.writeAsString(rendered);
        context.out.writeln('Wrote ${report.results.length} keywords to ${file.path}');
      }
      // Partial results are still useful, but a run where everything failed
      // is a failure.
      return report.results.isEmpty && report.errors.isNotEmpty ? ExitCode.failure : ExitCode.ok;
    } finally {
      await db.close();
      client.close();
    }
  }
}

class RelevanceCommand extends Command<int> {
  RelevanceCommand() {
    addSubcommand(_SetRelevance());
    addSubcommand(_ClearRelevance());
    addSubcommand(_ListRelevance());
  }

  @override
  String get name => 'relevance';

  @override
  String get description =>
      'Mark keywords as core, related or irrelevant for an app. Irrelevant keywords are hidden from research.';
}

abstract class _RelevanceSubcommand extends KestrelCommand {
  Future<int> withApp(Future<int> Function(KestrelDatabase db, AppConfig app) body) async {
    final rest = argResults!.rest;
    if (rest.isEmpty) throw UsageException('Give an app id.', usage);
    final config = await loadConfig();
    final app = requireApp(config, rest.first);
    final db = openDatabase(config);
    try {
      await db.syncApps(config.apps);
      return await body(db, app);
    } finally {
      await db.close();
    }
  }
}

class _SetRelevance extends _RelevanceSubcommand {
  @override
  String get name => 'set';

  @override
  String get description => 'Set the relevance of keywords. Quote keywords with spaces.';

  @override
  String get invocation => 'kestrel keywords relevance set <app> <core|related|irrelevant> <keyword> [...]';

  @override
  Future<int> run() => withApp((db, app) async {
    final rest = argResults!.rest;
    if (rest.length < 3) throw UsageException('Give a relevance and at least one keyword.', usage);
    final relevance = Relevance.values.asNameMap()[rest[1]];
    if (relevance == null) throw UsageException('Relevance must be core, related or irrelevant.', usage);
    for (final keyword in rest.skip(2)) {
      await db.setRelevance(app.id, keyword, relevance);
      context.out.writeln('${normalizeKeyword(keyword)}: ${relevance.name}');
    }
    return ExitCode.ok;
  });
}

class _ClearRelevance extends _RelevanceSubcommand {
  @override
  String get name => 'clear';

  @override
  String get description => 'Forget the relevance of keywords.';

  @override
  String get invocation => 'kestrel keywords relevance clear <app> <keyword> [...]';

  @override
  Future<int> run() => withApp((db, app) async {
    final keywords = argResults!.rest.skip(1);
    if (keywords.isEmpty) throw UsageException('Give at least one keyword.', usage);
    for (final keyword in keywords) {
      await db.setRelevance(app.id, keyword, null);
      context.out.writeln('${normalizeKeyword(keyword)}: cleared');
    }
    return ExitCode.ok;
  });
}

class _ListRelevance extends _RelevanceSubcommand {
  @override
  String get name => 'list';

  @override
  String get description => 'List the relevance set for an app.';

  @override
  String get invocation => 'kestrel keywords relevance list <app>';

  @override
  Future<int> run() => withApp((db, app) async {
    final all = await db.relevances(app.id);
    if (all.isEmpty) {
      context.out.writeln('No relevance set for ${app.id}.');
      return ExitCode.ok;
    }
    for (final relevance in Relevance.values) {
      final keywords = [
        for (final e in all.entries)
          if (e.value == relevance) e.key,
      ]..sort();
      if (keywords.isEmpty) continue;
      context.out.writeln('${relevance.name} (${keywords.length})');
      for (final k in keywords) {
        context.out.writeln('  $k');
      }
    }
    return ExitCode.ok;
  });
}

/// Compares Kestrel's autocomplete estimate with official popularity, from
/// the keywords where research got both.
class CalibrationCommand extends KestrelCommand {
  CalibrationCommand() {
    argParser
      ..addOption('channel', allowed: _channelNames.keys, help: 'Only this channel.')
      ..addOption('country', help: 'Only this country, two letters.')
      ..addOption('format', abbr: 'f', allowed: ['terminal', 'csv', 'json'], defaultsTo: 'terminal')
      ..addOption('output', abbr: 'o', help: 'Write to this file instead of the terminal.');
  }

  @override
  String get name => 'calibration';

  @override
  String get description =>
      'Compare Kestrel\'s popularity estimate with Apple Ads and Keyword Planner numbers saved by research. '
      'Reads saved data only.';

  @override
  Future<int> run() async {
    final args = argResults!;
    final country = (args['country'] as String?)?.trim().toLowerCase();
    if (country != null && !RegExp(r'^[a-z]{2}$').hasMatch(country)) {
      throw UsageException('Invalid country "$country". Use two letters, like br.', usage);
    }
    final channel = _channelNames[args['channel']];
    final config = await loadConfigIfPresent();
    final db = openDatabase(config);
    try {
      final pairs = await calibrationPairs(db, channel: channel, country: country);
      final rendered = renderCalibration(pairs, ReportFormat.values.byName(args['format'] as String));
      final output = args['output'] as String?;
      if (output == null) {
        context.out.write(rendered);
      } else {
        final file = File(p.isAbsolute(output) ? output : p.join(context.workingDirectory, output));
        await file.parent.create(recursive: true);
        await file.writeAsString(rendered);
        context.out.writeln('Wrote ${pairs.length} pair(s) to ${file.path}');
      }
      return ExitCode.ok;
    } finally {
      await db.close();
    }
  }
}

/// Whether searches for some keywords are rising or falling, from Google
/// Trends, and which related searches grew the most.
class TrendsCommand extends KestrelCommand {
  TrendsCommand() {
    argParser
      ..addOption('country', help: 'Country, two letters. Required.')
      ..addOption('format', abbr: 'f', allowed: ['terminal', 'json'], defaultsTo: 'terminal');
  }

  @override
  String get name => 'trends';

  @override
  String get description =>
      'Show if Google searches for each keyword are rising or falling, and related searches that are growing. '
      'Uses Google Trends, which is unofficial and limits requests. Quote keywords with spaces.';

  @override
  String get invocation => 'kestrel keywords trends <keyword> [...] --country br';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.isEmpty) throw UsageException('Give at least one keyword.', usage);
    final country = (args.option('country') ?? '').trim().toLowerCase();
    if (!RegExp(r'^[a-z]{2}$').hasMatch(country)) {
      throw UsageException('Invalid country "$country". Use two letters, like br.', usage);
    }
    final client = cachedClient();
    final trends = <KeywordTrend>[];
    var failed = false;
    try {
      final source = GoogleTrendsSource(client);
      for (final keyword in args.rest) {
        try {
          trends.add(await source.trend(keyword, country));
        } on Exception catch (e) {
          // Once Google limits requests, the next ones fail too.
          failed = true;
          context.err.writeln('Stopped at "$keyword". $e');
          break;
        }
      }
    } finally {
      client.close();
    }
    if (args['format'] == 'json') {
      context.out.writeln(const JsonEncoder.withIndent('  ').convert([for (final t in trends) t.toJson()]));
    } else {
      for (final t in trends) {
        context.out.writeln('${t.keyword} (${country.toUpperCase()}): ${t.summary}');
        if (t.top.isNotEmpty) context.out.writeln('  Related searches: ${t.top.take(10).join(', ')}');
        if (t.relatedFailed) context.out.writeln('  Related searches: Google did not answer.');
        if (t.rising.isNotEmpty) context.out.writeln('  Rising searches: ${t.rising.take(10).join(', ')}');
      }
      if (trends.isNotEmpty) {
        context.out.writeln('\nLast 13 weeks against the 13 before, Google Trends. Seasons move these numbers too.');
      }
    }
    return failed ? ExitCode.failure : ExitCode.ok;
  }
}
