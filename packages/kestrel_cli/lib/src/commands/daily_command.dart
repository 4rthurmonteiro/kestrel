import 'package:kestrel_core/kestrel_core.dart';

import '../runner.dart';

/// What the schedule runs once a day: `kestrel sync`, then
/// `kestrel keywords track` when there are keywords to track, and the
/// sitemap and index checks when `website.sitemap` is set. Output goes
/// to `~/.kestrel/logs/daily.log`, and the result to the run status that
/// `kestrel doctor` shows.
class DailyCommand extends KestrelCommand {
  DailyCommand() {
    argParser.addFlag('quiet', abbr: 'q', negatable: false, help: 'Print nothing; the log still gets everything.');
  }

  @override
  String get name => 'daily';

  @override
  String get description =>
      'Run sync, keyword tracking and the website checks once, log the output and save the result for "kestrel doctor". '
      'This is what "kestrel schedule install" runs every day.';

  @override
  Future<int> run() async {
    final quiet = argResults!['quiet'] as bool;
    final config = await loadConfig();
    final home = kestrelHome(environment: context.environment);
    final log = RunLog.inHome(home, 'daily');
    final started = context.clock();
    final website = config.website;
    final serviceAccount = await credentials.read('search_console.service_account_path');
    // Asking for a sitemap in kestrel.yaml is what allows sending it daily.
    final checkWebsite =
        website?.sitemap != null &&
        website?.searchConsoleProperty != null &&
        serviceAccount != null &&
        !serviceAccount.isEmpty;
    final jobs = <(String, List<String>)>[
      ('sync', ['sync', '--quiet']),
      if (config.apps.any((a) => a.track.isNotEmpty)) ('track', ['keywords', 'track', '--quiet']),
      if (checkWebsite) ...[
        ('sitemap', ['website', 'submit', '--if-changed']),
        ('index', ['website', 'index', '--quiet']),
      ],
    ];

    final text = StringBuffer('=== kestrel daily, ${started.toLocal().toIso8601String()} ===\n');
    final summary = <String>[];
    var failed = false;
    for (final (job, args) in jobs) {
      final output = StringBuffer();
      final runner = KestrelRunner(context.withOutput(output, output));
      final int code;
      try {
        code = await runner.run(['--config', globalResults!['config'] as String, ...args]);
      } on Object catch (e) {
        // A crash in one job must not stop the next one or the log.
        output.writeln('Crashed: $e');
        failed = true;
        summary.add('$job: crashed');
        text.write('--- kestrel ${args.join(' ')}\n$output');
        continue;
      }
      failed |= code != ExitCode.ok;
      final warnings = job == 'index' && runner.runSummary.isNotEmpty ? ', ${runner.runSummary.join(', ')}' : '';
      summary.add('$job: ${code == ExitCode.ok ? 'ok' : 'failed (exit $code)'}$warnings');
      text.write('--- kestrel ${args.join(' ')} (exit $code)\n$output');
    }
    if (!jobs.any((j) => j.$1 == 'track')) summary.add('track: nothing to track');
    final exitCode = failed ? ExitCode.failure : ExitCode.ok;
    text.writeln('=== exit $exitCode, ${context.clock().toLocal().toIso8601String()} ===');

    await log.append(text.toString());
    await RunStatusStore.inHome(home).record(
      JobRun(
        job: 'daily',
        startedAt: started,
        finishedAt: context.clock(),
        exitCode: exitCode,
        summary: summary,
        logPath: log.path,
      ),
    );
    if (!quiet) {
      context.out
        ..write(text)
        ..writeln('Log: ${log.path}');
    }
    return exitCode;
  }
}
