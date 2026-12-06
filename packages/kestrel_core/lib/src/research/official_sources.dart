import 'dart:io';

import '../auth/access_tokens.dart';
import '../credentials/credential_requirements.dart';
import '../credentials/credential_store.dart';
import '../http/kestrel_http_client.dart';
import '../model.dart';
import '../paths.dart';
import '../sources/apple_ads/apple_ads_popularity.dart';
import '../sources/google_apis/keyword_planner.dart';
import 'official_popularity.dart';

/// The official popularity sources whose credentials are set, and a note
/// for each one that is not ready.
class OfficialPopularitySources {
  OfficialPopularitySources(this.sources, this.notes);

  final Map<Channel, PopularitySource> sources;

  /// Like `Apple Ads: missing apple_ads.key_id`, for services that are not
  /// used. Services with no key set at all are "not set up".
  final List<String> notes;

  /// Reads the credentials of Apple Ads (App Store) and Keyword Planner
  /// (Google). Neither is required: a service without its credentials is
  /// left out and keywords keep Kestrel's estimate.
  static Future<OfficialPopularitySources> build(
    CredentialStore credentials,
    KestrelHttpClient client, {
    Map<String, String>? environment,
  }) async {
    final sources = <Channel, PopularitySource>{};
    final notes = <String>[];

    Future<Map<String, Secret>?> need(String service, List<String> keys) async {
      final values = <String, Secret>{};
      for (final k in keys) {
        final v = await credentials.read(k);
        if (v != null && !v.isEmpty) values[k] = v;
      }
      if (values.length == keys.length) return values;
      notes.add(
        values.isEmpty
            ? '$service: not set up'
            : '$service: missing ${keys.where((k) => !values.containsKey(k)).join(', ')} in ${credentials.location}',
      );
      return null;
    }

    Future<Secret?> optional(String key) async {
      final v = await credentials.read(key);
      return v == null || v.isEmpty ? null : v;
    }

    final apple = await need(AppleAdsPopularitySource.name, appleAdsKeys);
    if (apple != null) {
      final file = File(expandHome(apple['apple_ads.private_key_path']!.reveal(), environment: environment));
      if (!await file.exists()) {
        notes.add('${AppleAdsPopularitySource.name}: the file in apple_ads.private_key_path does not exist');
      } else {
        try {
          sources[Channel.appStore] = AppleAdsPopularitySource(
            client: client,
            adAccountId: apple['apple_ads.ad_account_id']!.reveal().trim(),
            tokens: AppleAdsTokens(
              clientId: apple['apple_ads.client_id']!.reveal().trim(),
              teamId: apple['apple_ads.team_id']!.reveal().trim(),
              keyId: apple['apple_ads.key_id']!.reveal().trim(),
              privateKeyPem: await file.readAsString(),
              client: client,
            ),
          );
        } on Exception catch (e) {
          // Key format problems; messages never hold key material.
          notes.add('${AppleAdsPopularitySource.name}: $e');
        }
      }
    }

    final google = await need(KeywordPlannerSource.name, googleAdsKeys);
    if (google != null) {
      sources[Channel.google] = KeywordPlannerSource(
        client: client,
        customerId: google['google_ads.customer_id']!.reveal(),
        loginCustomerId: (await optional('google_ads.login_customer_id'))?.reveal(),
        developerToken: await optional('google_ads.developer_token'),
        tokens: RefreshTokenTokens(
          clientId: google['google_ads.oauth_client_id']!,
          clientSecret: google['google_ads.oauth_client_secret']!,
          refreshToken: google['google_ads.refresh_token']!,
          client: client,
          service: 'Google Ads (run "kestrel auth google-ads" to sign in again)',
        ),
      );
    }
    return OfficialPopularitySources(sources, notes);
  }
}
