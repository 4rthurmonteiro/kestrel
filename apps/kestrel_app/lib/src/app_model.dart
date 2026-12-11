import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:kestrel_core/kestrel_core.dart';

import 'reply_drafter.dart';

/// What a finished job has to say.
@immutable
class JobOutcome {
  const JobOutcome(this.message, {this.errors = const [], this.notes = const [], this.failed = false});

  final String message;
  final List<String> errors;

  /// Things worth knowing that are not problems.
  final List<String> notes;
  final bool failed;
}

/// The config and the running job, shared by the app's pages.
class AppModel extends ChangeNotifier {
  AppModel({
    required this.db,
    required this.configPath,
    required this.jobs,
    this._config,
    this.replyDrafter = const AppleIntelligenceDrafter(),
    this.openUrl = openInBrowser,
  });

  final KestrelDatabase db;
  final String configPath;
  final KestrelJobs jobs;

  /// Writes the first draft of a reply to a review.
  final ReplyDrafter replyDrafter;

  /// Opens a web page in the default browser.
  final Future<void> Function(Uri url) openUrl;

  static const defaultConfig = KestrelConfig(reportCurrency: 'BRL', countries: ['br', 'us'], apps: []);

  KestrelConfig? _config;

  KestrelConfig get config => _config ?? defaultConfig;

  /// Goes up when the database may have new data, so pages reload.
  int get revision => _revision;
  int _revision = 0;

  /// The running job's name, or null.
  String? get job => _job;
  String? _job;

  String get progress => _progress;
  String _progress = '';

  bool get cancelling => _cancelling;
  bool _cancelling = false;

  /// How the last job ended, until dismissed.
  JobOutcome? get outcome => _outcome;
  JobOutcome? _outcome;

  bool _disposed = false;

  /// Applies [change] to the config on disk, which may have been edited since
  /// it was loaded, and saves it. Throws [ConfigException] when invalid.
  Future<void> updateConfig(KestrelConfig Function(KestrelConfig) change) async {
    final current = await File(configPath).exists() ? await const ConfigParser().parseFile(configPath) : defaultConfig;
    _config = await const ConfigWriter().save(configPath, change(current));
    await db.syncApps(config.apps);
    _revision++;
    _notify();
  }

  Future<void> research({
    required AppConfig app,
    required List<String> seeds,
    required List<String> countries,
    required List<Channel> channels,
    required int limit,
  }) => _run('Researching keywords', () async {
    final report = await jobs.research(
      seeds: seeds,
      countries: countries,
      channels: channels,
      config: config,
      app: app,
      expander: KeywordExpander(maxKeywords: limit),
      onProgress: _onProgress,
      isCancelled: () => _cancelling,
    );
    return JobOutcome(
      '${_cancelling ? 'Research stopped' : 'Research finished'}: ${_count(report.results.length, 'keyword')}.',
      errors: [for (final e in report.errors) '$e'],
      failed: report.results.isEmpty && report.errors.isNotEmpty,
    );
  });

  Future<void> track(AppConfig app) => _run('Updating rankings', () async {
    final report = await jobs.track(config, [app], onProgress: _onProgress, isCancelled: () => _cancelling);
    return JobOutcome(
      '${_cancelling ? 'Rankings stopped' : 'Rankings updated'}: ${_count(report.results.length, 'ranking')}.',
      errors: [for (final e in report.errors) '$e'],
      failed: report.results.isEmpty && report.errors.isNotEmpty,
    );
  });

  /// Downloads the last [days] days from every connected service.
  Future<void> sync(int days) => _run('Syncing', () async {
    final report = await jobs.sync(
      config,
      SyncWindow.lastDays(config.apps, days),
      onProgress: _onProgress,
      isCancelled: () => _cancelling,
    );
    final skipped = [for (final s in report.skipped) '${s.service} was skipped: ${s.reason}'];
    if (report.outcomes.isEmpty && !_cancelling) {
      return JobOutcome(
        skipped.isEmpty
            ? 'Nothing to sync. Add an app or website in Settings.'
            : 'Nothing is connected yet. Connect a service in Settings.',
        notes: skipped,
        failed: true,
      );
    }
    final rows = report.outcomes.fold(0, (sum, o) => sum + (o.result?.rows ?? 0));
    return JobOutcome(
      report.allFailed ? 'Sync failed.' : '${_cancelling ? 'Sync stopped' : 'Sync finished'}: ${_count(rows, 'row')}.',
      errors: [
        for (final o in report.outcomes)
          if (!o.ok) '${o.name}: ${o.error}',
      ],
      notes: [
        for (final o in report.outcomes)
          for (final n in o.result?.notes ?? const <String>[]) '${o.name}: $n',
        ...skipped,
        if (report.unconverted > 0)
          '${_count(report.unconverted, 'revenue row')} could not be converted to ${config.reportCurrency}: '
              'the ECB has no rate for the currency yet.',
      ],
      failed: report.allFailed,
    );
  });

  /// Posts [text] as the reply to [review] in its store. Throws when the
  /// store refuses it; the review keeps its old reply then.
  Future<void> replyToReview(ReviewRow review, String text) async {
    await jobs.replyToReview(config, review, text);
    _revision++;
    _notify();
  }

  /// Stops the job after the keyword or service it is on.
  void cancelJob() {
    _cancelling = true;
    _notify();
  }

  void dismissOutcome() {
    _outcome = null;
    _notify();
  }

  Future<void> _run(String name, Future<JobOutcome> Function() body) async {
    if (_job != null) return;
    _job = name;
    _progress = '';
    _cancelling = false;
    _outcome = null;
    _notify();
    try {
      _outcome = await body();
    } on Object catch (e) {
      _outcome = JobOutcome('$name failed.', errors: ['$e'], failed: true);
    }
    _job = null;
    _revision++;
    _notify();
  }

  void _onProgress(String message) {
    _progress = message;
    _notify();
  }

  static String _count(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelling = true;
    super.dispose();
  }
}

/// Opens [url] with the system: the app is not sandboxed.
Future<void> openInBrowser(Uri url) async {
  final command = Platform.isMacOS ? 'open' : (Platform.isWindows ? 'explorer' : 'xdg-open');
  await Process.run(command, ['$url']);
}

/// [e] for people: config problems without file paths and line numbers.
String describeError(Object e) => e is ConfigException
    ? e.issues.map((i) => '${i.path.replaceFirst(RegExp(r'^apps\[\d+\]\.?'), '')}: ${i.message}').join('\n')
    : '$e';
