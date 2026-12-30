import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../runner.dart';
import 'period.dart';

/// Website search data from Google Search Console.
class WebsiteCommand extends Command<int> {
  WebsiteCommand() {
    addSubcommand(_Report());
    addSubcommand(_Submit());
    addSubcommand(_Index());
    addSubcommand(_Ai());
  }

  @override
  String get name => 'website';

  @override
  String get description => 'Your website in Google: queries and clicks, sitemap, indexed pages and AI answers.';
}

class _Report extends KestrelCommand {
  _Report() {
    argParser
      ..addOption('country', help: 'Only this country, two letters.')
      ..addFlag(
        'opportunities',
        negatable: false,
        help: 'Only queries with many impressions and few clicks: pages worth writing or rewriting.',
      )
      ..addOption(
        'min-impressions',
        help: 'Impressions a query needs in the period to be a content opportunity.',
        defaultsTo: '${SearchConsoleReport.defaultMinImpressions}',
      )
      ..addOption('format', abbr: 'f', allowed: ReportFormat.values.map((f) => f.name), defaultsTo: 'terminal')
      ..addOption('output', abbr: 'o', help: 'Write the report to this file instead of the terminal.');
    addPeriodOptions(argParser, defaultDays: 28);
  }

  @override
  String get name => 'report';

  @override
  String get description =>
      'Impressions, clicks, CTR and position per query, from data saved by "kestrel sync". '
      'Without --to, the period ends on the last day Search Console has.';

  @override
  String get invocation => 'kestrel website report [--opportunities] [--days 28 | --from <day> --to <day>]';

  @override
  Future<int> run() async {
    final args = argResults!;
    final config = await loadConfig();
    final property = config.website?.searchConsoleProperty;
    if (property == null) {
      throw CommandFailure(
        'No website in $configPath. Add website: search_console_property: sc-domain:example.com, '
        'then run kestrel sync.',
      );
    }
    final country = (args['country'] as String?)?.trim().toLowerCase();
    if (country != null && !RegExp(r'^[a-z]{2}$').hasMatch(country)) {
      throw UsageException('Invalid country "$country". Use two letters, like br.', usage);
    }
    final minImpressions = int.tryParse(args['min-impressions'] as String);
    if (minImpressions == null || minImpressions < 1) {
      throw UsageException('--min-impressions must be a whole number, 1 or more.', usage);
    }
    final db = openDatabase(config);
    try {
      final last = await SearchConsoleReport.latestDay(db, property);
      // Search Console lags 2 to 3 days: end on the last stored day.
      final period = readPeriod(
        args,
        usage,
        now: last == null ? null : DateTime.parse(last).add(const Duration(days: 1)),
      );
      final report = await SearchConsoleReport.build(
        db,
        property,
        from: period.from,
        to: period.to,
        country: country,
        minImpressions: minImpressions,
      );
      final rendered = renderSearchConsoleReport(
        report,
        ReportFormat.values.byName(args['format'] as String),
        onlyOpportunities: args['opportunities'] as bool,
      );
      final output = args['output'] as String?;
      if (output == null) {
        context.out.write(rendered);
      } else {
        final file = File(p.isAbsolute(output) ? output : p.join(context.workingDirectory, output));
        await file.parent.create(recursive: true);
        await file.writeAsString(rendered);
        context.out.writeln('Wrote ${file.path}');
      }
      return ExitCode.ok;
    } finally {
      await db.close();
    }
  }
}

/// Runs [body] with the shared jobs, turning service errors into messages.
Future<int> _withJobs(KestrelCommand command, Future<int> Function(KestrelConfig config, KestrelJobs jobs) body) async {
  final config = await command.loadConfig();
  final client = command.cachedClient();
  final db = command.openDatabase(config);
  try {
    return await body(
      config,
      KestrelJobs(
        db: db,
        client: client,
        credentials: command.credentials,
        home: kestrelHome(environment: command.context.environment),
        environment: command.context.environment,
      ),
    );
  } on Exception catch (e) {
    // Network, access and key file problems; messages never hold key material.
    throw CommandFailure('$e');
  } finally {
    await db.close();
    client.close();
  }
}

class _Submit extends KestrelCommand {
  _Submit() {
    argParser.addFlag('if-changed', negatable: false, help: 'Do nothing when no page changed since the last time.');
  }

  @override
  String get name => 'submit';

  @override
  String get description =>
      'Send website.sitemap to Google Search Console, so new pages are found sooner. Run it after publishing. '
      'The service account needs "Full" permission on the property.';

  @override
  Future<int> run() => _withJobs(this, (config, jobs) async {
    final result = await jobs.submitSitemap(
      config,
      onlyIfChanged: argResults!['if-changed'] as bool,
      now: context.clock(),
    );
    context.out.writeln(
      result.submitted
          ? 'Sent ${result.sitemap} to Google: ${result.pages} page(s).'
          : 'Nothing changed in ${result.sitemap} since the last time, so it was not sent.',
    );
    return ExitCode.ok;
  });
}

class _Index extends KestrelCommand {
  _Index() {
    argParser
      ..addOption(
        'grace',
        help: 'Days a new page has to be indexed before it counts as missing.',
        defaultsTo: '${IndexMonitor.defaultGrace.inDays}',
      )
      ..addOption(
        'limit',
        help: 'Most pages to ask about. Google allows 2,000 a day.',
        defaultsTo: '${IndexMonitor.defaultLimit}',
      )
      ..addFlag('all', negatable: false, help: 'Ask again about pages already indexed, instead of once a week.')
      ..addFlag('quiet', abbr: 'q', negatable: false, help: 'Do not show progress.')
      ..addOption('format', abbr: 'f', allowed: const ['terminal', 'json'], defaultsTo: 'terminal');
  }

