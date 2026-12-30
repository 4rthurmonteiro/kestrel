import 'dart:io';

import 'package:meta/meta.dart';

import '../auth/access_tokens.dart';
import '../config/config.dart';
import '../credentials/credential_store.dart';
import '../currency/exchange_rates.dart';
import '../http/kestrel_http_client.dart';
import '../paths.dart';
import '../sources/app_store_connect/app_store_connect_client.dart';
import '../sources/app_store_connect/app_store_connect_sync.dart';
import '../sources/google_apis/admob_sync.dart';
import '../sources/google_apis/ai_search_sync.dart';
import '../sources/google_apis/ga4_sync.dart';
import '../sources/google_apis/search_console_sync.dart';
import '../sources/google_play_console/google_play_reports_sync.dart';
import '../storage/database.dart';
import 'sync.dart';

/// A service `kestrel sync` could not use, and why.
@immutable
class SkippedService {
  const SkippedService(this.service, this.reason);

  final String service;
  final String reason;
}

/// The services configured in kestrel.yaml that have their credentials.
class ConfiguredSyncs {
  ConfiguredSyncs(this.syncs, this.skipped);

  final List<PerformanceSync> syncs;
  final List<SkippedService> skipped;

  /// Builds each service the config uses, skipping (with the reason) those
  /// whose credentials are missing or unreadable. The website's Search
  /// Console property is included unless [website] is false.
  static Future<ConfiguredSyncs> build(
    KestrelConfig config,
    CredentialStore credentials,
    KestrelHttpClient client, {
    Map<String, String>? environment,
    bool website = true,
  }) async {
    final syncs = <PerformanceSync>[];
    final skipped = <SkippedService>[];

    Future<Map<String, Secret>?> need(String service, List<String> keys) async {
      final values = <String, Secret>{};
      final missing = <String>[];
      for (final k in keys) {
        final v = await credentials.read(k);
        if (v == null || v.isEmpty) {
          missing.add(k);
        } else {
          values[k] = v;
        }
      }
      if (missing.isEmpty) return values;
      skipped.add(SkippedService(service, 'missing ${missing.join(', ')} in ${credentials.location}'));
      return null;
    }

    Future<String?> readFile(String service, String key, Secret path) async {
      final file = File(expandHome(path.reveal(), environment: environment));
      if (await file.exists()) return file.readAsString();
      skipped.add(SkippedService(service, 'the file in $key does not exist'));
      return null;
    }

    Future<void> attempt(String service, Future<void> Function() body) async {
      try {
        await body();
      } on Exception catch (e) {
        // Key format and JSON problems; messages never hold key material.
        skipped.add(SkippedService(service, '$e'));
      }
    }

    if (config.apps.any((a) => a.onAppStore)) {
      const service = AppStoreConnectClient.name;
      final c = await need(service, const [
        'app_store_connect.issuer_id',
        'app_store_connect.key_id',
        'app_store_connect.private_key_path',
      ]);
      if (c != null) {
        final pem = await readFile(
          service,
          'app_store_connect.private_key_path',
          c['app_store_connect.private_key_path']!,
        );
        if (pem != null) {
          await attempt(service, () async {
            final vendor = await credentials.read('app_store_connect.vendor_number');
            syncs.add(
              AppStoreConnectSync(
                AppStoreConnectClient(
                  client,
                  AppStoreConnectTokens(
                    issuerId: c['app_store_connect.issuer_id']!.reveal(),
                    keyId: c['app_store_connect.key_id']!.reveal(),
                    privateKeyPem: pem,
                  ),
                ),
                vendorNumber: vendor == null || vendor.isEmpty ? null : vendor.reveal(),
              ),
            );
          });
        }
      }
    }

    if (config.apps.any((a) => a.onGooglePlay)) {
      const service = 'Google Play Console';
      final c = await need(service, const ['google_play.service_account_path', 'google_play.reports_bucket']);
      if (c != null) {
        final json = await readFile(
          service,
          'google_play.service_account_path',
          c['google_play.service_account_path']!,
        );
        if (json != null) {
          await attempt(service, () async {
            syncs.add(
              GooglePlayReportsSync(
                client: client,
                tokens: ServiceAccountTokens(
                  keyFileJson: json,
                  scopes: const [GooglePlayReportsSync.scope],
                  client: client,
                ),
                bucket: bucketName(c['google_play.reports_bucket']!.reveal()),
              ),
            );
          });
        }
      }
    }

    if (config.apps.any((a) => a.admobAppIds.isNotEmpty)) {
      final c = await need('AdMob', const [
        'admob.oauth_client_id',
        'admob.oauth_client_secret',
        'admob.refresh_token',
        'admob.publisher_id',
      ]);
      if (c != null) {
        syncs.add(
          AdMobSync(
            client: client,
            publisherId: c['admob.publisher_id']!.reveal(),
            tokens: RefreshTokenTokens(
              clientId: c['admob.oauth_client_id']!,
              clientSecret: c['admob.oauth_client_secret']!,
              refreshToken: c['admob.refresh_token']!,
              client: client,
              service: 'AdMob (run "kestrel auth admob" to sign in again)',
            ),
          ),
        );
      }
    }

    if (config.apps.any((a) => a.ga4Property != null)) {
      const service = 'Google Analytics';
      final c = await need(service, const ['google_analytics.service_account_path']);
      if (c != null) {
        final json = await readFile(
          service,
          'google_analytics.service_account_path',
          c['google_analytics.service_account_path']!,
        );
        if (json != null) {
          await attempt(service, () async {
            syncs.add(
              Ga4Sync(
                client: client,
                tokens: ServiceAccountTokens(keyFileJson: json, scopes: const [Ga4Sync.scope], client: client),
              ),
            );
          });
        }
      }
    }

    final property = config.website?.searchConsoleProperty;
    if (website && property != null) {
      const service = 'Google Search Console';
      final c = await need(service, const ['search_console.service_account_path']);
      if (c != null) {
        final json = await readFile(
          service,
          'search_console.service_account_path',
          c['search_console.service_account_path']!,
        );
        if (json != null) {
          await attempt(service, () async {
            final tokens = ServiceAccountTokens(
              keyFileJson: json,
              scopes: const [SearchConsoleSync.scope],
              client: client,
            );
            syncs
              ..add(SearchConsoleSync(client: client, property: property, tokens: tokens))
              ..add(AiSearchSync(client: client, property: property, tokens: tokens));
          });
        }
      }
    }
    return ConfiguredSyncs(syncs, skipped);
  }

