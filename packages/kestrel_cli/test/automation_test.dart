import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late Map<String, String> env;
  late List<(String, List<String>, String?)> calls;
  late String crontab;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_automation');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path, 'PATH': ''};
    calls = [];
    crontab = '';
    await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('report_currency: BRL\ncountries: [br]\napps: []\n');
  });
  tearDown(() => dir.delete(recursive: true));

  Future<ProcessOutput> processes(String program, List<String> args, {String? input}) async {
    calls.add((program, args, input));
    if (program == 'crontab' && args.single == '-l') {
      return crontab.isEmpty
          ? (exitCode: 1, stdout: '', stderr: 'no crontab for me')
          : (exitCode: 0, stdout: crontab, stderr: '');
    }
    if (program == 'crontab' && args.single == '-') {
      crontab = input!;
      return (exitCode: 0, stdout: '', stderr: '');
    }
    return (exitCode: 0, stdout: 'TaskName: \\$windowsTaskName', stderr: '');
  }

  Future<(int, String, String)> run(List<String> args, {String os = 'linux'}) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await KestrelRunner(
      CliContext(
        out: out,
        err: err,
        environment: env,
        workingDirectory: dir.path,
        hasTerminal: false,
        httpClient: () => MockClient((r) async => http.Response('down', 503)),
        sleep: (_) async {},
        runProcess: processes,
        operatingSystem: os,
        kestrelCommand: ['/opt/kestrel/bin/kestrel'],
        clock: () => DateTime(2026, 12, 6, 7, 17),
      ),
    ).run(args);
    return (code, '$out', '$err');
  }

  group('schedule', () {
    test('install adds one cron block, keeps other jobs, and replaces it on a second run', () async {
      crontab = '0 3 * * * backup.sh\n';
      final (code, out, err) = await run(['schedule', 'install']);
      expect(code, 0, reason: err);
      expect(out, contains('every day at 07:17 (added)'));
      expect(crontab, startsWith('0 3 * * * backup.sh\n'));
      expect(crontab, contains("17 7 * * * cd '${dir.path}' && '/opt/kestrel/bin/kestrel' '--config'"));
      expect(crontab, contains("'daily' '--quiet' >/dev/null 2>&1"));

      await run(['schedule', 'install', '--time', '6:05']);
      expect(crontab.split(cronBegin), hasLength(2));
      expect(crontab, contains('5 6 * * *'));

      final (_, shown, _) = await run(['schedule', 'show']);
      expect(shown, contains('5 6 * * *'));
      expect(shown, contains('has not run yet'));

      await run(['schedule', 'remove']);
      expect(crontab, '0 3 * * * backup.sh\n');
      final (_, again, _) = await run(['schedule', 'remove']);
      expect(again, contains('No Kestrel schedule'));
    });

    test('dry run and a bad time change nothing', () async {
      final (code, out, _) = await run(['schedule', 'install', '--dry-run']);
      expect(code, 0);
      expect(out, contains('Would add to your crontab'));
      expect(calls, isEmpty);
      expect((await run(['schedule', 'install', '--time', '25:00'])).$1, 64);
    });

    test('macOS gets the Full Disk Access note', () async {
      final (_, out, _) = await run(['schedule', 'install'], os: 'macos');
      expect(out, contains('Full Disk Access'));
    });

    test('Windows writes a script and creates a daily task', () async {
      final (code, out, err) = await run(['schedule', 'install', '--time', '08:30'], os: 'windows');
      expect(code, 0, reason: err);
      final script = File(p.join(dir.path, 'home', 'kestrel-daily.cmd'));
      expect(await script.readAsString(), contains('"daily" "--quiet"'));
      final (program, args, _) = calls.single;
      expect(program, 'schtasks');
      expect(args, containsAllInOrder(['/Create', '/SC', 'DAILY', '/ST', '08:30', '/TN', windowsTaskName]));
      expect(out, contains('Task Scheduler'));

      await run(['schedule', 'remove'], os: 'windows');
      expect(calls.last.$2, windowsDeleteArgs);
      expect(await script.exists(), isFalse);
    });
  });

  group('daily', () {
    test('runs sync, logs everything and saves the status doctor shows', () async {
      final (code, out, _) = await run(['daily']);
      expect(code, 0);
      expect(out, contains('--- kestrel sync --quiet (exit 0)'));
      expect(out, contains('Nothing to sync'));
      final log = File(p.join(dir.path, 'home', 'logs', 'daily.log'));
      expect(await log.readAsString(), contains('=== kestrel daily'));

      final status = RunStatusStore.inHome(p.join(dir.path, 'home'));
      final daily = (await status.read('daily'))!;
      expect(daily.ok, isTrue);
      expect(daily.summary, ['sync: ok', 'track: nothing to track']);
      expect(daily.logPath, log.path);
      expect((await status.read('sync'))!.ok, isTrue, reason: 'the sync inside is recorded too');

      final (_, doctor, _) = await run(['doctor', '--offline']);
      expect(doctor, contains('Scheduled runs'));
      expect(doctor, contains('last kestrel daily at'));
    });

    test('a failing job fails the day, and quiet prints nothing', () async {
      await File(p.join(dir.path, 'kestrel.yaml')).writeAsString('''
report_currency: BRL
countries: [br]
apps:
  - id: cards
    name: Cards
    model: paid
    app_store_id: "111"
    track: [card game]
''');
      final (code, out, _) = await run(['daily', '--quiet']);
      expect(code, 1);
      expect(out, isEmpty);
      final status = RunStatusStore.inHome(p.join(dir.path, 'home'));
      expect((await status.read('daily'))!.summary, ['sync: failed (exit 1)', 'track: failed (exit 1)']);
      expect((await status.read('track'))!.ok, isFalse);
      final (_, doctor, _) = await run(['doctor', '--offline']);
      expect(doctor, contains('last kestrel daily failed'));
      expect(doctor, contains('daily.log'));
    });
  });
}
