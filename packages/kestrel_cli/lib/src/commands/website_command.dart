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
  }

  @override
  String get name => 'website';

  @override
  String get description => 'Your website in Google search: queries, clicks, positions and content opportunities.';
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