  /// "gs://pubsite_prod_rev_123/" or "pubsite_prod_rev_123" to the name.
  static String bucketName(String value) {
    var v = value.trim();
    if (v.startsWith('gs://')) v = v.substring(5);
    return v.split('/').first;
  }
}

/// What happened to one service in a sync.
@immutable
class SyncOutcome {
  const SyncOutcome.ok(SyncResult this.result) : service = '', error = null;
  const SyncOutcome.failed(this.service, Object this.error) : result = null;

  final String service;
  final SyncResult? result;
  final Object? error;

  String get name => result?.source ?? service;
  bool get ok => error == null;
}

@immutable
class SyncReport {
  const SyncReport({required this.window, required this.outcomes, required this.skipped, required this.unconverted});

  final SyncWindow window;
  final List<SyncOutcome> outcomes;
  final List<SkippedService> skipped;

  /// Revenue rows left without a report currency amount.
  final int unconverted;

  bool get allFailed => outcomes.isNotEmpty && outcomes.every((o) => !o.ok);
}

/// Runs every configured service, then converts revenue to the report
/// currency. One failing service never stops the others. With no service
/// to run, nothing is converted.
class PerformanceSyncJob {
  PerformanceSyncJob({required this.db, required this.syncs, required this.converter, required this.reportCurrency});

  final KestrelDatabase db;
  final ConfiguredSyncs syncs;
  final CurrencyConverter converter;
  final String reportCurrency;

  /// When [isCancelled] returns true, the services not started are left out.
  Future<SyncReport> run(SyncWindow window, {void Function(String)? onProgress, bool Function()? isCancelled}) async {
    await db.syncApps(window.apps);
    final outcomes = <SyncOutcome>[];
    for (final sync in syncs.syncs) {
      if (isCancelled?.call() ?? false) break;
      try {
        outcomes.add(SyncOutcome.ok(await sync.run(db, window, onProgress: onProgress)));
      } on Object catch (e) {
        outcomes.add(SyncOutcome.failed(sync.name, e));
      }
    }
    var unconverted = 0;
    // Nothing ran, so nothing new to convert.
    if (syncs.syncs.isEmpty) {
      return SyncReport(window: window, outcomes: outcomes, skipped: syncs.skipped, unconverted: 0);
    }
    try {
      onProgress?.call('Converting revenue to $reportCurrency');
      unconverted = await converter.convertStored(reportCurrency, window.from, window.to);
    } on Object catch (e) {
      outcomes.add(SyncOutcome.failed('Currency conversion (ECB)', e));
    }
    return SyncReport(window: window, outcomes: outcomes, skipped: syncs.skipped, unconverted: unconverted);
  }
}
