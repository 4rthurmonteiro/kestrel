import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

/// A client that answers from recorded fixtures, with no waits.
KestrelHttpClient _fixtures(String source) =>
    KestrelHttpClient(inner: FixtureClient('test/fixtures/$source'), retry: RetryPolicy.none, sleep: (_) async {});

void main() {
  group('App Store', () {
    final source = AppStoreSource(_fixtures('app_store'));

    test('suggestions per storefront', () async {
      final br = await source.suggest('rogue', 'br');
      final us = await source.suggest('rogue', 'us');
      expect(br, isNotEmpty);
      expect(br, contains('roguelike'));
      expect(us, isNotEmpty);
      expect(br.every((s) => s == s.toLowerCase().trim()), isTrue);
    });

    test('search results with ratings', () async {
      final apps = await source.search('roguelike', 'br');
      expect(apps, hasLength(10));
      expect(apps.every((a) => a.id.isNotEmpty && a.title.isNotEmpty), isTrue);
      expect(apps.where((a) => (a.ratingsCount ?? 0) > 0), isNotEmpty);
      expect(apps.first.currency, 'BRL');
    });

    test('unknown country', () {
      expect(() => source.suggest('a', 'zz'), throwsArgumentError);
    });

    test('format changes are reported, not guessed', () {
      expect(() => AppStoreSource.parseHints('<html>'), throwsA(isA<SourceFormatException>()));
      expect(() => AppStoreSource.parseSearch('{"oops": 1}'), throwsA(isA<SourceFormatException>()));
      expect(AppStoreSource.parseHints('<plist><dict><key>hints</key><array></array></dict></plist>'), isEmpty);
    });
  });

  group('Google Play (fragile)', () {
    final source = GooglePlaySource(_fixtures('google_play'));

    test('suggestions', () async {
      final suggestions = await source.suggest('rogue', 'br');
      expect(suggestions, contains('roguelike'));
    });

    test('no suggestions for nonsense', () async {
      expect(await source.suggest('xqzjvwk', 'br'), isEmpty);
    });

    test('search results in order', () async {
      final apps = await source.search('roguelike', 'us', withDetails: false);
      expect(apps.length, greaterThanOrEqualTo(10));
      expect(apps.every((a) => a.id.contains('.') && a.title.isNotEmpty), isTrue);
      expect(apps.map((a) => a.id).toSet(), hasLength(apps.length));
      expect(apps.where((a) => a.developer != null && a.installs != null), isNotEmpty);
    });

    test('details with ratings count and installs', () async {
      final app = (await source.details('com.playstack.balatro.android', 'us'))!;
      expect(app.title, 'Balatro');
      expect(app.developer, 'Playstack');
      expect(app.ratingsCount, greaterThan(1000));
      expect(app.installs, greaterThanOrEqualTo(1000000));
      expect(app.rating, inInclusiveRange(1, 5));
      expect(app.currency, 'USD');
    });

    test('format changes are reported, not guessed', () {
      expect(() => GooglePlaySource.parseSearch('<html></html>'), throwsA(isA<SourceFormatException>()));
      expect(() => GooglePlaySource.parseDetails('<html></html>', 'a.b'), throwsA(isA<SourceFormatException>()));
      expect(() => GooglePlaySource.parseSuggestions(")]}'\n\n[[\"other\"]]"), throwsA(isA<SourceFormatException>()));
    });
  });

  group('Google', () {
    final source = GoogleAutocompleteSource(_fixtures('google'));

    test('suggestions per language and country', () async {
      final br = await source.suggest('jogo de cartas', 'br');
      expect(br.first, 'jogo de cartas');
      expect(br.length, greaterThan(3));
      expect(await source.suggest('card game', 'us'), isNotEmpty);
    });

    test('format changes are reported', () {
      expect(() => GoogleAutocompleteSource.parse('{}'), throwsA(isA<SourceFormatException>()));
    });
  });

  test('every supported country has a language', () {
    for (final country in AppStoreSource.storefronts.keys) {
      expect(countryLanguages, contains(country));
    }
    expect(languageFor('br'), 'pt-BR');
    expect(languageFor('zz'), 'en-US');
  });
}
