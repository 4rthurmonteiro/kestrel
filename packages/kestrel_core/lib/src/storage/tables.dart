import 'package:drift/drift.dart';

import '../model.dart';

/// Columns for daily rows, stored as `YYYY-MM-DD` text. See [dayKey].
mixin _Daily on Table {
  TextColumn get day => text().withLength(min: 10, max: 10)();
}

/// The apps from `kestrel.yaml`, mirrored so history can reference them.
@DataClassName('AppRow')
class Apps extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get model => text()();
  TextColumn get appStoreId => text().nullable()();
  TextColumn get playPackage => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A keyword in one country and one channel.
@DataClassName('KeywordRow')
class Keywords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get keyword => text()();
  TextColumn get country => text().withLength(min: 2, max: 2)();
  TextColumn get channel => textEnum<Channel>()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {keyword, country, channel},
  ];
}

/// Popularity, difficulty and opportunity of a keyword per day.
@DataClassName('KeywordSnapshotRow')
class KeywordSnapshots extends Table with _Daily {
  IntColumn get keywordId => integer().references(Keywords, #id, onDelete: KeyAction.cascade)();
  IntColumn get popularity => integer().nullable()();
  TextColumn get popularityType => textEnum<MetricType>().nullable()();
  IntColumn get difficulty => integer().nullable()();
  IntColumn get opportunity => integer().nullable()();

  /// Kestrel's autocomplete estimate, kept when [popularity] is official so
  /// the estimate can be calibrated against it. Added in v7.
  IntColumn get estimatedPopularity => integer().nullable()();

  /// Google Ads Keyword Planner average monthly searches. Added in v7.
  IntColumn get searchVolume => integer().nullable()();

  @override
  Set<Column> get primaryKey => {keywordId, day};
}

/// Position of an app for a keyword per day. A null position means not
/// ranked within the first [searchedDepth] results.
@DataClassName('RankingRow')
class Rankings extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  IntColumn get keywordId => integer().references(Keywords, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer().nullable()();

  /// How many results were checked. Google Play search shows fewer than the
  /// App Store, so "not ranked" means "not in the first N". Added in v3.
  IntColumn get searchedDepth => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, keywordId, day};

  @override
  List<String> get customConstraints => ['CHECK (position IS NULL OR position BETWEEN 1 AND 200)'];
}

/// The top search results for a keyword per day.
@DataClassName('CompetitorRow')
class Competitors extends Table with _Daily {
  IntColumn get keywordId => integer().references(Keywords, #id, onDelete: KeyAction.cascade)();
  IntColumn get rank => integer()();
  TextColumn get storeAppId => text()();
  TextColumn get title => text()();
  TextColumn get developer => text().nullable()();
  IntColumn get ratingsCount => integer().nullable()();
  RealColumn get rating => real().nullable()();

  @override
  Set<Column> get primaryKey => {keywordId, day, rank};
}

/// Raw responses from external services, kept for a limited time to
/// recompute metrics after a formula change and to debug a source.
@DataClassName('RawResponseRow')
class RawResponses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => text()();
  TextColumn get requestKey => text()();
  IntColumn get statusCode => integer()();
  TextColumn get body => text()();
  DateTimeColumn get fetchedAt => dateTime()();
}

/// How a keyword relates to an app, as decided by the user. Applies in every
/// country and channel. Keywords marked irrelevant are hidden from
/// opportunity lists.
@DataClassName('KeywordRelevanceRow')
class KeywordRelevances extends Table {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get keyword => text()();
  TextColumn get relevance => textEnum<Relevance>()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {appId, keyword};
}

/// A change to an app's store listing (title, subtitle, keywords...), to
/// compare rankings before and after it. Added in v3.
@DataClassName('MetadataChangeRow')
class MetadataChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();

  /// The store where the change went live.
  TextColumn get channel => textEnum<Channel>()();

  /// The day the change went live, `YYYY-MM-DD`.
  TextColumn get day => text().withLength(min: 10, max: 10)();

  /// What changed, in the user's words.
  TextColumn get note => text()();
  DateTimeColumn get createdAt => dateTime()();
}

// Performance tables, added in v4. Amounts are integer micros (1 unit of
// currency = 1,000,000) so sums never drift. Every revenue amount keeps its
// original currency; converted columns hold the same amount in the report
// currency named next to them, filled by `kestrel sync`.

