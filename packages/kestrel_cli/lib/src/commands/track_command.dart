import 'dart:convert';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../runner.dart';

/// Records today's rankings for every tracked keyword. Safe to run from cron:
/// it never prompts, a second run the same day updates the day's rows, and a
/// lock file stops two runs from overlapping.
class TrackCommand extends KestrelCommand {
  TrackCommand() {
    argParser
      ..addOption('app', abbr: 'a', help: 'Track only this app.')
      ..addFlag('json', negatable: false, help: 'Print the results as JSON.')
      ..addFlag('quiet', abbr: 'q', negatable: false, help: 'Do not show progress.');
  }

  @override
  String get name => 'track';

  @override
  String get description =>
      'Record where each app ranks today for the keywords under "track" in kestrel.yaml. Meant for a daily cron job.';

  @override
  String get invocation => 'kestrel keywords track [--app <id>]';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.isNotEmpty) throw UsageException('Tracked keywords come from kestrel.yaml, not arguments.', usage);
    final config = await loadConfig();
    final appId = args['app'] as String?;
    final apps = appId == null ? config.apps.where((a) => a.track.isNotEmpty).toList() : [requireApp(config, appId)];
    if (apps.every((a) => a.track.isEmpty)) {
      throw CommandFailure(
        'No keywords to track. Add them under "track" for an app in $configPath, for example: track: [card game]',
      );
    }

    final home = kestrelHome(environment: context.environment);
    final quiet = args['quiet'] as bool;
    final client = KestrelHttpClient(
      inner: context.httpClient(),
      sleep: context.sleep,
      cache: FileHttpCache(p.join(home, 'cache', 'http')),
    );
    final db = openDatabase(config);
    try {
      final report = await KestrelJobs(
        db: db,
        client: client,
        credentials: credentials,
        home: home,
        environment: context.environment,
      ).track(config, apps, onProgress: quiet ? null : (m) => context.err.writeln(m));

      if (args['json'] as bool) {
        context.out.writeln(const JsonEncoder.withIndent('  ').convert(report.toJson()));
      } else {
        _printTable(report);
      }
      for (final e in report.errors) {
        context.err.writeln('Failed: $e');
      }
      runSummary.add(
        '${report.results.length} ranking(s) on ${report.day}'
        '${report.errors.isEmpty ? '' : ', ${report.errors.length} search(es) failed'}',
      );
      return report.results.isEmpty && report.errors.isNotEmpty ? ExitCode.failure : ExitCode.ok;
    } on TrackLockedException catch (e) {
      throw CommandFailure('$e');
    } finally {
      await db.close();
      client.close();
    }
  }

  void _printTable(TrackReport report) {
    final out = context.out..writeln('Rankings on ${report.day}');
    if (report.results.isEmpty) return;
    final rows = [
      ['App', 'Keyword', 'Country', 'Store', 'Position', 'Change'],
      for (final r in report.results)
        [
          r.appId,
          r.keyword,
          r.country.toUpperCase(),
          r.channel.label,
          r.position?.toString() ?? '>${r.searchedDepth}',
          _change(r),
        ],
    ];
    final widths = [
      for (var i = 0; i < rows.first.length; i++) rows.map((r) => r[i].length).reduce((a, b) => a > b ? a : b),
    ];
    for (final row in rows) {
      out.writeln([for (var i = 0; i < row.length; i++) row[i].padRight(widths[i])].join('  ').trimRight());
    }
  }

  static String _change(RankResult r) {
    if (!r.hadPrevious) return 'new';
    final change = r.change;
    if (change != null) return change == 0 ? '=' : (change > 0 ? '+$change' : '$change');
    if (r.position == null && r.previousPosition == null) return '=';
    return r.position == null ? 'dropped out' : 'entered';
  }
}
