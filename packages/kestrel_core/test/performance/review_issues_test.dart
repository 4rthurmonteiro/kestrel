import 'package:drift/drift.dart' hide isNull;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('reads the repository from what people paste', () {
    for (final text in [
      'am2-studio/interregnum',
      'https://github.com/am2-studio/interregnum',
      'github.com/am2-studio/interregnum/',
      'https://github.com/am2-studio/interregnum.git',
      'git@github.com:am2-studio/interregnum.git',
      ' https://www.github.com/am2-studio/interregnum?tab=issues ',
    ]) {
      expect(ReviewIssues.repoFrom(text), 'am2-studio/interregnum', reason: text);
    }
    expect(ReviewIssues.repoFrom('interregnum'), isNull);
    expect(ReviewIssues.repoFrom('https://github.com/am2-studio/interregnum/issues/3'), isNull);
  });

  group('new issue page', () {
    const app = AppConfig(
      id: 'cards',
      name: 'Cards',
      model: BusinessModel.paid,
      playPackage: 'a.b',
      githubRepo: 'am2-studio/cards',
    );
    late KestrelDatabase db;

    setUp(() async {
      db = KestrelDatabase.memory();
      await db.syncApps(const [app]);
      await db.saveReviews(const [
        ReviewRecord(
          appId: 'cards',
          channel: Channel.googlePlay,
          id: 'r1',
          day: '2026-12-03',
          rating: 3,
          body: 'The music is very repetitive.\nObjectives are unclear.',
          language: 'en',
          version: '1.2.0',
          reply: 'Thanks!',
        ),
        ReviewRecord(appId: 'cards', channel: Channel.appStore, id: 'r2', day: '2026-12-04', rating: 5),
      ]);
    });
    tearDown(() => db.close());

    Future<ReviewRow> review(String id) async => (await db.reviewsOf('cards')).firstWhere((r) => r.reviewId == id);

    test('is filled in with the review', () async {
      final url = ReviewIssues.newIssueUrl(app, await review('r1'))!;
      expect(url.host, 'github.com');
      expect(url.path, '/am2-studio/cards/issues/new');
      expect(
        url.queryParameters['title'],
        '3★ Google Play review: The music is very repetitive. Objectives are unclear.',
      );
      final body = url.queryParameters['body']!;
      expect(body, startsWith('**★★★☆☆** · Google Play · 2026-12-03 · in en · version 1.2.0'));
      expect(body, contains('> The music is very repetitive.\n> Objectives are unclear.'));
      expect(body, contains('**Our reply:** Thanks!'));
    });

    test('says when there is only a rating', () async {
      final url = ReviewIssues.newIssueUrl(app, await review('r2'))!;
      expect(url.queryParameters['title'], '5★ App Store review: rating only');
      expect(url.queryParameters['body'], contains('only the rating'));
    });

    test('needs a repository', () async {
      const bare = AppConfig(id: 'cards', name: 'Cards', model: BusinessModel.paid, playPackage: 'a.b');
      expect(ReviewIssues.newIssueUrl(bare, await review('r1')), isNull);
    });
  });
}