  @override
  String get name => 'index';

  @override
  String get description =>
      'Ask Google which pages of website.sitemap are indexed, and warn about those still missing after a few days.';

  @override
  Future<int> run() async {
    final args = argResults!;
    int number(String option, int min) {
      final value = int.tryParse(args[option] as String);
      if (value == null || value < min) throw UsageException('--$option must be a whole number, $min or more.', usage);
      return value;
    }

    final grace = number('grace', 0);
    final limit = number('limit', 1);
    return _withJobs(this, (config, jobs) async {
      final report = await jobs.checkIndexing(
        config,
        grace: Duration(days: grace),
        limit: limit,
        all: args['all'] as bool,
        now: context.clock(),
        onProgress: args['quiet'] as bool ? null : context.err.writeln,
      );
      final missing = report.of(IndexState.missing);
      if (missing.isNotEmpty) runSummary.add('${missing.length} page(s) missing from Google');
      if (args['format'] == 'json') {
        context.out.writeln(const JsonEncoder.withIndent('  ').convert(report.toJson()));
      } else {
        _print(report, grace);
      }
      if (report.error != null) {
        context.err.writeln('Stopped early: ${report.error}');
        return ExitCode.failure;
      }
      return ExitCode.ok;
    });
  }

  void _print(IndexReport report, int grace) {
    final out = context.out
      ..writeln('Google index: ${report.property}, ${report.checked} page(s) asked about now')
      ..writeln([for (final s in IndexState.values) '${report.of(s).length} ${s.label}'].join(', '));
    void list(String title, IndexState state) {
      final pages = report.of(state);
      if (pages.isEmpty) return;
      out
        ..writeln()
        ..writeln(title);
      for (final p in pages) {
        out.writeln('  ${state == IndexState.missing ? '! ' : ''}${p.row.url}');
        final coverage = p.row.coverage;
        if (coverage != null) out.writeln('      $coverage');
      }
    }

    list('Missing: not on Google $grace day(s) or more after they appeared', IndexState.missing);
    list('Waiting: new pages, not on Google yet', IndexState.waiting);
    out
      ..writeln()
      ..writeln('Source: Google Search Console (official). It describes Google\'s index, not the live page.');
  }
}

class _Ai extends KestrelCommand {
  _Ai() {
    argParser
      ..addOption('country', help: 'Only this country, two letters.')
      ..addOption('format', abbr: 'f', allowed: const ['terminal', 'csv', 'json'], defaultsTo: 'terminal');
    addPeriodOptions(argParser, defaultDays: 28);
  }

  @override
  String get name => 'ai';

  @override
  String get description =>
      'Which pages Google shows in its AI answers (AI Overviews and AI Mode), from data saved by "kestrel sync".';

  @override
  Future<int> run() async {
    final args = argResults!;
    final config = await loadConfig();
    final property = config.website?.searchConsoleProperty;
    if (property == null) {
      throw CommandFailure(
        'No website in $configPath. Add website: search_console_property: sc-domain:example.com, '
        'then run kestrel sync.',
      );
    }
    final country = (args['country'] as String?)?.trim().toLowerCase();
    if (country != null && !RegExp(r'^[a-z]{2}$').hasMatch(country)) {
      throw UsageException('Invalid country "$country". Use two letters, like br.', usage);
    }
    final db = openDatabase(config);
    try {
      final last = await AiSearchReport.latestDay(db, property);
      final period = readPeriod(
        args,
        usage,
        now: last == null ? null : DateTime.parse(last).add(const Duration(days: 1)),
      );
      final report = await AiSearchReport.build(db, property, from: period.from, to: period.to, country: country);
      switch (args['format']) {
        case 'json':
          context.out.writeln(const JsonEncoder.withIndent('  ').convert(report.toJson()));
        case 'csv':
          context.out.write('page,impressions,clicks,ctr\r\n');
          for (final p in report.pages) {
            context.out.write('${csvCell(p.url)},${p.impressions},${p.clicks},${p.ctr.toStringAsFixed(4)}\r\n');
          }
        default:
          _print(report, synced: last != null);
      }
      return ExitCode.ok;
    } finally {
      await db.close();
    }
  }

  void _print(AiSearchReport r, {required bool synced}) {
    final out = context.out
      ..writeln(
        'Google AI answers: ${r.property}, ${r.from} to ${r.to}'
        '${r.country == null ? '' : ', ${r.country!.toUpperCase()}'}',
      );
    if (!synced) {
      out.writeln('No Search Console data yet. Run kestrel sync.');
      return;
    }
    out.writeln('Totals: ${r.pages.length} page(s), ${r.impressions} impressions, ${r.clicks} clicks');
    if (r.pages.isNotEmpty) {
      out
        ..writeln()
        ..writeln('   Impr.  Clicks    CTR  Page');
      for (final p in r.pages) {
        out.writeln(
          '${'${p.impressions}'.padLeft(8)}${'${p.clicks}'.padLeft(8)}${formatCtr(p.ctr).padLeft(7)}  ${p.url}',
        );
      }
    }
    if (r.absent.isNotEmpty) {
      out
        ..writeln()
        ..writeln('Indexed, but in no AI answer:');
      for (final url in r.absent) {
        out.writeln('  $url');
      }
    }
    out
      ..writeln()
      ..writeln(
        'Source: Google Search Console (official), Google only, from ${AiSearchSync.firstDay}. '
        'Google does not say which searches these were.',
      );
  }
}
