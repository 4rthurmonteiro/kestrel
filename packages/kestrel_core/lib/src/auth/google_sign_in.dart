import 'dart:async';
import 'dart:io';

import '../credentials/credential_store.dart';
import '../http/kestrel_http_client.dart';
import '../sources/google_apis/admob_sync.dart';
import '../sources/google_apis/keyword_planner.dart';
import 'access_tokens.dart';

/// Google's installed-app sign-in, for the services that need a person's
/// consent. Used by the CLI and the desktop app.
class GoogleSignIn {
  const GoogleSignIn({required this.service, required this.prefix, required this.scope});

  static const adMob = GoogleSignIn(service: 'AdMob', prefix: 'admob', scope: AdMobSync.scope);
  static const googleAds = GoogleSignIn(service: 'Google Ads', prefix: 'google_ads', scope: KeywordPlannerSource.scope);

  /// Shown to the user, like `AdMob`.
  final String service;

  /// Credential key prefix, like `admob`.
  final String prefix;
  final String scope;

  /// Signs in with the OAuth client in [credentials] and stores the refresh
  /// token there. [onUrl] gets the address to open in a browser. Throws
  /// [AuthException] when sign-in fails, takes longer than [timeout], or
  /// [cancelled] completes.
  Future<void> run(
    CredentialStore credentials,
    KestrelHttpClient client, {
    required FutureOr<void> Function(Uri url) onUrl,
    Duration timeout = const Duration(minutes: 5),
    Future<void>? cancelled,
  }) async {
    Future<Secret> need(String key) async {
      final value = await credentials.read(key);
      if (value == null || value.isEmpty) throw AuthException('Missing $key in ${credentials.location}.');
      return value;
    }

    final clientId = await need('$prefix.oauth_client_id');
    final clientSecret = await need('$prefix.oauth_client_secret');

    // Google allows any port on the loopback address for desktop clients.
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    try {
      final flow = GoogleOAuthFlow(
        clientId: clientId,
        scopes: [scope],
        redirectUri: Uri.parse('http://127.0.0.1:${server.port}/'),
      );
      // Listen rather than take the first request: cancelling a server
      // subscription closes the server before the answer is written.
      final first = Completer<HttpRequest>();
      final subscription = server.listen((r) {
        if (r.uri.path == '/' && !first.isCompleted) {
          first.complete(r);
        } else {
          r.response
            ..statusCode = 404
            ..close();
        }
      });
      final HttpRequest request;
      try {
        await onUrl(flow.authorizationUrl);
        request =
            await Future.any([
              first.future,
              if (cancelled != null) cancelled.then((_) => throw AuthException('Sign-in cancelled.')),
            ]).timeout(
              timeout,
              onTimeout: () =>
                  throw AuthException('No answer from the browser in ${timeout.inMinutes} minutes. Try again.'),
            );
      } finally {
        unawaited(subscription.cancel());
      }
      Secret? token;
      Object? failure;
      try {
        token = await flow.exchange(client, clientSecret, flow.redirectUri.resolveUri(request.uri));
      } on Object catch (e) {
        failure = e;
      }
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.html
        ..write(
          '<!doctype html><meta charset="utf-8"><title>Kestrel</title>'
          '<p>${failure == null ? 'Kestrel is signed in to $service. You can close this tab.' : 'Sign-in failed. Go back to Kestrel to see why.'}</p>',
        );
      await request.response.close();
      if (failure != null) throw failure is AuthException ? failure : AuthException('$failure');
      await credentials.write('$prefix.refresh_token', token!);
    } finally {
      await server.close(force: true);
    }
  }
}
