import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../runner.dart';
import 'period.dart';

/// Prints an app's performance for a period from synced data.
class ReportCommand extends KestrelCommand {
  ReportCommand() {
    argParser
      ..addMultiOption('country', help: 'Only these countries, like br,us. Defaults to every country.')
      ..addOption('format', abbr: 'f', allowed: ReportFormat.values.map((f) => f.name), defaultsTo: 'terminal')
      ..addOption('output', abbr: 'o', help: 'Write the report to this file instead of the terminal.');
    addPeriodOptions(argParser, defaultDays: 30);
  }

  @override
  String get name => 'report';

  @override
  String get description =>
      'Show downloads, revenue, subscriptions, ads and retention for one app from data saved by "kestrel sync". '
      'Every number names its source and whether it is official, derived or estimated.';

  @override
  String get invocation => 'kestrel report <app> [--days 30 | --from <day> --to <day>] [--country br]';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.length != 1) throw UsageException('Name one app.', usage);
    final config = await loadConfig();
    final app = requireApp(config, args.rest.single);
    final period = readPeriod(args, usage);
    final countries = {for (final c in args['country'] as List<String>) c.trim().toLowerCase()};
    final format = ReportFormat.values.byName(args['format'] as String);

    final db = openDatabase(config);
    try {
      final report = await PerformanceReport.build(
        db,
        app,
        from: period.from,
        to: period.to,
        reportCurrency: config.reportCurrency,
        countries: countries,
      );
      final rendered = renderPerformanceReport(report, format);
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
