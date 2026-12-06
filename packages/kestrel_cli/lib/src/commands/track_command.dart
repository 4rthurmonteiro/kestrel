import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../runner.dart';

/// Records today's rankings for every tracked keyword. Safe to run from cron:
/// it never prompts, a second run the same day updates the day's rows, and a
/// lock file stops two runs from overlapping.
class TrackCommand extends KestrelCommand {
  TrackCommand() {
    argParser
      ..addOption('app', abbr: 'a', help: 'Track only this app.')
      ..addFlag('json', negatable: false, help: 'Print the results as JSON.')
      ..addFlag('quiet', abbr: 'q', negatable: false, help: 'Do not show progress.');
  }

  /// A lock older than this is left over from a run that crashed.
  static const staleLockAfter = Duration(hours: 2);

  @override
  String get name => 'track';

  @override
  String get description =>
      'Record where each app ranks today for the keywords under "track" in kestrel.yaml. Meant for a daily cron job.';

  @override
  String get invocation => 'kestrel keywords track [--app <id>]';

  @override
  Future<int> run() async {
    final args = argResults!;
    if (args.rest.isNotEmpty) throw UsageException('Tracked keywords come from kestrel.yaml, not arguments.', usage);
    final config = await loadConfig();
    final appId = args['app'] as String?;
    final apps = appId == null ? config.apps.where((a) => a.track.isNotEmpty).toList() : [requireApp(config, appId)];
    if (apps.every((a) => a.track.isEmpty)) {
      throw CommandFailure(
        'No keywords to track. Add them under "track" for an app in $configPath, for example: track: [card game]',
      );
    }

    final home = kestrelHome(environment: context.environment);
    final lock = await _Lock.acquire(File(p.join(home, 'track.lock')), staleLockAfter);
    if (lock == null) {
      throw CommandFailure(
        'Another "kestrel keywords track" is running. If it is not, delete ${p.join(home, 'track.lock')}.',
      );
    }

    final quiet = args['quiet'] as bool;
    final client = KestrelHttpClient(
      inner: context.httpClient(),
      sleep: context.sleep,
      cache: FileHttpCache(p.join(home, 'cache', 'http')),
    );
    final db = openDatabase(config);
    try {
      await db.syncApps(config.apps);
      final report = await RankTracker(
        db: db,
        sources: {
          Channel.appStore: AppStoreSource(client, cacheFor: const Duration(hours: 6)),
          Channel.googlePlay: GooglePlaySource(client, cacheFor: const Duration(hours: 6)),
        },
        onProgress: quiet ? null : (m) => context.err.writeln(m),
      ).run(apps, config.countries);

      if (args['json'] as bool) {
        context.out.writeln(const JsonEncoder.withIndent('  ').convert(report.toJson()));
      } else {
        _printTable(report);
      }
      for (final e in report.errors) {
        context.err.writeln('Failed: $e');
      }
      runSummary.add(
        '${report.results.length} ranking(s) on ${report.day}'
        '${report.errors.isEmpty ? '' : ', ${report.errors.length} search(es) failed'}',
      );
      return report.results.isEmpty && report.errors.isNotEmpty ? ExitCode.failure : ExitCode.ok;
    } finally {
      await db.close();
      client.close();
      await lock.release();
    }
  }

  void _printTable(TrackReport report) {
    final out = context.out..writeln('Rankings on ${report.day}');
    if (report.results.isEmpty) return;
    final rows = [
      ['App', 'Keyword', 'Country', 'Store', 'Position', 'Change'],
      for (final r in report.results)
        [
          r.appId,
          r.keyword,
          r.country.toUpperCase(),
          r.channel.label,
          r.position?.toString() ?? '>${r.searchedDepth}',
          _change(r),
        ],
    ];
    final widths = [
      for (var i = 0; i < rows.first.length; i++) rows.map((r) => r[i].length).reduce((a, b) => a > b ? a : b),
    ];
    for (final row in rows) {
      out.writeln([for (var i = 0; i < row.length; i++) row[i].padRight(widths[i])].join('  ').trimRight());
    }
  }

  static String _change(RankResult r) {
    if (!r.hadPrevious) return 'new';
    final change = r.change;
    if (change != null) return change == 0 ? '=' : (change > 0 ? '+$change' : '$change');
    if (r.position == null && r.previousPosition == null) return '=';
    return r.position == null ? 'dropped out' : 'entered';
  }
}

class _Lock {
  _Lock(this.file);

  final File file;

  static Future<_Lock?> acquire(File file, Duration staleAfter) async {
    await file.parent.create(recursive: true);
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await file.create(exclusive: true);
        await file.writeAsString('$pid ${DateTime.now().toUtc().toIso8601String()}\n');
        return _Lock(file);
      } on FileSystemException {
        final modified = await file.lastModified().catchError((Object _) => DateTime.now());
        if (DateTime.now().difference(modified) < staleAfter) return null;
        await file.delete().catchError((Object _) => file);
      }
    }
    return null;
  }

  Future<void> release() async {
    if (await file.exists()) await file.delete();
  }
}
