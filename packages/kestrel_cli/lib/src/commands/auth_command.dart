import 'dart:async';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';

import '../runner.dart';

/// Signs in to services that need a person to approve access.
class AuthCommand extends Command<int> {
  AuthCommand() {
    addSubcommand(AdMobAuthCommand());
    addSubcommand(GoogleAdsAuthCommand());
  }

  @override
  String get name => 'auth';

  @override
  String get description => 'Sign in to services that need your approval in a browser.';
}

/// Runs Google's installed-app OAuth flow for AdMob and stores the refresh
/// token in the credentials file. AdMob has no service account access.
class AdMobAuthCommand extends _GoogleAuthCommand {
  @override
  String get name => 'admob';

  @override
  String get service => 'AdMob';

  @override
  String get prefix => 'admob';

  @override
  String get scope => AdMobSync.scope;
}

/// The same sign-in for the Google Ads API, used by Keyword Planner.
class GoogleAdsAuthCommand extends _GoogleAuthCommand {
  @override
  String get name => 'google-ads';

  @override
  String get service => 'Google Ads';

  @override
  String get prefix => 'google_ads';

  @override
  String get scope => KeywordPlannerSource.scope;
}

abstract class _GoogleAuthCommand extends KestrelCommand {
  _GoogleAuthCommand() {
    argParser.addOption('timeout', help: 'Minutes to wait for the browser.', defaultsTo: '5');
  }

  /// Shown to the user, like `AdMob`.
  String get service;

  /// Credential key prefix, like `admob`.
  String get prefix;
  String get scope;

  @override
  String get description =>
      'Sign in to $service in a browser and store the refresh token. Needs $prefix.oauth_client_id and '
      '$prefix.oauth_client_secret from a Google Cloud "Desktop app" OAuth client.';

  @override
  Future<int> run() async {
    final store = credentials;
    final clientId = await _value(store, '$prefix.oauth_client_id');
    final clientSecret = await _value(store, '$prefix.oauth_client_secret');
    final minutes = int.tryParse(argResults!['timeout'] as String) ?? 5;

    // Google allows any port on the loopback address for desktop clients.
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = KestrelHttpClient(inner: context.httpClient(), sleep: context.sleep);
    try {
      final flow = GoogleOAuthFlow(
        clientId: clientId,
        scopes: [scope],
        redirectUri: Uri.parse('http://127.0.0.1:${server.port}/'),
      );
      context.out
        ..writeln('Open this address in a browser and allow access:')
        ..writeln()
        ..writeln(flow.authorizationUrl)
        ..writeln()
        ..writeln('Waiting for the browser (up to $minutes minutes)...');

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
        request = await first.future.timeout(
          Duration(minutes: minutes),
          onTimeout: () => throw CommandFailure('No answer from the browser in $minutes minutes. Try again.'),
        );
      } finally {
        unawaited(subscription.cancel());
      }
      final redirect = flow.redirectUri.resolveUri(request.uri);
      Secret? token;
      Object? failure;
      try {
        token = await flow.exchange(client, clientSecret, redirect);
      } on Object catch (e) {
        failure = e;
      }
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.html
        ..write(
          '<!doctype html><meta charset="utf-8"><title>Kestrel</title>'
          '<p>${failure == null ? 'Kestrel is signed in to $service. You can close this tab.' : 'Sign-in failed. See the terminal.'}</p>',
        );
      await request.response.close();
      if (failure != null) throw CommandFailure('$failure');

      await store.write('$prefix.refresh_token', token!);
      context.out.writeln('Saved $prefix.refresh_token in ${store.location}.');
      return ExitCode.ok;
    } finally {
      await server.close(force: true);
      client.close();
    }
  }

  Future<Secret> _value(CredentialStore store, String key) async {
    final existing = await store.read(key);
    if (existing != null && !existing.isEmpty) return existing;
    if (!context.interactive) {
      throw CommandFailure('Missing $key in ${store.location}. Run "kestrel init" or add it to that file.');
    }
    final answer = context.ask('$key: ')?.trim();
    if (answer == null || answer.isEmpty) throw CommandFailure('$key is required.');
    final secret = Secret(answer);
    await store.write(key, secret);
    return secret;
  }
}