/// Store funnel per app, store, day, country and traffic source. An empty
/// [source] is the total over every source.
@DataClassName('StoreMetricRow')
class StoreMetrics extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get channel => textEnum<Channel>()();
  TextColumn get country => text().withLength(min: 2, max: 2)();
  TextColumn get source => text().withDefault(const Constant(''))();
  IntColumn get impressions => integer().nullable()();
  IntColumn get pageViews => integer().nullable()();
  IntColumn get downloads => integer().nullable()();

  /// Every new install, store listing or not. Google Play only.
  IntColumn get installs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, channel, day, country, source};
}

/// Store sales per app, store, day, country, kind and customer currency.
@DataClassName('RevenueRow')
class Revenues extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get channel => textEnum<Channel>()();
  TextColumn get country => text().withLength(min: 2, max: 2)();
  TextColumn get kind => textEnum<RevenueKind>()();

  /// Currency the customer paid in.
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  IntColumn get units => integer().withDefault(const Constant(0))();

  /// What customers paid, in [currency].
  IntColumn get grossMicros => integer()();

  /// What the developer receives after store fees, in [proceedsCurrency].
  IntColumn get proceedsMicros => integer().nullable()();
  TextColumn get proceedsCurrency => text().nullable()();

  /// Whether [proceedsMicros] is the store's figure or an estimate.
  TextColumn get proceedsType => textEnum<MetricType>().nullable()();

  TextColumn get reportCurrency => text().nullable()();
  IntColumn get grossConvertedMicros => integer().nullable()();
  IntColumn get proceedsConvertedMicros => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, channel, day, country, kind, currency};
}

/// AdMob estimated earnings and impressions per app, day and country.
@DataClassName('AdRevenueRow')
class AdRevenues extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get country => text().withLength(min: 2, max: 2)();
  IntColumn get earningsMicros => integer()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  IntColumn get impressions => integer().withDefault(const Constant(0))();
  TextColumn get reportCurrency => text().nullable()();
  IntColumn get earningsConvertedMicros => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, day, country};
}

/// Subscription counts per app, store, day and country. A null count means
/// the store does not report it.
@DataClassName('SubscriptionMetricRow')
class SubscriptionMetrics extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get channel => textEnum<Channel>()();
  TextColumn get country => text().withLength(min: 2, max: 2)();
  IntColumn get activePaid => integer().nullable()();
  IntColumn get activeTrial => integer().nullable()();
  IntColumn get newPaid => integer().nullable()();
  IntColumn get newTrial => integer().nullable()();
  IntColumn get trialConverted => integer().nullable()();
  IntColumn get cancelled => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, channel, day, country};
}

/// Active users per app and day, from GA4. [mau] is GA4's 28-day count.
@DataClassName('EngagementRow')
class Engagements extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  IntColumn get dau => integer().nullable()();
  IntColumn get wau => integer().nullable()();
  IntColumn get mau => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, day};
}

/// Users of a first-open cohort still active N days later, from GA4.
@DataClassName('RetentionRow')
class Retentions extends Table {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get cohortDay => text().withLength(min: 10, max: 10)();
  IntColumn get cohortSize => integer()();
  IntColumn get day1 => integer().nullable()();
  IntColumn get day7 => integer().nullable()();
  IntColumn get day30 => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, cohortDay};
}

/// `first_open` events per app, day, source, medium and campaign, from GA4.
@DataClassName('AcquisitionRow')
class Acquisitions extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get source => text()();
  TextColumn get medium => text()();
  TextColumn get campaign => text()();
  IntColumn get firstOpens => integer()();

  @override
  Set<Column> get primaryKey => {appId, day, source, medium, campaign};
}

/// ECB reference rates: units of [currency] per euro, per publishing day.
@DataClassName('ExchangeRateRow')
class ExchangeRates extends Table with _Daily {
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  RealColumn get perEuro => real()();

  @override
  Set<Column> get primaryKey => {day, currency};
}

/// Report files already imported, so a sync skips unchanged ones.
@DataClassName('ImportedFileRow')
class ImportedFiles extends Table {
  TextColumn get source => text()();
  TextColumn get name => text()();

  /// Changes when the file changes, like a Cloud Storage generation.
  TextColumn get version => text()();
  DateTimeColumn get importedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {source, name};
}

/// A marketing campaign of an app and the tracked store links made for it.
/// The name is the App Store campaign token (`ct`) and the Google Play
/// `utm_campaign`, so results from both stores join on it.
@DataClassName('CampaignRow')
class Campaigns extends Table {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 40)();

  /// `utm_source` and `utm_medium` of the Google Play link.
  TextColumn get source => text()();
  TextColumn get medium => text()();
  TextColumn get note => text().nullable()();
  TextColumn get appStoreUrl => text().nullable()();
  TextColumn get googlePlayUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {appId, name};
}

