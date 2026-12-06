import 'dart:io';

import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('schedule', () {
    test('times parse with or without a leading zero', () {
      expect('${ScheduleTime.parse('7:05')}', '07:05');
      expect(ScheduleTime.parse('23:59').hour, 23);
      for (final bad in ['24:00', '7', '07:60', 'noon']) {
        expect(() => ScheduleTime.parse(bad), throwsFormatException, reason: bad);
      }
    });

    test('cron command quotes paths and writes nothing to cron mail', () {
      final command = cronCommand(
        kestrel: ['/home/me/.pub-cache/bin/kestrel'],
        workingDirectory: "/home/me/it's here",
        configPath: '/home/me/kestrel.yaml',
      );
      expect(
        command,
        "cd '/home/me/it'\\''s here' && '/home/me/.pub-cache/bin/kestrel' '--config' '/home/me/kestrel.yaml' "
        "'daily' '--quiet' >/dev/null 2>&1",
      );
      expect(cronBlock(const ScheduleTime(7, 17), 'x'), '$cronBegin\n17 7 * * * x\n$cronEnd\n');
    });

    test('the crontab block is added, replaced and removed, other lines kept', () {
      const mine = 'MAILTO=me@example.com\n0 3 * * * backup.sh\n';
      final added = updateCrontab(mine, cronBlock(const ScheduleTime(7, 17), 'a'));
      expect(added, '$mine\n$cronBegin\n17 7 * * * a\n$cronEnd\n');
      final replaced = updateCrontab(added, cronBlock(const ScheduleTime(6, 0), 'b'));
      expect(replaced.split(cronBegin), hasLength(2), reason: 'one block only');
      expect(replaced, contains('0 6 * * * b'));
      expect(replaced, isNot(contains(' a\n')));
      expect(findCronBlock(replaced), contains('0 6 * * * b'));
      expect(updateCrontab(replaced, null), mine);
      expect(findCronBlock(mine), isNull);
      expect(updateCrontab('', cronBlock(const ScheduleTime(1, 2), 'c')), startsWith(cronBegin));
    });

    test('Windows runs a script, since task commands are limited to 261 characters', () {
      final script = windowsScript(
        kestrel: [r'C:\Users\me\AppData\Local\Pub\Cache\bin\kestrel.bat'],
        workingDirectory: r'C:\Users\me\kestrel',
        configPath: r'C:\Users\me\kestrel\kestrel.yaml',
      );
      expect(script, contains(r'cd /d "C:\Users\me\kestrel"'));
      expect(script, contains('"daily" "--quiet" >nul 2>&1'));
      expect(script, contains('\r\n'));
      expect(windowsCreateArgs(const ScheduleTime(7, 17), r'C:\k\daily.cmd'), [
        '/Create',
        '/F',
        '/SC',
        'DAILY',
        '/ST',
        '07:17',
        '/TN',
        windowsTaskName,
        '/TR',
        r'"C:\k\daily.cmd"',
      ]);
    });
  });

  group('run status and logs', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('kestrel_runs'));
    tearDown(() => dir.delete(recursive: true));

    test('records and reads the last run per job', () async {
      final store = RunStatusStore.inHome(dir.path);
      expect(await store.read('daily'), isNull);
      await store.record(
        JobRun(
          job: 'daily',
          startedAt: DateTime.utc(2026, 12, 6, 7, 17),
          finishedAt: DateTime.utc(2026, 12, 6, 7, 19),
          exitCode: 1,
          summary: const ['sync: ok', 'track: failed'],
          logPath: '/logs/daily.log',
        ),
      );
      final run = (await store.read('daily'))!;
      expect((run.ok, run.logPath), (false, '/logs/daily.log'));
      expect(run.summary, ['sync: ok', 'track: failed']);
      expect(run.finishedAt, DateTime.utc(2026, 12, 6, 7, 19));

      await File(p.join(dir.path, 'status', 'sync.json')).writeAsString('{broken');
      expect(await store.read('sync'), isNull);
    });

    test('logs append and keep one older copy', () async {
      final log = RunLog(p.join(dir.path, 'logs', 'daily.log'), maxBytes: 10);
      await log.append('first run');
      await log.append('second run\n');
      expect(await File(log.path).readAsString(), 'first run\nsecond run\n');
      await log.append('third run');
      expect(await File('${log.path}.1').readAsString(), 'first run\nsecond run\n');
      expect(await File(log.path).readAsString(), 'third run\n');
    });

    test('doctor shows the last runs and warns when the schedule stopped', () async {
      final env = {'KESTREL_HOME': dir.path, 'HOME': dir.path};
      Future<List<CheckResult>> runs(DateTime now) async => (await Doctor(
        configPath: p.join(dir.path, 'missing.yaml'),
        credentials: FileCredentialStore(p.join(dir.path, 'credentials.yaml')),
        environment: env,
        clock: () => now,
      ).run()).where((r) => r.section == 'Scheduled runs').toList();

      final none = await runs(DateTime.utc(2026, 12, 6));
      expect(none.single.status, CheckStatus.info);
      expect(none.single.hint, contains('kestrel schedule install'));

      final store = RunStatusStore.inHome(dir.path);
      await store.record(
        JobRun(
          job: 'daily',
          startedAt: DateTime.utc(2026, 12, 6, 7),
          finishedAt: DateTime.utc(2026, 12, 6, 7, 2),
          exitCode: 0,
          summary: const ['sync ok', 'track ok'],
        ),
      );
      await store.record(
        JobRun(
          job: 'track',
          startedAt: DateTime.utc(2026, 12, 6, 7),
          finishedAt: DateTime.utc(2026, 12, 6, 7, 2),
          exitCode: 1,
          summary: const ['every search failed'],
          logPath: '/x/daily.log',
        ),
      );
      final fresh = await runs(DateTime.utc(2026, 12, 6, 12));
      expect(fresh.map((r) => r.status), [CheckStatus.ok, CheckStatus.warning]);
      expect(fresh.first.message, contains('sync ok; track ok'));
      expect(fresh.last.hint, 'See /x/daily.log.');

      final stale = await runs(DateTime.utc(2026, 12, 10));
      expect(stale.first.status, CheckStatus.warning);
      expect(stale.first.message, contains('3 days ago'));
    });
  });
}
