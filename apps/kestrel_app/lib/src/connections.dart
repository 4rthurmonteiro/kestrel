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

/// One thing to do to get a connection's values, and the page to do it on.
@immutable
class SetupStep {
  const SetupStep(this.text, {this.link, this.url});

  final String text;
  final String? link;
  final String? url;
}

/// A service the app can connect to.
@immutable
class Connection {
  const Connection({
    required this.service,
    required this.label,
    required this.purpose,
    required this.steps,
    required this.docs,
    required this.fields,
    this.signIn,
  });

  /// Credential key prefix.
  final String service;
  final String label;
  final String purpose;

  /// How to get the values, in order.
  final List<SetupStep> steps;

  /// The service's own guides, title to address.
  final Map<String, String> docs;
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

const _createAccount = SetupStep(
  'In Google Cloud, pick or create a project and create a service account. Any name works, and it needs no roles. '
  'Copy its email, which ends in gserviceaccount.com.',
  link: 'Create service account',
  url: 'https://console.cloud.google.com/iam-admin/serviceaccounts/create',
);
const _createKey = SetupStep(
  'Click the service account, then Keys, Add key, Create new key, JSON. A .json file downloads, only once. '
  'Choose that file below.',
  link: 'Open service accounts',
  url: 'https://console.cloud.google.com/iam-admin/serviceaccounts',
);
const _accountDocs = {
  'Create a service account': 'https://docs.cloud.google.com/iam/docs/service-accounts-create',
  'Create its JSON key': 'https://docs.cloud.google.com/iam/docs/keys-create-delete',
};
const _createOauthClient = SetupStep(
  'Create an OAuth client of type "Desktop app" and copy its client ID and secret. If asked to set up the consent '
  'screen first, choose External and add your own Google account as a test user. While the app is in "Testing", '
  'Google ends the sign-in after 7 days; publishing it avoids that.',
  link: 'Open OAuth clients',
  url: 'https://console.cloud.google.com/auth/clients',
);

const connections = [
  Connection(
    service: 'app_store_connect',
    label: 'App Store Connect',
    purpose: 'iOS downloads, sales and subscriptions',
    steps: [
      SetupStep(
        'In App Store Connect, open Users and Access, Integrations, App Store Connect API, Team Keys, and add a key '
        'with the Admin role. Apple requires Admin to start the analytics reports. Only an account admin can do this.',
        link: 'Open API keys',
        url: 'https://appstoreconnect.apple.com/access/integrations/api',
      ),
      SetupStep('Download the .p8 file, which Apple offers only once, and copy the Key ID and the Issuer ID.'),
      SetupStep(
        'For sales and subscriptions, copy the vendor number: Payments and Financial Reports, top left, under your '
        'legal name.',
        link: 'Open App Store Connect',
        url: 'https://appstoreconnect.apple.com',
      ),
    ],
    docs: {
      'Create API keys':
          'https://developer.apple.com/documentation/appstoreconnectapi/creating-api-keys-for-app-store-connect-api',
      'Find the vendor number':
          'https://developer.apple.com/help/app-store-connect/getting-paid/view-payments-and-proceeds',
    },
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
    steps: [
      _createAccount,
      _createKey,
      SetupStep(
        'In Play Console, open Manage account, Users and permissions, and invite a new user with the service account '
        'email. Under Account permissions (not App permissions), check "View app information and download bulk reports" and '
        '"View financial data, orders, and cancellation survey responses". Send the invitation.',
        link: 'Open users and permissions',
        url: 'https://play.google.com/console/developers/users-and-permissions',
      ),
      SetupStep(
        'In Play Console, open Manage account, Play apps reports, Statistics, and click Copy Cloud Storage URI. '
        'The bucket is the part that starts with pubsite_prod. Paste it below.',
        link: 'Open Play Console',
        url: 'https://play.google.com/console/developers',
      ),
    ],
    docs: {
      'Download reports from Play Console': 'https://support.google.com/googleplay/android-developer/answer/6135870',
      'Invite users and set permissions': 'https://support.google.com/googleplay/android-developer/answer/9844686',
      ..._accountDocs,
    },
    fields: [
      ConnectionField('service_account_path', 'Service account key (.json file)', file: 'json'),
      ConnectionField('reports_bucket', 'Reports bucket, like pubsite_prod_rev_...'),
    ],
  ),
  Connection(
    service: 'admob',
    label: 'AdMob',
    purpose: 'Ad revenue',
    steps: [
      SetupStep(
        'In Google Cloud, pick or create a project and enable the AdMob API.',
        link: 'Open the AdMob API',
        url: 'https://console.cloud.google.com/apis/library/admob.googleapis.com',
      ),
      _createOauthClient,
      SetupStep(
        'In AdMob, open Settings, Account, and copy the publisher ID.',
        link: 'Open AdMob',
        url: 'https://admob.google.com',
      ),
      SetupStep('Also add your AdMob app IDs to the app in Settings.'),
    ],
    docs: {
      'Set up the AdMob API': 'https://developers.google.com/admob/api/v1/getting-started',
      'Find the publisher ID': 'https://support.google.com/admob/answer/2784578',
    },
    fields: [..._oauthFields, ConnectionField('publisher_id', 'Publisher ID, like pub-...')],
    signIn: GoogleSignIn.adMob,
  ),
  Connection(
    service: 'google_analytics',
    label: 'Google Analytics',
    purpose: 'Active users, retention and acquisition',
    steps: [
      _createAccount,
      _createKey,
      SetupStep(
        'In the same project, enable the Google Analytics Data API.',
        link: 'Open the Analytics Data API',
        url: 'https://console.cloud.google.com/apis/library/analyticsdata.googleapis.com',
      ),
      SetupStep(
        'In Google Analytics, open Admin, then Access Management of the property, and add the service account email '
        'as a Viewer.',
        link: 'Open Google Analytics',
        url: 'https://analytics.google.com',
      ),
      SetupStep('Also add the property ID to the app in Settings.'),
    ],
    docs: {
      'Add users to a property': 'https://support.google.com/analytics/answer/9305788',
      'Analytics Data API quickstart': 'https://developers.google.com/analytics/devguides/reporting/data/v1/quickstart',
      ..._accountDocs,
    },
    fields: [ConnectionField('service_account_path', 'Service account key (.json file)', file: 'json')],
  ),
  Connection(
    service: 'search_console',
    label: 'Google Search Console',
    purpose: 'Website search data',
    steps: [
      _createAccount,
      _createKey,
      SetupStep(
        'In the same project, enable the Search Console API.',
        link: 'Open the Search Console API',
        url: 'https://console.cloud.google.com/apis/library/searchconsole.googleapis.com',
      ),
      SetupStep(
        'In Search Console, open Settings, Users and permissions, and add the service account email. Restricted is '
        'enough.',
        link: 'Open Search Console',
        url: 'https://search.google.com/search-console',
      ),
      SetupStep('Also set the website property in Settings.'),
    ],
    docs: {'Add users to a property': 'https://support.google.com/webmasters/answer/7687615', ..._accountDocs},
    fields: [ConnectionField('service_account_path', 'Service account key (.json file)', file: 'json')],
  ),
  Connection(
    service: 'apple_ads',
    label: 'Apple Ads',
    purpose: 'Official App Store search popularity, optional',
    steps: [
      SetupStep(
        'In Apple Ads, an account administrator invites a user with an API role: Account Settings, User Management, '
        'Invite Users. Then sign in as that user.',
        link: 'Open Apple Ads',
        url: 'https://ads.apple.com',
      ),
      SetupStep(
        'Create a key pair by running these in a terminal:\n'
        'openssl ecparam -genkey -name prime256v1 -noout -out private-key.pem\n'
        'openssl ec -in private-key.pem -pubout -out public-key.pem',
      ),
      SetupStep(
        'In Account Settings, API, paste the text of public-key.pem and save. The client, team and key IDs appear '
        'there. Choose private-key.pem below.',
      ),
    ],
    docs: {
      'Set up API access':
          'https://developer.apple.com/documentation/apple_ads/implementing-oauth-for-the-apple-search-ads-api',
    },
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
    steps: [
      SetupStep(
        'In Google Cloud, pick or create a project and enable the Google Ads API.',
        link: 'Open the Google Ads API',
        url: 'https://console.cloud.google.com/apis/library/googleads.googleapis.com',
      ),
      _createOauthClient,
      SetupStep(
        'In Google Ads, copy the customer ID at the top, like 123-456-7890. If you get access through a manager '
        'account, copy its ID too.',
        link: 'Open Google Ads',
        url: 'https://ads.google.com',
      ),
    ],
    docs: {
      'Set up the Google Ads API': 'https://developers.google.com/google-ads/api/docs/get-started/introduction',
      'Sign-in for the Google Ads API': 'https://developers.google.com/google-ads/api/docs/oauth/overview',
    },
    fields: [
      ..._oauthFields,
      ConnectionField('customer_id', 'Customer ID'),
      ConnectionField('login_customer_id', 'Manager account ID', optional: true),
    ],
    signIn: GoogleSignIn.googleAds,
  ),
];
