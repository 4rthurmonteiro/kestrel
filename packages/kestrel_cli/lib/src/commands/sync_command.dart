import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../runner.dart';
import 'period.dart';

/// Downloads app performance from every configured service. One service
/// failing never stops the others.
class SyncCommand extends KestrelCommand {
  SyncCommand() {
    argParser
      ..addOption('app', abbr: 'a', help: 'Sync only this app, and not the website.')
      ..addFlag('quiet', abbr: 'q', negatable: false, help: 'Do not show progress.');
    addPeriodOptions(argParser, defaultDays: 7);
  }

  @override
  String get name => 'sync';

  @override
  String get description =>
      'Download store analytics, sales, subscriptions, ad revenue, engagement and website search data from the '
      'services in kestrel.yaml, then convert revenue to report_currency. Safe to run daily from cron.';

  @override
  String get invocation => 'kestrel sync [--app <id>] [--days 7 | --from <day> --to <day>]';

  @override
  Future<int> run() async {
    final args = argResults!;
    final config = await loadConfig();
    final appId = args['app'] as String?;
    final apps = appId == null ? config.apps : [requireApp(config, appId)];
    final period = readPeriod(args, usage);
    final quiet = args['quiet'] as bool;

    final client = KestrelHttpClient(
      inner: context.httpClient(),
      sleep: context.sleep,
      cache: FileHttpCache(p.join(kestrelHome(environment: context.environment), 'cache', 'http')),
    );
    final db = openDatabase(config);
    try {
      final syncs = await ConfiguredSyncs.build(
        config,
        credentials,
        client,
        environment: context.environment,
        website: appId == null,
      );
      final out = context.out..writeln('Syncing ${period.from} to ${period.to}');
      final report =
          await PerformanceSyncJob(
            db: db,
            syncs: syncs,
            converter: CurrencyConverter(db: db, source: EcbRateSource(client)),
            reportCurrency: config.reportCurrency,
          ).run(
            SyncWindow(apps: apps, from: period.from, to: period.to),
            onProgress: quiet ? null : context.err.writeln,
          );

      for (final o in report.outcomes) {
        runSummary.add(o.ok ? 'ok ${o.name}: ${o.result!.rows} row(s)' : 'failed ${o.name}');
        if (o.ok) {
          out.writeln('  ok      ${o.name}: ${o.result!.rows} row(s)');
          for (final n in o.result!.notes) {
            out.writeln('          $n');
          }
        } else {
          out.writeln('  failed  ${o.name}: ${o.error}');
        }
      }
      for (final s in report.skipped) {
        out.writeln('  skipped ${s.service}: ${s.reason}');
        runSummary.add('skipped ${s.service}');
      }
      if (report.unconverted > 0) {
        out.writeln(
          '${report.unconverted} revenue row(s) could not be converted to ${config.reportCurrency}: '
          'the ECB has no rate for their currency yet.',
        );
      }
      if (report.outcomes.isEmpty && report.skipped.isEmpty) {
        out.writeln('Nothing to sync: no app or website in $configPath uses a performance service.');
      } else if (syncs.syncs.isEmpty) {
        out.writeln('No service is ready. Run "kestrel doctor" to see what is missing.');
      }
      // Exit 1 only when nothing worked, so one outage does not page cron.
      final failed = report.outcomes.where((o) => !o.ok).length;
      final succeeded = report.outcomes.length - failed;
      return succeeded == 0 && (failed > 0 || syncs.syncs.isEmpty && syncs.skipped.isNotEmpty)
          ? ExitCode.failure
          : ExitCode.ok;
    } finally {
      await db.close();
      client.close();
    }
  }
}
