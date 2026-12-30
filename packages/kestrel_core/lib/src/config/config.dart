import 'package:meta/meta.dart';

/// How an app makes money.
enum BusinessModel { paid, free }

/// Revenue streams of a free app.
enum Monetization { ads, subscription }

/// The parsed contents of `kestrel.yaml`.
///
/// See docs/ARCHITECTURE.md, section Configuration.
@immutable
class KestrelConfig {
  const KestrelConfig({
    required this.reportCurrency,
    required this.countries,
    required this.apps,
    this.appStoreProviderToken,
    this.website,
    this.storage = const StorageConfig(),
  });

  /// ISO 4217 code that every revenue figure is converted to, like `BRL`.
  final String reportCurrency;

  /// ISO 3166-1 alpha-2 country codes in lower case, like `br` and `us`.
  final List<String> countries;

  final List<AppConfig> apps;

  /// The `pt` value of App Store campaign links: your account's provider
  /// token, shown by App Store Connect's campaign link generator. Not a
  /// secret: it is part of every public campaign link.
  final String? appStoreProviderToken;

  final WebsiteConfig? website;
  final StorageConfig storage;

  KestrelConfig copyWith({
    String? reportCurrency,
    List<String>? countries,
    List<AppConfig>? apps,
    WebsiteConfig? website,
  }) => KestrelConfig(
    reportCurrency: reportCurrency ?? this.reportCurrency,
    countries: countries ?? this.countries,
    apps: apps ?? this.apps,
    appStoreProviderToken: appStoreProviderToken,
    website: website ?? this.website,
    storage: storage,
  );

  AppConfig? appById(String id) {
    for (final app in apps) {
      if (app.id == id) return app;
    }
    return null;
  }
}

/// One app tracked by Kestrel.
@immutable
class AppConfig {
  const AppConfig({
    required this.id,
    required this.name,
    required this.model,
    this.monetization = const {},
    this.appStoreId,
    this.appStoreSku,
    this.playPackage,
    this.admobAppIds = const [],
    this.ga4Property,
    this.seeds = const [],
    this.track = const [],
    this.about,
    this.githubRepo,
  });

  /// Stable identifier in kebab case, used in commands and storage.
  final String id;
  final String name;
  final BusinessModel model;

  /// Only set for free apps.
  final Set<Monetization> monetization;

  /// Numeric App Store id, kept as a string.
  final String? appStoreId;

  /// The SKU set in App Store Connect. Sales reports name in-app purchases
  /// by their app's SKU, so this links them to the app. Kestrel also learns
  /// it from the app's own rows in the reports.
  final String? appStoreSku;

  /// Google Play package name, like `com.example.app`.
  final String? playPackage;

  final List<String> admobAppIds;
  final String? ga4Property;

  /// Starting keywords for research.
  final List<String> seeds;

  /// Keywords whose ranking is recorded every day by `kestrel keywords
  /// track`, normalized.
  final List<String> track;

  /// What the app is, in the developer's words: the context for drafting
  /// replies to reviews.
  final String? about;

  /// Where the app's issues live on GitHub, as `owner/repo`.
  final String? githubRepo;

  AppConfig copyWith({List<String>? track}) => AppConfig(
    id: id,
    name: name,
    model: model,
    monetization: monetization,
    appStoreId: appStoreId,
    appStoreSku: appStoreSku,
    playPackage: playPackage,
    admobAppIds: admobAppIds,
    ga4Property: ga4Property,
    seeds: seeds,
    track: track ?? this.track,
    about: about,
    githubRepo: githubRepo,
  );

  bool get onAppStore => appStoreId != null;
  bool get onGooglePlay => playPackage != null;
}

@immutable
class WebsiteConfig {
  const WebsiteConfig({
    this.searchConsoleProperty,
    this.sitemap,
    this.draftsDir,
    this.draftTemplate,
    this.postsDirs = const [],
  });

  /// Like `sc-domain:example.com` or `https://example.com/`.
  final String? searchConsoleProperty;

  /// The address of the website's sitemap, like
  /// `https://example.com/sitemap.xml`. With it, `kestrel daily` submits the
  /// sitemap to Google when it changes and checks which pages are indexed.
  final String? sitemap;

  /// Where `kestrel content draft` saves drafts, relative to kestrel.yaml.
  /// Defaults to [defaultDraftsDir].
  final String? draftsDir;

  /// A Markdown file `kestrel content draft` fills in instead of Kestrel's
  /// own outline, relative to kestrel.yaml. See `fillDraftTemplate`.
  final String? draftTemplate;

  /// Folders with the website's Markdown posts, relative to kestrel.yaml, so
  /// suggestions skip what is already written.
  final List<String> postsDirs;

  static const defaultDraftsDir = 'content/drafts';
}

@immutable
class StorageConfig {
  const StorageConfig({this.databasePath, this.rawResponseRetentionDays = defaultRawResponseRetentionDays});

  static const defaultRawResponseRetentionDays = 30;

  /// Overrides the default `~/.kestrel/kestrel.db` when set.
  final String? databasePath;

  /// How long raw responses from external services are kept. 0 keeps none.
  final int rawResponseRetentionDays;
}