/// Results of one campaign in one store on one day. App Store rows come
/// from App Store Connect detailed analytics reports; Google Play rows from
/// GA4 first-user campaign attribution. Campaigns seen in reports are kept
/// even when Kestrel did not make their links.
@DataClassName('CampaignResultRow')
class CampaignResults extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get campaign => text()();
  TextColumn get channel => textEnum<Channel>()();
  IntColumn get pageViews => integer().nullable()();

  /// First-time downloads on the App Store, first opens on Google Play.
  IntColumn get downloads => integer().nullable()();

  /// Revenue from users the campaign acquired, as the service reports it.
  IntColumn get revenueMicros => integer().nullable()();
  TextColumn get currency => text().nullable()();
  TextColumn get reportCurrency => text().nullable()();
  IntColumn get revenueConvertedMicros => integer().nullable()();

  @override
  Set<Column> get primaryKey => {appId, campaign, channel, day};
}

/// Google Search Console results for the website, per query, page, country
/// and day. Search Console leaves out anonymized queries, so totals here
/// are lower than the property's own totals.
@DataClassName('SearchQueryRow')
class SearchQueries extends Table with _Daily {
  /// The Search Console property, like `sc-domain:example.com`.
  TextColumn get property => text()();
  TextColumn get query => text()();
  TextColumn get page => text()();

  /// Two letters, lowercase. Empty when Search Console does not know it.
  TextColumn get country => text()();
  IntColumn get impressions => integer()();
  IntColumn get clicks => integer()();

  /// Average position of the page for the query, 1 is the top.
  RealColumn get position => real()();

  @override
  Set<Column> get primaryKey => {property, day, query, page, country};
}

/// Customer reviews from the stores, one row per review. Both stores let a
/// customer edit a review, which replaces its row.
@DataClassName('ReviewRow')
class Reviews extends Table with _Daily {
  TextColumn get appId => text().references(Apps, #id, onDelete: KeyAction.cascade)();
  TextColumn get channel => textEnum<Channel>()();

  /// The store's id of the review.
  TextColumn get reviewId => text()();

  /// 1 to 5 stars.
  IntColumn get rating => integer()();
  TextColumn get title => text().nullable()();

  /// Null on Google Play when the customer only gave stars.
  TextColumn get body => text().nullable()();

  /// App Store only.
  TextColumn get author => text().nullable()();

  /// Two letters, lowercase. App Store only.
  TextColumn get country => text().nullable()();

  /// Two letters. Google Play only.
  TextColumn get language => text().nullable()();

  /// The app version reviewed. Google Play only.
  TextColumn get version => text().nullable()();

  /// The developer's answer.
  TextColumn get reply => text().nullable()();

  @override
  Set<Column> get primaryKey => {appId, channel, reviewId};
}

/// Impressions and clicks of the website's pages inside Google's generative
/// AI features, like AI Overviews and AI Mode, per page, country and day.
@DataClassName('AiSearchPageRow')
class AiSearchPages extends Table with _Daily {
  /// The Search Console property, like `sc-domain:example.com`.
  TextColumn get property => text()();
  TextColumn get page => text()();

  /// Two letters, lowercase. Empty when Search Console does not know it.
  TextColumn get country => text()();
  IntColumn get impressions => integer()();
  IntColumn get clicks => integer()();

  @override
  Set<Column> get primaryKey => {property, day, page, country};
}

/// What Google last said about each page of the website's sitemap.
@DataClassName('PageIndexRow')
class PageIndexStatuses extends Table {
  TextColumn get property => text()();
  TextColumn get url => text()();

  /// When the page appeared: the earliest of its sitemap dates and the
  /// first time Kestrel saw it.
  DateTimeColumn get knownSince => dateTime()();

  /// Null until Google was asked about the page.
  DateTimeColumn get checkedAt => dateTime().nullable()();

  /// Google's verdict, like `PASS` or `NEUTRAL`.
  TextColumn get verdict => text().nullable()();

  /// Google's explanation, like "Crawled - currently not indexed".
  TextColumn get coverage => text().nullable()();
  DateTimeColumn get lastCrawlAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {property, url};
}

/// The last time each sitemap was sent to Google, and what it held.
@DataClassName('SitemapSubmissionRow')
class SitemapSubmissions extends Table {
  TextColumn get property => text()();
  TextColumn get sitemap => text()();

  /// A hash of the sitemap's pages and dates, to notice changes.
  TextColumn get contentHash => text()();
  DateTimeColumn get submittedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {property, sitemap};
}
