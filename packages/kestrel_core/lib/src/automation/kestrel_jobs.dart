import 'dart:io';

import 'package:drift/drift.dart';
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
import '../website/index_monitor.dart';
import '../website/search_console_report.dart';
import '../website/sitemap.dart';
import '../sources/google_apis/search_console_client.dart';
import '../currency/exchange_rates.dart';
import '../auth/access_tokens.dart';
import '../paths.dart';
import '../performance/performance_sync_job.dart';
import '../performance/review_replies.dart';
import '../sources/app_store_connect/app_store_connect_client.dart';
import '../sources/google_play_console/google_play_review_replies.dart';
import '../sources/source.dart';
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

  /// Sends the website's sitemap to Google. With [onlyIfChanged], does
  /// nothing when its pages and dates are the ones sent last time.
  Future<SitemapSubmission> submitSitemap(KestrelConfig config, {bool onlyIfChanged = false, DateTime? now}) async {
    final (property, sitemap) = _website(config);
    final pages = await SitemapReader(client).read(sitemap);
    final hash = sitemapHash(pages);
    if (onlyIfChanged) {
      final last = await (db.select(
        db.sitemapSubmissions,
      )..where((s) => s.property.equals(property) & s.sitemap.equals('$sitemap'))).getSingleOrNull();
      if (last?.contentHash == hash) {
        return SitemapSubmission(sitemap: sitemap, pages: pages.length, submitted: false);
      }
    }
    await (await _searchConsole(property, SearchConsoleClient.writeScope)).submitSitemap(sitemap);
    await db
        .into(db.sitemapSubmissions)
        .insertOnConflictUpdate(
          SitemapSubmissionsCompanion.insert(
            property: property,
            sitemap: '$sitemap',
            contentHash: hash,
            submittedAt: now ?? DateTime.now(),
          ),
        );
    return SitemapSubmission(sitemap: sitemap, pages: pages.length, submitted: true);
  }

  /// Asks Google which pages of the website's sitemap are indexed.
  Future<IndexReport> checkIndexing(
    KestrelConfig config, {
    Duration grace = IndexMonitor.defaultGrace,
    int limit = IndexMonitor.defaultLimit,
    bool all = false,
    DateTime? now,
    void Function(String message)? onProgress,
  }) async {
    final (property, sitemap) = _website(config);
    return IndexMonitor(
      db: db,
      sitemaps: SitemapReader(client),
      searchConsole: await _searchConsole(property, SearchConsoleClient.readScope),
    ).run(sitemap, grace: grace, limit: limit, all: all, now: now, onProgress: onProgress);
  }

  (String, Uri) _website(KestrelConfig config) {
    final property = config.website?.searchConsoleProperty;
    final sitemap = config.website?.sitemap;
    if (property == null || sitemap == null) {
      throw SourceException(
        SearchConsoleClient.name,
        'website needs search_console_property and sitemap in kestrel.yaml, '
        'like sc-domain:example.com and https://example.com/sitemap.xml.',
      );
    }
    return (property, Uri.parse(sitemap));
  }

  Future<SearchConsoleClient> _searchConsole(String property, String scope) async {
    const key = 'search_console.service_account_path';
    const name = SearchConsoleClient.name;
    final path = await credentials.read(key);
    if (path == null || path.isEmpty) throw SourceException(name, 'missing $key in ${credentials.location}.');
    final file = File(expandHome(path.reveal(), environment: environment));
    if (!await file.exists()) throw SourceException(name, 'the file in $key does not exist.');
    return SearchConsoleClient(
      client: client,
      property: property,
      tokens: ServiceAccountTokens(keyFileJson: await file.readAsString(), scopes: [scope], client: client),
    );
  }

  /// Posts [text] as the developer's reply to [review] in its store and
  /// saves it, replacing the reply the review had.
  Future<void> replyToReview(KestrelConfig config, ReviewRow review, String text) async {
    final reply = text.trim();
    final store = review.channel.label;
    if (reply.isEmpty) throw SourceException(store, 'the reply is empty.');
    if (!ReviewReplies.canReply(review)) {
      throw SourceException(store, 'reviews with only stars cannot be answered.');
    }
    final limit = ReviewReplies.limitFor(review.channel);
    if (reply.length > limit) {
      throw SourceException(store, 'the reply has ${reply.length} characters; $store takes $limit.');
    }
    final app = config.appById(review.appId);
    if (app == null) throw SourceException(store, 'the app ${review.appId} is not in the config.');

    Future<String> secret(String key) async {
      final value = await credentials.read(key);
      if (value == null || value.isEmpty) {
        throw SourceException(store, 'missing $key in ${credentials.location}. Connect $store in Settings.');
      }
      return value.reveal();
    }

    Future<String> file(String key) async {
      final f = File(expandHome(await secret(key), environment: environment));
      if (!await f.exists()) throw SourceException(store, 'the file in $key does not exist.');
      return f.readAsString();
    }

    switch (review.channel) {
      case Channel.googlePlay:
        final package = app.playPackage;
        if (package == null) throw SourceException(store, '${app.name} has no Google Play package.');
        await GooglePlayReviewReplies(
          client: client,
          tokens: ServiceAccountTokens(
            keyFileJson: await file('google_play.service_account_path'),
            scopes: const [GooglePlayReviewReplies.scope],
            client: client,
          ),
        ).reply(package, review.reviewId, reply);
      case Channel.appStore:
        await AppStoreConnectClient(
          client,
          AppStoreConnectTokens(
            issuerId: await secret('app_store_connect.issuer_id'),
            keyId: await secret('app_store_connect.key_id'),
            privateKeyPem: await file('app_store_connect.private_key_path'),
          ),
        ).respondToReview(review.reviewId, reply);
      case Channel.google:
        throw SourceException(store, 'has no reviews.');
    }
    await db.saveReviewReply(review, reply);
  }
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
