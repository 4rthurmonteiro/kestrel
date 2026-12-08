import 'package:flutter/foundation.dart';
import 'package:kestrel_core/kestrel_core.dart';

/// One value a connection needs.
@immutable
class ConnectionField {
  const ConnectionField(this.name, this.label, {this.file, this.secret = false, this.optional = false});

  /// The credential key, without the service.
  final String name;
  final String label;

  /// The extension of the file to choose, when the value is a file path.
  final String? file;

  /// Whether typed text is hidden.
  final bool secret;
  final bool optional;
}

/// A service the app can connect to.
@immutable
class Connection {
  const Connection({
    required this.service,
    required this.label,
    required this.purpose,
    required this.help,
    required this.fields,
    this.signIn,
  });

  /// Credential key prefix.
  final String service;
  final String label;
  final String purpose;

  /// Where to find the values.
  final String help;
  final List<ConnectionField> fields;

  /// For services that also need a sign-in in the browser.
  final GoogleSignIn? signIn;

  String keyOf(ConnectionField field) => '$service.${field.name}';

  /// The keys that must be set for the connection to work.
  Iterable<String> get requiredKeys => [
    for (final f in fields)
      if (!f.optional) keyOf(f),
    if (signIn != null) '$service.refresh_token',
  ];
}

const _oauthFields = [
  ConnectionField('oauth_client_id', 'OAuth client ID'),
  ConnectionField('oauth_client_secret', 'OAuth client secret', secret: true),
];

const connections = [
  Connection(
    service: 'app_store_connect',
    label: 'App Store Connect',
    purpose: 'iOS downloads, sales and subscriptions',
    help:
        'In App Store Connect, open Users and Access, Integrations, and create a team API key. Download its .p8 file, '
        'which Apple offers only once. The vendor number is under Payments and Financial Reports.',
    fields: [
      ConnectionField('issuer_id', 'Issuer ID'),
      ConnectionField('key_id', 'Key ID'),
      ConnectionField('private_key_path', 'Private key (.p8 file)', file: 'p8'),
      ConnectionField('vendor_number', 'Vendor number, for sales and subscriptions', optional: true),
    ],
  ),
  Connection(
    service: 'google_play',
    label: 'Google Play Console',
    purpose: 'Android installs, sales and subscriptions',
    help:
        'Create a service account in Google Cloud and download its JSON key, then invite its email in Play Console, '
        'Users and permissions. The bucket is under Download reports, Copy Cloud Storage URI.',
    fields: [
      ConnectionField('service_account_path', 'Service account key (.json file)', file: 'json'),
      ConnectionField('reports_bucket', 'Reports bucket, like pubsite_prod_rev_...'),
    ],
  ),
  Connection(
    service: 'admob',
    label: 'AdMob',
    purpose: 'Ad revenue',
    help:
        'In Google Cloud, enable the AdMob API and create an OAuth client of type "Desktop app". The publisher ID is in '
        'AdMob, Settings. Also add your AdMob app IDs to the app in Settings.',
    fields: [..._oauthFields, ConnectionField('publisher_id', 'Publisher ID, like pub-...')],
    signIn: GoogleSignIn.adMob,
  ),
  Connection(
    service: 'google_analytics',
    label: 'Google Analytics',
    purpose: 'Active users, retention and acquisition',
    help:
        'Create a service account in Google Cloud with the Google Analytics Data API enabled, and add its email to the '
        'GA4 property as a Viewer. Also add the property ID to the app in Settings.',
    fields: [ConnectionField('service_account_path', 'Service account key (.json file)', file: 'json')],
  ),
  Connection(
    service: 'search_console',
    label: 'Google Search Console',
    purpose: 'Website search data',
    help:
        'Create a service account in Google Cloud with the Search Console API enabled, and add its email as a user of '
        'the property. Also set the website property in Settings.',
    fields: [ConnectionField('service_account_path', 'Service account key (.json file)', file: 'json')],
  ),
  Connection(
    service: 'apple_ads',
    label: 'Apple Ads',
    purpose: 'Official App Store search popularity, optional',
    help:
        'In Apple Ads, open Account Settings, API, and upload a public key. The IDs are shown there. The private key is '
        'the file that matches it.',
    fields: [
      ConnectionField('client_id', 'Client ID'),
      ConnectionField('team_id', 'Team ID'),
      ConnectionField('key_id', 'Key ID'),
      ConnectionField('private_key_path', 'Private key file', file: ''),
      ConnectionField('ad_account_id', 'Ad account ID'),
    ],
  ),
  Connection(
    service: 'google_ads',
    label: 'Google Ads',
    purpose: 'Official Google search volume, optional',
    help:
        'In Google Cloud, enable the Google Ads API and create an OAuth client of type "Desktop app". The customer ID is '
        'at the top of Google Ads.',
    fields: [
      ..._oauthFields,
      ConnectionField('customer_id', 'Customer ID'),
      ConnectionField('login_customer_id', 'Manager account ID', optional: true),
    ],
    signIn: GoogleSignIn.googleAds,
  ),
];
