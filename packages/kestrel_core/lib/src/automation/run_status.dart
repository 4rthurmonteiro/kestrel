import 'dart:convert';
import 'dart:io';

import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

/// One finished run of a job like `sync`, `track` or `daily`.
@immutable
class JobRun {
  const JobRun({
    required this.job,
    required this.startedAt,
    required this.finishedAt,
    required this.exitCode,
    required this.summary,
    this.logPath,
  });

  factory JobRun.fromJson(Map<String, Object?> json) => JobRun(
    job: json['job']! as String,
    startedAt: DateTime.parse(json['started_at']! as String),
    finishedAt: DateTime.parse(json['finished_at']! as String),
    exitCode: json['exit_code']! as int,
    summary: [for (final s in json['summary'] as List? ?? const []) '$s'],
    logPath: json['log'] as String?,
  );

  final String job;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int exitCode;

  /// A few short lines, like `ok AdMob: 12 row(s)`.
  final List<String> summary;
  final String? logPath;

  bool get ok => exitCode == 0;

  Map<String, Object?> toJson() => {
    'job': job,
    'started_at': startedAt.toUtc().toIso8601String(),
    'finished_at': finishedAt.toUtc().toIso8601String(),
    'exit_code': exitCode,
    'summary': summary,
    if (logPath != null) 'log': logPath,
  };
}

/// The last run of each job, one small JSON file per job under
/// `~/.kestrel/status`, so `kestrel doctor` can say how scheduled runs went.
class RunStatusStore {
  RunStatusStore(this.directory);

  /// `<kestrel home>/status`.
  factory RunStatusStore.inHome(String home) => RunStatusStore(p.join(home, 'status'));

  final String directory;

  File _file(String job) => File(p.join(directory, '$job.json'));

  Future<void> record(JobRun run) async {
    final file = _file(run.job);
    await file.parent.create(recursive: true);
    // Write then rename, so a reader never sees half a file.
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(const JsonEncoder.withIndent('  ').convert(run.toJson()));
    await temp.rename(file.path);
  }

  /// The last run of [job], or null if it never ran or the file is broken.
  Future<JobRun?> read(String job) async {
    final file = _file(job);
    if (!await file.exists()) return null;
    try {
      return JobRun.fromJson(jsonDecode(await file.readAsString()) as Map<String, Object?>);
    } on Object {
      return null;
    }
  }
}

/// An append-only log file that keeps one older copy (`.1`) once it grows
/// past [maxBytes].
class RunLog {
  RunLog(this.path, {this.maxBytes = 1024 * 1024});

  /// `<kestrel home>/logs/<job>.log`.
  factory RunLog.inHome(String home, String job) => RunLog(p.join(home, 'logs', '$job.log'));

  final String path;
  final int maxBytes;

  Future<void> append(String text) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    if (await file.exists() && await file.length() > maxBytes) {
      final old = File('$path.1');
      if (await old.exists()) await old.delete();
      await file.rename(old.path);
    }
    await File(path).writeAsString(text.endsWith('\n') ? text : '$text\n', mode: FileMode.append, flush: true);
  }
}
