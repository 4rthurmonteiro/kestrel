import 'dart:io';

import 'package:path/path.dart' as p;

import '../config/config.dart';
import '../credentials/credential_store.dart';
import '../http/kestrel_http_client.dart';
import '../model.dart';
import '../sources/app_store/app_store_source.dart';
import '../sources/google/google_autocomplete_source.dart';
import '../sources/google_play/google_play_source.dart';
import '../storage/database.dart';
import '../tracking/rank_tracker.dart';
import '../website/search_console_report.dart';
import '../currency/exchange_rates.dart';
import '../performance/performance_sync_job.dart';
import '../performance/sync.dart';
import '../research/expansion.dart';
import '../research/keyword_research.dart';
import '../research/official_popularity.dart';
import '../research/official_sources.dart';

/// Keyword research, rank tracking and performance sync with the real
/// sources, shared by the CLI and the desktop app.
class KestrelJobs {
  KestrelJobs({
    required this.db,
    required this.client,
    required this.credentials,
    required this.home,
    this.environment,
  });

  final KestrelDatabase db;
  final KestrelHttpClient client;
  final CredentialStore credentials;

  /// The Kestrel home directory, where the tracking lock lives.
  final String home;
  final Map<String, String>? environment;

  /// Researches [seeds] and saves the results. [onNote] is told about each
  /// official popularity service that is not used. When [isCancelled]
  /// returns true, the run stops early and reports what it has.
  Future<ResearchReport> research({
    required List<String> seeds,
    required List<String> countries,
    List<Channel> channels = Channel.values,
    KestrelConfig? config,
    AppConfig? app,
    KeywordExpander expander = const KeywordExpander(),
    bool useOfficial = true,
    void Function(String message)? onProgress,
    void Function(String note)? onNote,
    bool Function()? isCancelled,
  }) async {
    if (config != null) await db.syncApps(config.apps);
    // The website's Search Console data, for Google keywords.
    final property = config?.website?.searchConsoleProperty;
    final websiteSearch = <String, SearchConsoleReport>{};
    if (property != null && channels.contains(Channel.google)) {
      for (final country in countries) {
        final report = await SearchConsoleReport.recent(db, property, country: country);
        if (report != null) websiteSearch[country] = report;
      }
    }
    var official = const <Channel, PopularitySource>{};
    if (useOfficial && (channels.contains(Channel.appStore) || channels.contains(Channel.google))) {
      final built = await OfficialPopularitySources.build(credentials, client, environment: environment);
      official = built.sources;
      if (onNote != null) built.notes.forEach(onNote);
    }
    final appStore = AppStoreSource(client);
    final play = GooglePlaySource(client);
    return KeywordResearch(
      db: db,
      autocomplete: {
        Channel.appStore: appStore,
        Channel.googlePlay: play,
        Channel.google: GoogleAutocompleteSource(client),
      },
      search: {Channel.appStore: appStore, Channel.googlePlay: play},
      official: official,
      onProgress: onProgress,
      isCancelled: isCancelled,
    ).run(
      ResearchRequest(
        seeds: seeds,
        countries: countries,
        channels: channels,
        app: app,
        expander: expander,
        websiteSearch: websiteSearch,
      ),
    );
  }

  /// Records today's rankings of [apps]. Throws [TrackLockedException] when
  /// another run, here or in the CLI, has not finished.
  Future<TrackReport> track(
    KestrelConfig config,
    List<AppConfig> apps, {
    void Function(String message)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final lock = await TrackLock.acquire(home);
    try {
      await db.syncApps(config.apps);
      return await RankTracker(
        db: db,
        sources: {
          Channel.appStore: AppStoreSource(client, cacheFor: const Duration(hours: 6)),
          Channel.googlePlay: GooglePlaySource(client, cacheFor: const Duration(hours: 6)),
        },
        onProgress: onProgress,
        isCancelled: isCancelled,
      ).run(apps, config.countries);
    } finally {
      await lock.release();
    }
  }

  /// Downloads performance data from every configured service for [window],
  /// and the website's search data unless [website] is false. When
  /// [isCancelled] returns true, it stops after the service it is on.
  Future<SyncReport> sync(
    KestrelConfig config,
    SyncWindow window, {
    bool website = true,
    void Function(String message)? onProgress,
    bool Function()? isCancelled,
  }) async => PerformanceSyncJob(
    db: db,
    syncs: await ConfiguredSyncs.build(config, credentials, client, environment: environment, website: website),
    converter: CurrencyConverter(db: db, source: EcbRateSource(client)),
    reportCurrency: config.reportCurrency,
  ).run(window, onProgress: onProgress, isCancelled: isCancelled);
}

class TrackLockedException implements Exception {
  TrackLockedException(this.path);

  final String path;

  @override
  String toString() => 'Another "kestrel keywords track" is running. If it is not, delete $path.';
}

/// Stops two tracking runs from overlapping.
class TrackLock {
  TrackLock._(this._file);

  final File _file;

  /// A lock older than this is left over from a run that crashed.
  static const staleAfter = Duration(hours: 2);

  static Future<TrackLock> acquire(String home) async {
    final file = File(p.join(home, 'track.lock'));
    await file.parent.create(recursive: true);
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await file.create(exclusive: true);
        await file.writeAsString('$pid ${DateTime.now().toUtc().toIso8601String()}\n');
        return TrackLock._(file);
      } on FileSystemException {
        final modified = await file.lastModified().catchError((Object _) => DateTime.now());
        final stale = DateTime.now().difference(modified) >= staleAfter || await _ownerIsGone(file);
        if (!stale) break;
        await file.delete().catchError((Object _) => file);
      }
    }
    throw TrackLockedException(file.path);
  }

  /// Whether the process named in the lock has ended, like a desktop app
  /// that was quit in the middle of a run. False when unsure.
  static Future<bool> _ownerIsGone(File file) async {
    if (Platform.isWindows) return false;
    try {
      final owner = int.tryParse((await file.readAsString()).split(' ').first);
      if (owner == null) return false;
      return (await Process.run('ps', ['-p', '$owner'])).exitCode == 1;
    } on Exception {
      return false;
    }
  }

  Future<void> release() async {
    if (await _file.exists()) await _file.delete();
  }
}
