import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import 'commands/auth_command.dart';
import 'commands/campaign_command.dart';
import 'commands/content_command.dart';
import 'commands/daily_command.dart';
import 'commands/doctor_command.dart';
import 'commands/init_command.dart';
import 'commands/keywords_command.dart';
import 'commands/metadata_command.dart';
import 'commands/report_command.dart';
import 'commands/schedule_command.dart';
import 'commands/sync_command.dart';
import 'commands/website_command.dart';
import 'context.dart';

/// Exit codes, following sysexits where one fits.
abstract final class ExitCode {
  static const ok = 0;
  static const failure = 1;
  static const usage = 64;
}

class KestrelRunner extends CommandRunner<int> {
  KestrelRunner(this.context)
    : super('kestrel', 'Open-source ASO and SEO toolkit. Keyword research, rankings and app performance.') {
    argParser
      ..addOption('config', abbr: 'c', help: 'Path to kestrel.yaml.', defaultsTo: 'kestrel.yaml')
      ..addFlag('version', negatable: false, help: 'Print the Kestrel version.');
    addCommand(InitCommand());
    addCommand(DoctorCommand());
    addCommand(KeywordsCommand());
    addCommand(MetadataCommand());
    addCommand(SyncCommand());
    addCommand(ReportCommand());
    addCommand(CampaignCommand());
    addCommand(WebsiteCommand());
    addCommand(ContentCommand());
    addCommand(DailyCommand());
    addCommand(ScheduleCommand());
    addCommand(AuthCommand());
  }

  final CliContext context;

  /// Short lines a job command leaves for its run status, like
  /// `ok AdMob: 12 row(s)`. See [recordedJobs].
  final runSummary = <String>[];

  /// Commands whose last run is saved for `kestrel doctor`, by job name.
  static const recordedJobs = {'sync': 'sync', 'keywords track': 'track'};

  static String? _jobOf(ArgResults top) {
    final names = <String>[];
    for (var c = top.command; c != null; c = c.command) {
      names.add(c.name!);
    }
    return recordedJobs[names.join(' ')];
  }

  Future<void> _record(String job, DateTime started, int exitCode, List<String> summary) async {
    try {
      await RunStatusStore.inHome(kestrelHome(environment: context.environment)).record(
        JobRun(
          job: job,
          startedAt: started,
          finishedAt: context.clock(),
          exitCode: exitCode,
          summary: summary.take(12).toList(),
        ),
      );
    } on Object catch (e) {
      // The job itself is what matters; say so and go on.
      context.err.writeln('Could not save the run status: $e');
    }
  }

  @override
  Future<int> run(Iterable<String> args) async {
    try {
      return await super.run(args) ?? ExitCode.ok;
    } on CommandFailure catch (e) {
      context.err.writeln(e.message);
      return ExitCode.failure;
    } on ConfigException catch (e) {
      context.err.writeln(e);
      return ExitCode.failure;
    } on UsageException catch (e) {
      context.err
        ..writeln(e.message)
        ..writeln()
        ..writeln(e.usage);
      return ExitCode.usage;
    }
  }

  @override
  Future<int?> runCommand(ArgResults topLevelResults) async {
    if (topLevelResults['version'] as bool) {
      context.out.writeln('kestrel $kestrelVersion');
      return ExitCode.ok;
    }
    final job = _jobOf(topLevelResults);
    if (job == null) return super.runCommand(topLevelResults);
    final started = context.clock();
    runSummary.clear();
    final int code;
    try {
      code = await super.runCommand(topLevelResults) ?? ExitCode.ok;
    } on CommandFailure catch (e) {
      await _record(job, started, ExitCode.failure, [e.message]);
      rethrow;
    } on ConfigException catch (e) {
      await _record(job, started, ExitCode.failure, ['$e'.split('\n').first]);
      rethrow;
    }
    await _record(job, started, code, runSummary);
    return code;
  }
}

/// Shared helpers for Kestrel commands.
abstract class KestrelCommand extends Command<int> {
  CliContext get context => (runner as KestrelRunner).context;

  /// Lines for this run's status, when the command is a recorded job.
  List<String> get runSummary => (runner as KestrelRunner).runSummary;

  /// The config path from `--config`, relative to the working directory.
  String get configPath {
    final value = globalResults!['config'] as String;
    return p.normalize(p.join(context.workingDirectory, expandHome(value, environment: context.environment)));
  }

  FileCredentialStore get credentials => FileCredentialStore.defaultLocation(environment: context.environment);

  Future<KestrelConfig> loadConfig() => const ConfigParser().parseFile(configPath);

  /// The config when the file exists, null otherwise. Invalid config still
  /// fails, so a typo is never silently ignored.
  Future<KestrelConfig?> loadConfigIfPresent() async => await File(configPath).exists() ? loadConfig() : null;

  KestrelDatabase openDatabase(KestrelConfig? config) => KestrelDatabase.open(
    KestrelDatabase.pathFor(config?.storage ?? const StorageConfig(), environment: context.environment),
  );

  /// An HTTP client that keeps answers in the Kestrel home.
  KestrelHttpClient cachedClient() => KestrelHttpClient(
    inner: context.httpClient(),
    sleep: context.sleep,
    cache: FileHttpCache(p.join(kestrelHome(environment: context.environment), 'cache', 'http')),
  );

  AppConfig requireApp(KestrelConfig config, String id) =>
      config.appById(id) ??
      (throw CommandFailure('No app "$id" in $configPath. Apps: ${config.apps.map((a) => a.id).join(', ')}'));
}

/// A command failed for a reason the user can fix. Printed without a trace.
class CommandFailure implements Exception {
  CommandFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
