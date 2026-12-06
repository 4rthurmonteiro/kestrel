import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

class _FakeAutocomplete implements AutocompleteSource {
  _FakeAutocomplete(this.answers);

  final Map<String, List<String>> answers;
  final asked = <String>[];

  @override
  Channel get channel => Channel.appStore;

  @override
  Future<List<String>> suggest(String prefix, String country) async {
    asked.add(prefix);
    return answers[prefix] ?? const [];
  }
}

void main() {
  group('autocomplete popularity (hand-checked)', () {
    int pop(int? depth, int? position, int length) =>
        autocompletePopularity(AutocompleteDepth(depth: depth, position: position, length: length));

    test('first character, first position is 100', () => expect(pop(1, 0, 9), 100));
    // "card game": 100 × (1 − 2/9) − 2 × 1 = 77.78 − 2 = 75.78
    test('card game at depth 3, position 1 is 76', () => expect(pop(3, 1, 9), 76));
    // 100 × (1 − 8/9) = 11.11
    test('found only when fully typed is 11', () => expect(pop(9, 0, 9), 11));
    // 100 × (1 − 8/9) − 2 × 9 = −6.9, clamped
    test('clamped at 5', () => expect(pop(9, 9, 9), 5));
    test('never found is 5', () => expect(pop(null, null, 9), 5));
  });

  group('measureAutocompleteDepth', () {
    test('stops at the first prefix that shows the keyword', () async {
      final source = _FakeAutocomplete({
        'c': ['chrome', 'chatgpt'],
        'ca': ['candy crush', 'card game', 'calculator'],
        'car': ['card game'],
      });
      final d = await measureAutocompleteDepth(source, ' Card  Game ', 'us');
      expect(d.depth, 2);
      expect(d.position, 1);
      expect(d.length, 9);
      expect(source.asked, ['c', 'ca']);
    });

    test('skips prefixes ending in a space and reports never found', () async {
      final source = _FakeAutocomplete({});
      final d = await measureAutocompleteDepth(source, 'a b', 'us');
      expect(source.asked, ['a', 'a b']);
      expect(d.depth, isNull);
    });
  });

  group('difficulty (hand-checked)', () {
    test('one million ratings and a title match on every result is 100', () {
      final top = List.generate(10, (_) => const Competitor(title: 'Card Game Pro', ratingsCount: 999999));
      expect(difficulty('card game', top), 100);
    });

    // strengths: log10(1e6)/6 = 1 and 0, average 0.5. title_match 1/2.
    // 100 × (0.7 × 0.5 + 0.3 × 0.5) = 50
    test('half strong, half matching is 50', () {
      expect(
        difficulty('card game', const [
          Competitor(title: 'Card Game', ratingsCount: 999999),
          Competitor(title: 'Solitaire', ratingsCount: 0),
        ]),
        50,
      );
    });

    // log10(1001)/6 = 0.50007. 100 × 0.7 × 0.50007 = 35.0
    test('1,000 ratings and no title match is 35', () {
      expect(difficulty('roguelike', const [Competitor(title: 'Dungeon', ratingsCount: 1000)]), 35);
    });

    test('no results is 0, and only the top 10 count', () {
      expect(difficulty('x', const []), 0);
      final results = [
        ...List.generate(10, (_) => const Competitor(title: 'a', ratingsCount: 0)),
        const Competitor(title: 'x', ratingsCount: 999999),
      ];
      expect(difficulty('x', results), 0);
    });

    test('title match ignores case and punctuation and needs every word', () {
      expect(titleContainsAllWords('Solitaire: Card Game!', 'card game'), isTrue);
      expect(titleContainsAllWords('Cardgame', 'card game'), isFalse);
      expect(titleContainsAllWords('Jogo de Cartas', 'jogo cartas'), isTrue);
      expect(titleContainsAllWords('Paciência', 'paciência'), isTrue);
    });
  });

  group('opportunity (hand-checked)', () {
    test('popularity × (100 − difficulty) / 100', () {
      expect(opportunity(80, 25), 60);
      expect(opportunity(76, 35), 49); // 49.4
      expect(opportunity(100, 100), 0);
    });
    test('equals popularity without difficulty (Google)', () => expect(opportunity(42, null), 42));
  });
}
