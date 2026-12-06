import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import 'commands/auth_command.dart';
import 'commands/campaign_command.dart';
import 'commands/doctor_command.dart';
import 'commands/init_command.dart';
import 'commands/keywords_command.dart';
import 'commands/metadata_command.dart';
import 'commands/report_command.dart';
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
    addCommand(AuthCommand());
  }

  final CliContext context;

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
    return super.runCommand(topLevelResults);
  }
}

/// Shared helpers for Kestrel commands.
abstract class KestrelCommand extends Command<int> {
  CliContext get context => (runner as KestrelRunner).context;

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
