import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../config/config.dart';
import '../model.dart';
import '../storage/database.dart';

/// Thrown when a campaign cannot be made as asked. The message says why.
class CampaignException implements Exception {
  CampaignException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Tracked store links for one campaign.
@immutable
class CampaignLinks {
  const CampaignLinks({this.appStore, this.googlePlay});

  final Uri? appStore;
  final Uri? googlePlay;

  /// Apple limits campaign tokens to 40 characters.
  static const maxNameLength = 40;
  static final _name = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$');

  /// Null when [name] can be a campaign token and `utm_campaign`, otherwise
  /// why not. Letters, digits, dot, dash and underscore keep links readable
  /// and match the same way in every report.
  static String? checkName(String name) {
    if (name.isEmpty || name.length > maxNameLength) {
      return 'Campaign names have 1 to $maxNameLength characters; "$name" has ${name.length}.';
    }
    if (!_name.hasMatch(name)) {
      return 'Use letters, digits, dot, dash and underscore in campaign names, starting with a letter or digit.';
    }
    return null;
  }

  /// The App Store link: `pt` is the provider token, `ct` the campaign.
  static Uri appStoreLink(String appStoreId, String providerToken, String campaign) =>
      Uri.https('apps.apple.com', '/app/id$appStoreId', {'pt': providerToken, 'ct': campaign, 'mt': '8'});

  /// The Google Play link, with the UTM parameters encoded in `referrer`.
  /// Firebase Analytics reads them on first open.
  static Uri googlePlayLink(
    String package, {
    required String source,
    required String medium,
    required String campaign,
  }) {
    final referrer =
        'utm_source=${Uri.encodeQueryComponent(source)}'
        '&utm_medium=${Uri.encodeQueryComponent(medium)}'
        '&utm_campaign=${Uri.encodeQueryComponent(campaign)}';
    return Uri.https('play.google.com', '/store/apps/details', {'id': package, 'referrer': referrer});
  }

  /// Links for every store [app] is on. The App Store link needs
  /// [providerToken]; without it only the Google Play link is made, and an
  /// App Store-only app fails.
  static CampaignLinks forApp(
    AppConfig app,
    String campaign, {
    String? providerToken,
    required String source,
    required String medium,
  }) {
    final problem = checkName(campaign);
    if (problem != null) throw CampaignException(problem);
    if (source.trim().isEmpty || medium.trim().isEmpty) {
      throw CampaignException('Give a source and a medium, like --source newsletter --medium email.');
    }
    if (!app.onAppStore && !app.onGooglePlay) {
      throw CampaignException('${app.id} has no app_store_id or play_package.');
    }
    if (app.onAppStore && providerToken == null && !app.onGooglePlay) {
      throw CampaignException(
        'App Store links need app_store_provider_token in kestrel.yaml. Find it in App Store Connect: '
        'Analytics, Acquisition, Campaigns, Generate a link.',
      );
    }
    return CampaignLinks(
      appStore: app.onAppStore && providerToken != null ? appStoreLink(app.appStoreId!, providerToken, campaign) : null,
      googlePlay: app.onGooglePlay
          ? googlePlayLink(app.playPackage!, source: source.trim(), medium: medium.trim(), campaign: campaign)
          : null,
    );
  }
}

/// One store's results for one campaign on one day. Null fields are left
/// as they are in the database, so two reports can fill one row.
@immutable
class CampaignResultRecord {
  const CampaignResultRecord({
    required this.appId,
    required this.campaign,
    required this.channel,
    required this.day,
    this.pageViews,
    this.downloads,
    this.revenueMicros,
    this.currency,
  });

  final String appId;
  final String campaign;
  final Channel channel;
  final String day;
  final int? pageViews;
  final int? downloads;
  final int? revenueMicros;
  final String? currency;

  String get key => '$appId|$campaign|${channel.name}|$day';

  CampaignResultRecord operator +(CampaignResultRecord o) {
    int? add(int? a, int? b) => a == null && b == null ? null : (a ?? 0) + (b ?? 0);
    return CampaignResultRecord(
      appId: appId,
      campaign: campaign,
      channel: channel,
      day: day,
      pageViews: add(pageViews, o.pageViews),
      downloads: add(downloads, o.downloads),
      revenueMicros: add(revenueMicros, o.revenueMicros),
      currency: currency ?? o.currency,
    );
  }
}

extension CampaignStore on KestrelDatabase {
  /// Saves a campaign, replacing one of the same app and name.
  Future<void> saveCampaign({
    required String appId,
    required String name,
    required String source,
    required String medium,
    String? note,
    CampaignLinks links = const CampaignLinks(),
    DateTime? now,
  }) => into(campaigns).insertOnConflictUpdate(
    CampaignsCompanion.insert(
      appId: appId,
      name: name,
      source: source,
      medium: medium,
      note: Value(note),
      appStoreUrl: Value(links.appStore?.toString()),
      googlePlayUrl: Value(links.googlePlay?.toString()),
      createdAt: now ?? DateTime.now(),
    ),
  );

  Future<List<CampaignRow>> storedCampaigns({String? appId}) =>
      (select(campaigns)
            ..where((c) => appId == null ? const Constant(true) : c.appId.equals(appId))
            ..orderBy([(c) => OrderingTerm.asc(c.appId), (c) => OrderingTerm.desc(c.createdAt)]))
          .get();

  /// Deletes a campaign and its results. Returns whether it existed.
  Future<bool> deleteCampaign(String appId, String name) => transaction(() async {
    await (delete(campaignResults)..where((r) => r.appId.equals(appId) & r.campaign.equals(name))).go();
    return await (delete(campaigns)..where((c) => c.appId.equals(appId) & c.name.equals(name))).go() > 0;
  });

  /// Saves results, filling only the non-null fields of each record. A
  /// revenue change resets the converted amount, which the currency
  /// converter fills again.
  Future<void> saveCampaignResults(Iterable<CampaignResultRecord> records) => batch((b) {
    Value<T?> v<T extends Object>(T? x) => x == null ? const Value.absent() : Value(x);
    for (final r in records) {
      final row = CampaignResultsCompanion.insert(
        appId: r.appId,
        campaign: r.campaign,
        channel: r.channel,
        day: r.day,
        pageViews: v(r.pageViews),
        downloads: v(r.downloads),
        revenueMicros: v(r.revenueMicros),
        currency: v(r.currency),
        reportCurrency: r.revenueMicros == null ? const Value.absent() : const Value(null),
        revenueConvertedMicros: r.revenueMicros == null ? const Value.absent() : const Value(null),
      );
      b.insert(campaignResults, row, onConflict: DoUpdate((_) => row));
    }
  });
}
