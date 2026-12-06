/// Builds the daily schedule for `kestrel daily`: a block in the user's
/// crontab on macOS and Linux, a Task Scheduler task on Windows. Pure text,
/// so the CLI decides when to run `crontab` or `schtasks`.
library;

/// A time of day, `HH:MM`, 24 hours.
class ScheduleTime {
  const ScheduleTime(this.hour, this.minute);

  /// Parses `7:17` or `07:17`. Throws [FormatException] otherwise.
  factory ScheduleTime.parse(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value.trim());
    final hour = match == null ? null : int.parse(match[1]!);
    final minute = match == null ? null : int.parse(match[2]!);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      throw FormatException('expected a time like 07:17, got "$value"');
    }
    return ScheduleTime(hour, minute);
  }

  final int hour;
  final int minute;

  @override
  String toString() => '${'$hour'.padLeft(2, '0')}:${'$minute'.padLeft(2, '0')}';
}

/// Lines that mark Kestrel's block in a crontab. Everything between them is
/// Kestrel's; everything else is left as it was.
const cronBegin = '# >>> kestrel (managed by "kestrel schedule", do not edit by hand)';
const cronEnd = '# <<< kestrel';

/// Name of the Windows scheduled task.
const windowsTaskName = 'Kestrel daily';

/// Quotes [value] for a POSIX shell.
String shellQuote(String value) => "'${value.replaceAll("'", r"'\''")}'";

/// The daily command line, run from [workingDirectory] so relative paths in
/// kestrel.yaml keep working. Output goes to Kestrel's own log, so cron
/// sends no mail.
String cronCommand({required List<String> kestrel, required String workingDirectory, required String configPath}) =>
    'cd ${shellQuote(workingDirectory)} && '
    '${[...kestrel, '--config', configPath, 'daily', '--quiet'].map(shellQuote).join(' ')} >/dev/null 2>&1';

/// Kestrel's crontab block.
String cronBlock(ScheduleTime time, String command) =>
    '$cronBegin\n${time.minute} ${time.hour} * * * $command\n$cronEnd\n';

/// [crontab] with Kestrel's block replaced by [block], or added at the end.
/// With a null [block], the block is taken out.
String updateCrontab(String crontab, String? block) {
  final lines = crontab.split('\n');
  final kept = <String>[];
  var inside = false;
  for (final line in lines) {
    if (line.trim() == cronBegin) {
      inside = true;
      continue;
    }
    if (inside) {
      if (line.trim() == cronEnd) inside = false;
      continue;
    }
    kept.add(line);
  }
  while (kept.isNotEmpty && kept.last.trim().isEmpty) {
    kept.removeLast();
  }
  final rest = kept.isEmpty ? '' : '${kept.join('\n')}\n';
  if (block == null) return rest;
  return rest.isEmpty ? block : '$rest\n$block';
}

/// Kestrel's block in [crontab], or null.
String? findCronBlock(String crontab) {
  final start = crontab.indexOf(cronBegin);
  if (start < 0) return null;
  final end = crontab.indexOf(cronEnd, start);
  return end < 0 ? crontab.substring(start) : crontab.substring(start, end + cronEnd.length);
}

/// The `.cmd` script the Windows task runs: `schtasks /TR` is limited to
/// 261 characters, so the command lives in a file.
String windowsScript({required List<String> kestrel, required String workingDirectory, required String configPath}) {
  String q(String v) => '"${v.replaceAll('"', '""')}"';
  return '@echo off\r\n'
      'rem Managed by "kestrel schedule". Runs kestrel daily; output goes to Kestrel\'s own log.\r\n'
      'cd /d ${q(workingDirectory)}\r\n'
      '${[...kestrel, '--config', configPath, 'daily', '--quiet'].map(q).join(' ')} >nul 2>&1\r\n';
}

/// Arguments for `schtasks` that create or replace the daily task.
List<String> windowsCreateArgs(ScheduleTime time, String scriptPath) => [
  '/Create',
  '/F',
  '/SC',
  'DAILY',
  '/ST',
  '$time',
  '/TN',
  windowsTaskName,
  '/TR',
  '"$scriptPath"',
];

List<String> get windowsDeleteArgs => const ['/Delete', '/F', '/TN', windowsTaskName];

List<String> get windowsQueryArgs => const ['/Query', '/TN', windowsTaskName, '/V', '/FO', 'LIST'];
