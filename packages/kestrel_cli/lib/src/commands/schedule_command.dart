import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../context.dart';
import '../runner.dart';

/// Sets up `kestrel daily` to run every day: a block in the user's crontab
/// on macOS and Linux, a Task Scheduler task on Windows. Nothing stays
/// running between runs.
class ScheduleCommand extends Command<int> {
  ScheduleCommand() {
    addSubcommand(_Install());
    addSubcommand(_Show());
    addSubcommand(_Remove());
  }

  @override
  String get name => 'schedule';

  @override
  String get description =>
      'Run "kestrel daily" (sync and rank tracking) every day with cron on macOS and Linux, or Task Scheduler '
      'on Windows.';
}

abstract class _ScheduleSubcommand extends KestrelCommand {
  String get home => kestrelHome(environment: context.environment);

  String get scriptPath => p.join(home, 'kestrel-daily.cmd');

  /// The user's crontab, empty when there is none.
  Future<String> readCrontab() async {
    final result = await _run('crontab', ['-l']);
    if (result.exitCode == 0) return result.stdout;
    if (result.stderr.toLowerCase().contains('no crontab')) return '';
    throw CommandFailure('crontab -l failed: ${result.stderr.trim()}');
  }

  Future<void> writeCrontab(String crontab) async {
    final result = await _run('crontab', ['-'], input: crontab);
    if (result.exitCode != 0) throw CommandFailure('crontab - failed: ${result.stderr.trim()}');
  }

  Future<ProcessOutput> _run(String program, List<String> args, {String? input}) async {
    try {
      return await context.runProcess(program, args, input: input);
    } on ProcessException catch (e) {
      throw CommandFailure(
        '$program is not available (${e.message}). '
        '${context.isWindows ? '' : 'Install cron, or add this line to your scheduler by hand: see "--dry-run".'}',
      );
    }
  }

  Future<ProcessOutput> schtasks(List<String> args) => _run('schtasks', args);
}

class _Install extends _ScheduleSubcommand {
  _Install() {
    argParser
      ..addOption('time', help: 'Time of day to run, 24 hours.', defaultsTo: '07:17')
      ..addFlag('dry-run', negatable: false, help: 'Print what would be scheduled and change nothing.');
  }

  @override
  String get name => 'install';

  @override
  String get description =>
      'Run "kestrel daily" every day at --time with this kestrel.yaml. Running it again replaces the schedule.';

  @override
  Future<int> run() async {
    final args = argResults!;
    final ScheduleTime time;
    try {
      time = ScheduleTime.parse(args['time'] as String);
    } on FormatException catch (e) {
      throw UsageException('--time: ${e.message}', usage);
    }
    await loadConfig(); // A schedule for a broken config would only fail every day.
    final kestrel = context.resolveKestrelCommand();
    final workingDirectory = p.dirname(configPath);
    final dryRun = args['dry-run'] as bool;
    final out = context.out;

    if (context.isWindows) {
      final script = windowsScript(kestrel: kestrel, workingDirectory: workingDirectory, configPath: configPath);
      final createArgs = windowsCreateArgs(time, scriptPath);
      if (dryRun) {
        out
          ..writeln('Would write $scriptPath:')
          ..writeln(script.replaceAll('\r\n', '\n'))
          ..writeln('and run: schtasks ${createArgs.join(' ')}');
        return ExitCode.ok;
      }
      await File(scriptPath).parent.create(recursive: true);
      await File(scriptPath).writeAsString(script);
      final result = await schtasks(createArgs);
      if (result.exitCode != 0) throw CommandFailure('schtasks failed: ${result.stderr.trim()}${result.stdout.trim()}');
      out.writeln('Task Scheduler runs "$windowsTaskName" every day at $time: $scriptPath');
    } else {
      final block = cronBlock(
        time,
        cronCommand(kestrel: kestrel, workingDirectory: workingDirectory, configPath: configPath),
      );
      if (dryRun) {
        out
          ..writeln('Would add to your crontab:')
          ..write(block);
        return ExitCode.ok;
      }
      final current = await readCrontab();
      await writeCrontab(updateCrontab(current, block));
      out
        ..writeln(
          'cron runs "kestrel daily" every day at $time (${findCronBlock(current) == null ? 'added' : 'replaced'}):',
        )
        ..write(block);
      if (context.operatingSystem == 'macos') {
        out.writeln(
          'On macOS, cron needs Full Disk Access to read files in Documents, Desktop or Downloads: '
          'System Settings, Privacy & Security, Full Disk Access, add /usr/sbin/cron.',
        );
      }
    }
    out
      ..writeln('The computer must be on at that time; a missed day is filled in by the next run.')
      ..writeln('Log: ${p.join(home, 'logs', 'daily.log')}. "kestrel doctor" shows how the last run went.');
    return ExitCode.ok;
  }
}

class _Show extends _ScheduleSubcommand {
  @override
  String get name => 'show';

  @override
  String get description => 'Show the daily schedule and how the last run went.';

  @override
  Future<int> run() async {
    final out = context.out;
    if (context.isWindows) {
      final result = await schtasks(windowsQueryArgs);
      out.writeln(result.exitCode == 0 ? result.stdout.trim() : 'No Kestrel task in Task Scheduler.');
    } else {
      final block = findCronBlock(await readCrontab());
      out.writeln(block == null ? 'No Kestrel schedule in your crontab.' : 'In your crontab:\n$block');
    }
    final last = await RunStatusStore.inHome(home).read('daily');
    out.writeln(
      last == null
          ? 'kestrel daily has not run yet.'
          : 'Last run: ${last.finishedAt.toLocal().toString().substring(0, 16)}, '
                '${last.ok ? 'ok' : 'failed'}: ${last.summary.join('; ')}. Log: ${last.logPath}',
    );
    return ExitCode.ok;
  }
}

class _Remove extends _ScheduleSubcommand {
  @override
  String get name => 'remove';

  @override
  String get description => 'Stop running "kestrel daily". Logs and data stay.';

  @override
  Future<int> run() async {
    final out = context.out;
    if (context.isWindows) {
      final result = await schtasks(windowsDeleteArgs);
      final script = File(scriptPath);
      if (await script.exists()) await script.delete();
      out.writeln(
        result.exitCode == 0 ? 'Removed "$windowsTaskName" from Task Scheduler.' : 'No Kestrel task to remove.',
      );
      return ExitCode.ok;
    }
    final current = await readCrontab();
    if (findCronBlock(current) == null) {
      out.writeln('No Kestrel schedule in your crontab.');
      return ExitCode.ok;
    }
    await writeCrontab(updateCrontab(current, null));
    out.writeln('Removed the Kestrel schedule from your crontab. Your other cron jobs are unchanged.');
    return ExitCode.ok;
  }
}
