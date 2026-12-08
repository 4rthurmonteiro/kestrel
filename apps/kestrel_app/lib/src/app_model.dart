import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:kestrel_core/kestrel_core.dart';

/// What a finished job has to say.
@immutable
class JobOutcome {
  const JobOutcome(this.message, {this.errors = const [], this.failed = false});

  final String message;
  final List<String> errors;
  final bool failed;
}

/// The config and the running job, shared by the app's pages.
class AppModel extends ChangeNotifier {
  AppModel({required this.db, required this.configPath, required this.jobs, this._config});

  final KestrelDatabase db;
  final String configPath;
  final KeywordJobs jobs;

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

  /// Stops the job after the keyword it is on.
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

/// [e] for people: config problems without file paths and line numbers.
String describeError(Object e) => e is ConfigException
    ? e.issues.map((i) => '${i.path.replaceFirst(RegExp(r'^apps\[\d+\]\.?'), '')}: ${i.message}').join('\n')
    : '$e';
