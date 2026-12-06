import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import 'commands/doctor_command.dart';
import 'commands/init_command.dart';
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
  }

  final CliContext context;

  @override
  Future<int> run(Iterable<String> args) async {
    try {
      return await super.run(args) ?? ExitCode.ok;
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
}
