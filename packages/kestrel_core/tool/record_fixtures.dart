// Records real responses from every source into test/fixtures/, so the
// parsing tests run offline. Run again when a service changes its format:
//
//   dart run tool/record_fixtures.dart
//
// This is the only part of the test setup that touches the network.
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

Future<void> main() async {
  KestrelHttpClient client(String source) =>
      KestrelHttpClient(inner: systemHttpClient(), recorder: FixtureRecorder(p.join('test', 'fixtures', source)));

  final appStore = AppStoreSource(client('app_store'));
  await appStore.suggest('rogue', 'br');
  await appStore.suggest('rogue', 'us');
  await appStore.search('roguelike', 'br');

  final play = GooglePlaySource(client('google_play'));
  await play.suggest('rogue', 'br');
  await play.suggest('xqzjvwk', 'br');
  await play.search('roguelike', 'us', withDetails: false);
  await play.details('com.playstack.balatro.android', 'us');

  final google = GoogleAutocompleteSource(client('google'));
  await google.suggest('jogo de cartas', 'br');
  await google.suggest('card game', 'us');

  final ecb = EcbRateSource(client('ecb'));
  await ecb.fetch({'BRL', 'USD', 'JPY'}, '2026-11-27', '2026-12-04');

  print('Recorded fixtures under test/fixtures/.');
}
