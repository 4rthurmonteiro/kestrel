import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart' show sha256;
import 'package:http/http.dart' as http;
import 'package:pointycastle/export.dart' show ECPrivateKey, RSAPrivateKey;

import '../credentials/credential_store.dart';
import '../http/kestrel_http_client.dart';
import 'jwt.dart';
import 'pem.dart';

/// Gives a bearer token for an API, refreshing it when it expires.
abstract interface class AccessTokenProvider {
  Future<Secret> token();
}

/// A service rejected credentials or the token exchange. The message names
/// the credential keys to check, never their values.
class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// App Store Connect API tokens: an ES256 JWT signed locally with the `.p8`
/// key. Apple accepts tokens for up to 20 minutes; these last 15.
class AppStoreConnectTokens implements AccessTokenProvider {
  AppStoreConnectTokens({
    required this.issuerId,
    required this.keyId,
    required String privateKeyPem,
    DateTime Function()? clock,
  }) : _key = readEcPrivateKey(privateKeyPem),
       _clock = clock ?? DateTime.now;

  final String issuerId;
  final String keyId;
  final ECPrivateKey _key;
  final DateTime Function() _clock;
  Secret? _token;
  DateTime? _expires;

  @override
  Future<Secret> token() async {
    final now = _clock().toUtc();
    if (_token != null && now.isBefore(_expires!.subtract(const Duration(minutes: 1)))) return _token!;
    final iat = now.millisecondsSinceEpoch ~/ 1000;
    _expires = now.add(const Duration(minutes: 15));
    _token = Secret(
      signEs256(_key, {'kid': keyId}, {'iss': issuerId, 'iat': iat, 'exp': iat + 15 * 60, 'aud': 'appstoreconnect-v1'}),
    );
    return _token!;
  }
}

/// Apple Ads Platform API tokens: an ES256 JWT client secret, signed
/// locally with the key whose public half was uploaded in Apple Ads, traded
/// for an hour-long access token at appleid.apple.com.
class AppleAdsTokens implements AccessTokenProvider {
  AppleAdsTokens({
    required this.clientId,
    required this.teamId,
    required this.keyId,
    required String privateKeyPem,
    required this.client,
    DateTime Function()? clock,
  }) : _key = readEcPrivateKey(privateKeyPem),
       _clock = clock ?? DateTime.now;

  static final tokenUri = Uri.https('appleid.apple.com', '/auth/oauth2/token');
  static const scope = 'searchadsorg';

  final String clientId;
  final String teamId;
  final String keyId;
  final KestrelHttpClient client;
  final ECPrivateKey _key;
  final DateTime Function() _clock;
  _CachedToken? _cached;

  /// The client secret. Apple accepts up to 180 days; this one lasts a day,
  /// since it is made again for every run.
  String clientSecret() {
    final iat = _clock().toUtc().millisecondsSinceEpoch ~/ 1000;
    return signEs256(
      _key,
      {'kid': keyId},
      {'iss': teamId, 'sub': clientId, 'aud': 'https://appleid.apple.com', 'iat': iat, 'exp': iat + 86400},
    );
  }

  @override
  Future<Secret> token() async {
    final now = _clock();
    if (_cached != null && _cached!.validAt(now)) return _cached!.token;
    _cached = await _exchange(
      client,
      tokenUri,
      {'grant_type': 'client_credentials', 'client_id': clientId, 'client_secret': clientSecret(), 'scope': scope},
      now,
      'Apple Ads (check apple_ads.client_id, team_id, key_id and the private key)',
    );
    return _cached!.token;
  }
}

