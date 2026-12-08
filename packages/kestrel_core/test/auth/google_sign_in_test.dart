import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  late MemoryCredentialStore store;
  final client = KestrelHttpClient(inner: MockClient((_) async => http.Response('{"refresh_token":"r"}', 200)));
  setUp(() => store = MemoryCredentialStore({'admob.oauth_client_id': 'id', 'admob.oauth_client_secret': 's'}));

  Future<void> answer(Uri url, {String? state}) async {
    final redirect = Uri.parse(url.queryParameters['redirect_uri']!);
    final browser = HttpClient();
    final request = await browser.getUrl(
      redirect.replace(queryParameters: {'code': 'c', 'state': state ?? url.queryParameters['state']}),
    );
    await (await request.close()).drain<void>();
    browser.close();
  }

  test('stores the refresh token', () async {
    await GoogleSignIn.adMob.run(store, client, onUrl: (url) => unawaited(answer(url)));
    expect((await store.read('admob.refresh_token'))!.reveal(), 'r');
  });

  test('rejects an answer to another request', () async {
    await expectLater(
      GoogleSignIn.adMob.run(store, client, onUrl: (url) => unawaited(answer(url, state: 'other'))),
      throwsA(isA<AuthException>()),
    );
    expect(await store.read('admob.refresh_token'), isNull);
  });

  test('stops when cancelled, and when the client id is missing', () async {
    final cancelled = Completer<void>();
    await expectLater(
      GoogleSignIn.adMob.run(store, client, onUrl: (_) => cancelled.complete(), cancelled: cancelled.future),
      throwsA(isA<AuthException>().having((e) => e.message, 'message', contains('cancelled'))),
    );
    await expectLater(
      GoogleSignIn.googleAds.run(store, client, onUrl: (_) => fail('no url expected')),
      throwsA(isA<AuthException>().having((e) => e.message, 'message', contains('google_ads.oauth_client_id'))),
    );
  });
}
