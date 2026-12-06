import '../config/config.dart';

/// The credentials one external service needs.
class CredentialRequirement {
  const CredentialRequirement({
    required this.service,
    required this.label,
    required this.keys,
    required this.phase,
    required this.appliesTo,
  });

  /// Key prefix in the credentials file, like `app_store_connect`.
  final String service;

  /// Name shown to the user.
  final String label;

  /// Full keys that must be set, like `app_store_connect.key_id`.
  final List<String> keys;

  /// Roadmap phase that starts using it.
  final int phase;

  /// Whether the current config uses this service.
  final bool Function(KestrelConfig config) appliesTo;
}

/// Apple Ads Platform API keys, from Account Settings, API in Apple Ads.
const appleAdsKeys = [
  'apple_ads.client_id',
  'apple_ads.team_id',
  'apple_ads.key_id',
  'apple_ads.private_key_path',
  'apple_ads.ad_account_id',
];

/// Google Ads API keys. `google_ads.login_customer_id` (a manager account)
/// and `google_ads.developer_token` are optional.
const googleAdsKeys = [
  'google_ads.customer_id',
  'google_ads.oauth_client_id',
  'google_ads.oauth_client_secret',
  'google_ads.refresh_token',
];

/// Every service that needs credentials, from docs/ARCHITECTURE.md,
/// section Integrations. Public endpoints need none and are not listed.
final credentialRequirements = <CredentialRequirement>[
  CredentialRequirement(
    service: 'apple_ads',
    label: 'Apple Ads search popularity',
    keys: appleAdsKeys,
    phase: 7,
    appliesTo: (c) => c.apps.any((a) => a.onAppStore),
  ),
  CredentialRequirement(
    service: 'google_ads',
    label: 'Google Ads Keyword Planner',
    keys: googleAdsKeys,
    phase: 7,
    appliesTo: (c) => true,
  ),
  CredentialRequirement(
    service: 'app_store_connect',
    label: 'App Store Connect API',
    keys: const [
      'app_store_connect.issuer_id',
      'app_store_connect.key_id',
      'app_store_connect.private_key_path',
      'app_store_connect.vendor_number',
    ],
    phase: 3,
    appliesTo: (c) => c.apps.any((a) => a.onAppStore),
  ),
  CredentialRequirement(
    service: 'google_play',
    label: 'Google Play Console reports',
    keys: const ['google_play.service_account_path', 'google_play.reports_bucket'],
    phase: 3,
    appliesTo: (c) => c.apps.any((a) => a.onGooglePlay),
  ),
  CredentialRequirement(
    service: 'admob',
    label: 'AdMob API',
    keys: const ['admob.oauth_client_id', 'admob.oauth_client_secret', 'admob.refresh_token', 'admob.publisher_id'],
    phase: 3,
    appliesTo: (c) => c.apps.any((a) => a.admobAppIds.isNotEmpty),
  ),
  CredentialRequirement(
    service: 'google_analytics',
    label: 'Google Analytics Data API',
    keys: const ['google_analytics.service_account_path'],
    phase: 3,
    appliesTo: (c) => c.apps.any((a) => a.ga4Property != null),
  ),
  CredentialRequirement(
    service: 'search_console',
    label: 'Google Search Console API',
    keys: const ['search_console.service_account_path'],
    phase: 5,
    appliesTo: (c) => c.website?.searchConsoleProperty != null,
  ),
];