/// Google tokens for a service account, from its JSON key file.
class ServiceAccountTokens implements AccessTokenProvider {
  ServiceAccountTokens({
    required String keyFileJson,
    required this.scopes,
    required this.client,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    final Object? decoded;
    try {
      decoded = jsonDecode(keyFileJson);
    } on FormatException {
      throw AuthException('The service account key file is not valid JSON.');
    }
    if (decoded is! Map || decoded['type'] != 'service_account') {
      throw AuthException('The key file is not a Google service account key (type must be "service_account").');
    }
    final email = decoded['client_email'];
    final key = decoded['private_key'];
    if (email is! String || key is! String) {
      throw AuthException('The service account key file has no client_email or private_key.');
    }
    clientEmail = email;
    _key = readRsaPrivateKey(key);
    tokenUri = Uri.parse(decoded['token_uri'] as String? ?? 'https://oauth2.googleapis.com/token');
  }

  /// Reads the key file at [path].
  static Future<ServiceAccountTokens> fromFile(
    String path, {
    required List<String> scopes,
    required KestrelHttpClient client,
  }) async {
    final file = File(path);
    if (!await file.exists()) throw AuthException('No service account key file at $path.');
    return ServiceAccountTokens(keyFileJson: await file.readAsString(), scopes: scopes, client: client);
  }

  late final String clientEmail;
  late final Uri tokenUri;
  late final RSAPrivateKey _key;
  final List<String> scopes;
  final KestrelHttpClient client;
  final DateTime Function() _clock;
  _CachedToken? _cached;

  @override
  Future<Secret> token() async {
    final now = _clock();
    if (_cached != null && _cached!.validAt(now)) return _cached!.token;
    final iat = now.toUtc().millisecondsSinceEpoch ~/ 1000;
    final assertion = signRs256(_key, const {}, {
      'iss': clientEmail,
      'scope': scopes.join(' '),
      'aud': tokenUri.toString(),
      'iat': iat,
      'exp': iat + 3600,
    });
    _cached = await _exchange(
      client,
      tokenUri,
      {'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer', 'assertion': assertion},
      now,
      'service account $clientEmail',
    );
    return _cached!.token;
  }
}

/// Google OAuth tokens from a stored refresh token, for APIs that need a
/// user's consent, like AdMob.
class RefreshTokenTokens implements AccessTokenProvider {
  RefreshTokenTokens({
    required this.clientId,
    required this.clientSecret,
    required this.refreshToken,
    required this.client,
    this.service = 'OAuth',
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Secret clientId;
  final Secret clientSecret;
  final Secret refreshToken;
  final KestrelHttpClient client;
  final String service;
  final DateTime Function() _clock;
  _CachedToken? _cached;

  @override
  Future<Secret> token() async {
    final now = _clock();
    if (_cached != null && _cached!.validAt(now)) return _cached!.token;
    _cached = await _exchange(
      client,
      googleTokenUri,
      {
        'grant_type': 'refresh_token',
        'client_id': clientId.reveal(),
        'client_secret': clientSecret.reveal(),
        'refresh_token': refreshToken.reveal(),
      },
      now,
      service,
    );
    return _cached!.token;
  }
}

final googleTokenUri = Uri.parse('https://oauth2.googleapis.com/token');

class _CachedToken {
  _CachedToken(this.token, this.expires);

  final Secret token;
  final DateTime expires;

  bool validAt(DateTime now) => now.isBefore(expires.subtract(const Duration(minutes: 1)));
}

Future<_CachedToken> _exchange(
  KestrelHttpClient client,
  Uri uri,
  Map<String, String> fields,
  DateTime now,
  String who,
) async {
  final request = http.Request('POST', uri)..bodyFields = fields;
  final response = await client.fetch(request);
  final Object? body;
  try {
    body = jsonDecode(response.body);
  } on FormatException {
    throw AuthException('Token exchange for $who failed with HTTP ${response.statusCode}.');
  }
  if (response.statusCode != 200 || body is! Map || body['access_token'] is! String) {
    // Google's error codes are safe to show; descriptions never hold secrets.
    final error = body is Map ? '${body['error'] ?? ''} ${body['error_description'] ?? ''}'.trim() : '';
    throw AuthException(
      'Token exchange for $who failed (HTTP ${response.statusCode}${error.isEmpty ? '' : ': $error'}).',
    );
  }
  final expiresIn = body['expires_in'] is num ? (body['expires_in'] as num).toInt() : 3600;
  return _CachedToken(Secret(body['access_token'] as String), now.add(Duration(seconds: expiresIn)));
}

/// The pieces of a Google OAuth "installed app" sign-in with PKCE.
class GoogleOAuthFlow {
  GoogleOAuthFlow({required this.clientId, required this.scopes, required this.redirectUri, Random? random})
    : _random = random ?? Random.secure() {
    verifier = _randomString(64);
    state = _randomString(24);
  }

  final Secret clientId;
  final List<String> scopes;
  final Uri redirectUri;
  final Random _random;
  late final String verifier;
  late final String state;

  String _randomString(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    return String.fromCharCodes(Iterable.generate(length, (_) => chars.codeUnitAt(_random.nextInt(chars.length))));
  }

  /// The URL to open in a browser.
  Uri get authorizationUrl => Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
    'client_id': clientId.reveal(),
    'redirect_uri': redirectUri.toString(),
    'response_type': 'code',
    'scope': scopes.join(' '),
    'access_type': 'offline',
    'prompt': 'consent',
    'state': state,
    'code_challenge': _challenge(verifier),
    'code_challenge_method': 'S256',
  });

  /// Exchanges the code from the redirect for a refresh token.
  Future<Secret> exchange(KestrelHttpClient client, Secret clientSecret, Uri redirect) async {
    final params = redirect.queryParameters;
    if (params['error'] != null) throw AuthException('Sign-in was not completed: ${params['error']}.');
    if (params['state'] != state) throw AuthException('Sign-in answer did not match this request. Try again.');
    final code = params['code'];
    if (code == null) throw AuthException('Sign-in answer has no code. Try again.');
    final request = http.Request('POST', googleTokenUri)
      ..bodyFields = {
        'grant_type': 'authorization_code',
        'code': code,
        'client_id': clientId.reveal(),
        'client_secret': clientSecret.reveal(),
        'redirect_uri': redirectUri.toString(),
        'code_verifier': verifier,
      };
    final response = await client.fetch(request);
    final body = jsonDecode(response.body);
    if (response.statusCode != 200 || body is! Map || body['refresh_token'] is! String) {
      final error = body is Map ? (body['error'] ?? '') : '';
      throw AuthException('Google did not return a refresh token (HTTP ${response.statusCode} $error).');
    }
    return Secret(body['refresh_token'] as String);
  }
}

String _challenge(String verifier) {
  final digest = sha256.convert(utf8.encode(verifier)).bytes;
  return base64Url.encode(digest).replaceAll('=', '');
}
