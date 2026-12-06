import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

import 'key_helpers.dart';

void main() {
  final (ecPem, ecPublic) = ecKeyPem();
  final (rsaPem, rsaPublic) = rsaKeyPem();

  group('keys and JWTs', () {
    test('ES256 tokens for App Store Connect verify and are reused', () async {
      var now = DateTime.utc(2026, 12, 6, 12);
      final tokens = AppStoreConnectTokens(issuerId: 'issuer', keyId: 'KEY1', privateKeyPem: ecPem, clock: () => now);
      final jwt = (await tokens.token()).reveal();
      expect(jwtPart(jwt, 0), {'kid': 'KEY1', 'alg': 'ES256', 'typ': 'JWT'});
      final claims = jwtPart(jwt, 1);
      expect(claims['aud'], 'appstoreconnect-v1');
      expect(claims['iss'], 'issuer');
      expect((claims['exp']! as int) - (claims['iat']! as int), 900);
      expect(verifyEs256(jwt, ecPublic), isTrue);

      now = now.add(const Duration(minutes: 5));
      expect((await tokens.token()).reveal(), jwt, reason: 'still valid');
      now = now.add(const Duration(minutes: 10));
      expect((await tokens.token()).reveal(), isNot(jwt));
    });

    test('RS256 signatures verify', () {
      final jwt = signRs256(readRsaPrivateKey(rsaPem), const {}, {'a': 1});
      expect(verifyRs256(jwt, rsaPublic), isTrue);
    });

    test('wrong or broken keys fail clearly without key material', () {
      expect(() => readEcPrivateKey(rsaPem), throwsA(isA<KeyFormatException>()));
      expect(() => readRsaPrivateKey(ecPem), throwsA(isA<KeyFormatException>()));
      expect(
        () => readEcPrivateKey('-----BEGIN PRIVATE KEY-----\n!!!\n-----END PRIVATE KEY-----'),
        throwsA(isA<KeyFormatException>().having((e) => '$e', 'message', contains('base64'))),
      );
      expect(() => readEcPrivateKey('nothing'), throwsA(isA<KeyFormatException>()));
    });

    test('a Secret token never prints', () async {
      final tokens = AppStoreConnectTokens(issuerId: 'i', keyId: 'k', privateKeyPem: ecPem);
      expect('${await tokens.token()}', '********');
    });
  });

  group('Google tokens', () {
    KestrelHttpClient client(Future<http.Response> Function(http.Request) handler) =>
        KestrelHttpClient(inner: MockClient(handler), sleep: (_) async {});

    test('service account JWT exchange', () async {
      late Map<String, String> fields;
      var calls = 0;
      final tokens = ServiceAccountTokens(
        keyFileJson: jsonEncode({
          'type': 'service_account',
          'client_email': 'kestrel@project.iam.gserviceaccount.com',
          'private_key': rsaPem,
          'token_uri': 'https://oauth2.googleapis.com/token',
        }),
        scopes: ['https://www.googleapis.com/auth/analytics.readonly'],
        client: client((r) async {
          calls++;
          fields = r.bodyFields;
          return http.Response(jsonEncode({'access_token': 'ya29.x', 'expires_in': 3599}), 200);
        }),
      );
      expect((await tokens.token()).reveal(), 'ya29.x');
      await tokens.token();
      expect(calls, 1, reason: 'cached until it expires');
      expect(fields['grant_type'], 'urn:ietf:params:oauth:grant-type:jwt-bearer');
      final claims = jwtPart(fields['assertion']!, 1);
      expect(claims['scope'], 'https://www.googleapis.com/auth/analytics.readonly');
      expect(verifyRs256(fields['assertion']!, rsaPublic), isTrue);
    });

    test('rejects files that are not service account keys', () {
      expect(
        () => ServiceAccountTokens(
          keyFileJson: '{"type":"authorized_user"}',
          scopes: const [],
          client: client((_) async => http.Response('', 500)),
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('refresh token errors name the service, not the secrets', () async {
      final tokens = RefreshTokenTokens(
        clientId: const Secret('id-value'),
        clientSecret: const Secret('secret-value'),
        refreshToken: const Secret('refresh-value'),
        service: 'AdMob',
        client: client(
          (_) async => http.Response(
            jsonEncode({'error': 'invalid_grant', 'error_description': 'Token has been expired or revoked.'}),
            400,
          ),
        ),
      );
      await expectLater(
        tokens.token(),
        throwsA(
          isA<AuthException>()
              .having((e) => '$e', 'message', contains('AdMob'))
              .having((e) => '$e', 'message', contains('invalid_grant'))
              .having((e) => '$e', 'message', isNot(contains('refresh-value'))),
        ),
      );
    });

    test('OAuth flow builds a PKCE URL and checks state', () async {
      final flow = GoogleOAuthFlow(
        clientId: const Secret('cid'),
        scopes: ['https://www.googleapis.com/auth/admob.readonly'],
        redirectUri: Uri.parse('http://127.0.0.1:5000'),
      );
      final url = flow.authorizationUrl;
      expect(url.queryParameters['code_challenge_method'], 'S256');
      expect(url.queryParameters['access_type'], 'offline');
      expect(url.queryParameters['state'], flow.state);

      late Map<String, String> sent;
      final c = client((r) async {
        sent = r.bodyFields;
        return http.Response(jsonEncode({'access_token': 'a', 'refresh_token': '1//r'}), 200);
      });
      await expectLater(
        flow.exchange(c, const Secret('s'), Uri.parse('http://127.0.0.1:5000/?code=c&state=wrong')),
        throwsA(isA<AuthException>()),
      );
      final refresh = await flow.exchange(
        c,
        const Secret('s'),
        Uri.parse('http://127.0.0.1:5000/?code=c&state=${flow.state}'),
      );
      expect(refresh.reveal(), '1//r');
      expect(sent['code_verifier'], flow.verifier);
    });
  });
}
