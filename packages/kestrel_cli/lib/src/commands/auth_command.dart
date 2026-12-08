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

/// Signs in to AdMob, which has no service account access.
class AdMobAuthCommand extends _GoogleAuthCommand {
  @override
  String get name => 'admob';

  @override
  GoogleSignIn get signIn => GoogleSignIn.adMob;
}

/// The same sign-in for the Google Ads API, used by Keyword Planner.
class GoogleAdsAuthCommand extends _GoogleAuthCommand {
  @override
  String get name => 'google-ads';

  @override
  GoogleSignIn get signIn => GoogleSignIn.googleAds;
}

abstract class _GoogleAuthCommand extends KestrelCommand {
  _GoogleAuthCommand() {
    argParser.addOption('timeout', help: 'Minutes to wait for the browser.', defaultsTo: '5');
  }

  GoogleSignIn get signIn;

  @override
  String get description =>
      'Sign in to ${signIn.service} in a browser and store the refresh token. Needs ${signIn.prefix}.oauth_client_id and '
      '${signIn.prefix}.oauth_client_secret from a Google Cloud "Desktop app" OAuth client.';

  @override
  Future<int> run() async {
    final store = credentials;
    await _ensure(store, '${signIn.prefix}.oauth_client_id');
    await _ensure(store, '${signIn.prefix}.oauth_client_secret');
    final minutes = int.tryParse(argResults!['timeout'] as String) ?? 5;
    final client = KestrelHttpClient(inner: context.httpClient(), sleep: context.sleep);
    try {
      await signIn.run(
        store,
        client,
        timeout: Duration(minutes: minutes),
        onUrl: (url) => context.out
          ..writeln('Open this address in a browser and allow access:')
          ..writeln()
          ..writeln(url)
          ..writeln()
          ..writeln('Waiting for the browser (up to $minutes minutes)...'),
      );
      context.out.writeln('Saved ${signIn.prefix}.refresh_token in ${store.location}.');
      return ExitCode.ok;
    } on AuthException catch (e) {
      throw CommandFailure('$e');
    } finally {
      client.close();
    }
  }

  /// Asks for [key] when it is not set.
  Future<void> _ensure(CredentialStore store, String key) async {
    final existing = await store.read(key);
    if (existing != null && !existing.isEmpty) return;
    if (!context.interactive) {
      throw CommandFailure('Missing $key in ${store.location}. Run "kestrel init" or add it to that file.');
    }
    final answer = context.ask('$key: ')?.trim();
    if (answer == null || answer.isEmpty) throw CommandFailure('$key is required.');
    await store.write(key, Secret(answer));
  }
}
