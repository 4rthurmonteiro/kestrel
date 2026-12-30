import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

import '../auth/key_helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const app = AppConfig(
    id: 'cards',
    name: 'Cards',
    model: BusinessModel.paid,
    appStoreId: '123',
    playPackage: 'com.example.cards',
    about: 'A roguelike solitaire with a tarot deck.',
  );
  const config = KestrelConfig(reportCurrency: 'BRL', countries: ['us'], apps: [app]);

  late KestrelDatabase db;
  late Directory home;

  setUp(() async {
    db = KestrelDatabase.memory();
    await db.syncApps(const [app]);
    await db.saveReviews(const [
      ReviewRecord(
        appId: 'cards',
        channel: Channel.googlePlay,
        id: '6ce628bf-0902-4cda-9265-588d74b1785f',
        day: '2026-12-03',
        rating: 3,
        body: 'The music is very repetitive.',
        language: 'en',
      ),
      ReviewRecord(
        appId: 'cards',
        channel: Channel.googlePlay,
        id: '2026-12-05|1796458988231|pa3q',
        day: '2026-12-05',
        rating: 5,
      ),
      ReviewRecord(
        appId: 'cards',
        channel: Channel.appStore,
        id: '00000196-7875',
        day: '2026-11-01',
        rating: 5,
        title: 'Viciante',
        body: 'Muito bom!',
        country: 'br',
      ),
    ]);
    home = await Directory.systemTemp.createTemp('kestrel_replies');
  });

  tearDown(() async {
    await db.close();
    await home.delete(recursive: true);
  });

  Future<ReviewRow> review(Channel channel, {bool starsOnly = false}) async =>
      (await db.reviewsOf('cards')).firstWhere((r) => r.channel == channel && r.reviewId.contains('|') == starsOnly);

  group('draft prompt', () {
    test('gives the model the app and the review', () async {
      final p = ReviewReplies.draftPrompt(app, await review(Channel.googlePlay));
      expect(p.instructions, contains('"Cards"'));
      expect(p.instructions, contains('About the app: A roguelike solitaire with a tarot deck.'));
      expect(p.instructions, contains('Google Play'));
      expect(p.instructions, contains('under 350 characters'));
      expect(p.instructions, contains('Never promise anything'));
      expect(p.prompt, contains('Rating: 3 of 5 stars'));
      expect(p.prompt, contains('Language: en'));
      expect(p.prompt, contains('Review: The music is very repetitive.'));
    });

    test('App Store reviews have a title and country, and a longer limit', () async {
      final p = ReviewReplies.draftPrompt(app, await review(Channel.appStore));
      expect(p.prompt, contains('Title: Viciante'));
      expect(p.prompt, contains('Country: BR'));
      expect(p.instructions, contains('under 5970 characters'));
    });

    test('works without a description of the app', () async {
      const bare = AppConfig(id: 'cards', name: 'Cards', model: BusinessModel.free, playPackage: 'com.example.cards');
      final p = ReviewReplies.draftPrompt(bare, await review(Channel.googlePlay));
      expect(p.instructions, isNot(contains('About the app')));
    });
  });

  test('Google Play reviews with only stars cannot be answered', () async {
    expect(ReviewReplies.canReply(await review(Channel.googlePlay)), isTrue);
    expect(ReviewReplies.canReply(await review(Channel.googlePlay, starsOnly: true)), isFalse);
    expect(ReviewReplies.canReply(await review(Channel.appStore)), isTrue);
  });

  group('sending', () {
    final (ecPem, _) = ecKeyPem();
    final (rsaPem, _) = rsaKeyPem();
    late List<http.Request> requests;
    late http.Response Function(http.Request) answer;
    late CredentialStore credentials;

    setUp(() async {
      requests = [];
      answer = (_) => http.Response('{}', 200);
      final account = File('${home.path}/play.json')
        ..writeAsStringSync(
          jsonEncode({
            'type': 'service_account',
            'client_email': 'kestrel@project.iam.gserviceaccount.com',
            'private_key': rsaPem,
            'token_uri': 'https://oauth2.googleapis.com/token',
          }),
        );
      final key = File('${home.path}/AuthKey.p8')..writeAsStringSync(ecPem);
      credentials = MemoryCredentialStore({
        'google_play.service_account_path': account.path,
        'app_store_connect.issuer_id': 'issuer',
        'app_store_connect.key_id': 'KEY1',
        'app_store_connect.private_key_path': key.path,
      });
    });

    KestrelJobs jobs() => KestrelJobs(
      db: db,
      credentials: credentials,
      home: home.path,
      client: KestrelHttpClient(
        sleep: (_) async {},
        inner: MockClient((r) async {
          if (r.url.host == 'oauth2.googleapis.com') {
            return http.Response(jsonEncode({'access_token': 'ya29.x', 'expires_in': 3599}), 200);
          }
          requests.add(r);
          return answer(r);
        }),
      ),
    );

    test('a Google Play reply goes to the Developer API and is saved', () async {
      await jobs().replyToReview(config, await review(Channel.googlePlay), '  Thanks! A new soundtrack is coming.  ');
      final r = requests.single;
      expect(r.method, 'POST');
      expect(
        r.url.toString(),
        'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.example.cards/reviews/'
        '6ce628bf-0902-4cda-9265-588d74b1785f:reply',
      );
      expect(r.headers['authorization'], 'Bearer ya29.x');
      expect(jsonDecode(r.body), {'replyText': 'Thanks! A new soundtrack is coming.'});
      expect((await review(Channel.googlePlay)).reply, 'Thanks! A new soundtrack is coming.');
    });

    test('an App Store reply creates a customer review response and is saved', () async {
      answer = (_) => http.Response('{}', 201);
      await jobs().replyToReview(config, await review(Channel.appStore), 'Obrigado!');
      final r = requests.single;
      expect(r.url.toString(), 'https://api.appstoreconnect.apple.com/v1/customerReviewResponses');
      expect(r.headers['authorization'], startsWith('Bearer ey'));
      expect(jsonDecode(r.body), {
        'data': {
          'type': 'customerReviewResponses',
          'attributes': {'responseBody': 'Obrigado!'},
          'relationships': {
            'review': {
              'data': {'type': 'customerReviews', 'id': '00000196-7875'},
            },
          },
        },
      });
      expect((await review(Channel.appStore)).reply, 'Obrigado!');
    });

    test('a reply over the limit is refused before sending', () async {
      await expectLater(
        jobs().replyToReview(config, await review(Channel.googlePlay), 'a' * 351),
        throwsA(isA<SourceException>().having((e) => e.message, 'message', contains('351 characters'))),
      );
      expect(requests, isEmpty);
    });

    test('reviews with only stars are refused', () async {
      await expectLater(
        jobs().replyToReview(config, await review(Channel.googlePlay, starsOnly: true), 'Thanks'),
        throwsA(isA<SourceException>()),
      );
      expect(requests, isEmpty);
    });

    test('when the API is off, Google\'s own message is shown once', () async {
      answer = (_) => http.Response(
        jsonEncode({
          'error': {
            'message':
                'Google Play Android Developer API has not been used in project 1 before or it is disabled. Enable '
                'it by visiting https://console.developers.google.com/apis/api/androidpublisher.googleapis.com/overview '
                'then retry.',
          },
        }),
        403,
      );
      await expectLater(
        jobs().replyToReview(config, await review(Channel.googlePlay), 'Thanks'),
        throwsA(
          isA<SourceException>()
              .having((e) => e.message, 'message', endsWith('then retry.'))
              .having((e) => e.message, 'message', isNot(contains('permission'))),
        ),
      );
    });

    test('a refused Google Play reply says which permission is missing and saves nothing', () async {
      answer = (_) => http.Response(
        jsonEncode({
          'error': {'message': 'The caller does not have permission'},
        }),
        403,
      );
      await expectLater(
        jobs().replyToReview(config, await review(Channel.googlePlay), 'Thanks'),
        throwsA(isA<SourceException>().having((e) => e.message, 'message', contains('"Reply to reviews" permission'))),
      );
      expect((await review(Channel.googlePlay)).reply, isNull);
    });
  });
}
