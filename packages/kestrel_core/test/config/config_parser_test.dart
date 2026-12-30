import 'dart:io';

import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

const _valid = '''
report_currency: BRL
countries: [br, us]

apps:
  - id: interregnum-roguelike
    name: Interregnum Roguelike
    model: paid
    app_store_id: "0000000000"
    play_package: com.example.roguelike
    seeds: [roguelike, card game, deckbuilder]

  - id: interregnum-classic
    name: Interregnum Classic
    model: free
    monetization: [ads, subscription]
    play_package: com.example.classic
    admob_app_ids: ["ca-app-pub-0000000000000000~0000000000"]
    ga4_property: "000000000"
    seeds: [card game, solitaire]

website:
  search_console_property: sc-domain:example.com
  drafts_dir: blog/drafts
''';

List<ConfigIssue> _issues(String yaml) {
  try {
    const ConfigParser().parse(yaml);
  } on ConfigException catch (e) {
    return e.issues;
  }
  fail('expected a ConfigException');
}

String _withApp(String app) => 'report_currency: BRL\ncountries: [br]\napps:\n$app';

void main() {
  const parser = ConfigParser();

  test('parses the example from the docs', () {
    final config = parser.parse(_valid);
    expect(config.reportCurrency, 'BRL');
    expect(config.countries, ['br', 'us']);
    expect(config.apps, hasLength(2));

    final paid = config.appById('interregnum-roguelike')!;
    expect(paid.model, BusinessModel.paid);
    expect(paid.appStoreId, '0000000000');
    expect(paid.playPackage, 'com.example.roguelike');
    expect(paid.seeds, ['roguelike', 'card game', 'deckbuilder']);
    expect(paid.monetization, isEmpty);

    final free = config.appById('interregnum-classic')!;
    expect(free.model, BusinessModel.free);
    expect(free.monetization, {Monetization.ads, Monetization.subscription});
    expect(free.admobAppIds, ['ca-app-pub-0000000000000000~0000000000']);
    expect(free.ga4Property, '000000000');
    expect(free.onAppStore, isFalse);

    expect(config.website!.searchConsoleProperty, 'sc-domain:example.com');
    expect(config.website!.draftsDir, 'blog/drafts');
    expect(config.storage.databasePath, isNull);
    expect(config.storage.rawResponseRetentionDays, 30);
  });

  test('the sitemap must be a full address', () {
    expect(
      () => parser.parse('report_currency: BRL\ncountries: [br]\napps: []\nwebsite:\n  sitemap: /sitemap.xml\n'),
      throwsA(isA<ConfigException>().having((e) => '$e', 'message', contains('website.sitemap'))),
    );
  });

  test('the init template is valid', () {
    final config = parser.parse(kestrelYamlTemplate);
    expect(config.apps.single.id, 'my-paid-app');
  });

  test('reads tracked keywords, normalized', () {
    final config = parser.parse(
      _withApp('  - {id: a, name: A, model: paid, app_store_id: 1, track: ["Card  Game", roguelike]}'),
    );
    expect(config.apps.single.track, ['card game', 'roguelike']);
    final issues = _issues(_withApp('  - {id: a, name: A, model: paid, app_store_id: 1, track: [x, X]}'));
    expect(issues.single.path, 'apps[0].track[1]');
  });

  test('accepts unquoted numeric store ids', () {
    final config = parser.parse(_withApp('  - {id: a, name: A, model: paid, app_store_id: 123}'));
    expect(config.apps.single.appStoreId, '123');
  });

  test('reads the App Store provider token and rejects a wrong one', () {
    expect(parser.parse('$_valid\napp_store_provider_token: "123456"\n').appStoreProviderToken, '123456');
    expect(parser.parse('$_valid\napp_store_provider_token: 123456\n').appStoreProviderToken, '123456');
    expect(_issues('$_valid\napp_store_provider_token: abc\n').single.path, 'app_store_provider_token');
  });

  test('reads storage settings', () {
    final config = parser.parse('$_valid\nstorage:\n  database: /tmp/k.db\n  raw_response_retention_days: 7\n');
    expect(config.storage.databasePath, '/tmp/k.db');
    expect(config.storage.rawResponseRetentionDays, 7);
  });

  group('reports', () {
    test('missing required fields', () {
      final issues = _issues('countries: [br]\n');
      expect(issues.map((i) => i.path), containsAll(['report_currency', 'apps']));
    });

    test('a bad currency and country with the line number', () {
      final issues = _issues('report_currency: brl\ncountries: [BR]\napps: []\n');
      final currency = issues.firstWhere((i) => i.path == 'report_currency');
      expect(currency.line, 1);
      final country = issues.firstWhere((i) => i.path == 'countries[0]');
      expect(country.line, 2);
    });

    test('an unknown model with the field path', () {
      final issues = _issues(_withApp('  - {id: a, name: A, model: freemium, play_package: com.a.b}'));
      expect(issues.single.path, 'apps[0].model');
      expect(issues.single.message, contains('paid or free'));
    });

    test('an app with no store id', () {
      final issues = _issues(_withApp('  - {id: a, name: A, model: paid}'));
      expect(issues.single.path, 'apps[0]');
      expect(issues.single.message, contains('app_store_id'));
    });

    test('a malformed store id and package', () {
      final issues = _issues(
        _withApp('  - {id: a, name: A, model: paid, app_store_id: "id123", play_package: nodots}'),
      );
      expect(issues.map((i) => i.path), ['apps[0].app_store_id', 'apps[0].play_package']);
    });

    test('free app rules', () {
      final missing = _issues(_withApp('  - {id: a, name: A, model: free, play_package: com.a.b}'));
      expect(missing.single.path, 'apps[0].monetization');

      final paidWithAds = _issues(
        _withApp('  - {id: a, name: A, model: paid, play_package: com.a.b, monetization: [ads]}'),
      );
      expect(paidWithAds.single.message, contains('only applies to free apps'));

      final admobWithoutAds = _issues(
        _withApp(
          '  - {id: a, name: A, model: free, monetization: [subscription], play_package: com.a.b, admob_app_ids: ["ca-app-pub-1~2"]}',
        ),
      );
      expect(admobWithoutAds.single.path, 'apps[0].admob_app_ids');
    });

    test('duplicate app ids and bad id format', () {
      final issues = _issues(
        _withApp(
          '  - {id: a, name: A, model: paid, play_package: com.a.b}\n'
          '  - {id: a, name: B, model: paid, play_package: com.a.c}\n'
          '  - {id: Bad_Id, name: C, model: paid, play_package: com.a.d}',
        ),
      );
      expect(issues.map((i) => i.path), ['apps[1].id', 'apps[2].id']);
    });

    test('unknown keys, to catch typos', () {
      final issues = _issues('$_valid\nreport_curency: USD\n');
      expect(issues.single.path, 'report_curency');
    });

    test('invalid YAML', () {
      final issues = _issues('apps: [\n');
      expect(issues.single.path, '(file)');
    });

    test('every issue at once', () {
      final issues = _issues('report_currency: 1\ncountries: x\napps: {}\n');
      expect(issues, hasLength(3));
    });
  });

  test('parseFile reports a missing file', () async {
    final dir = await Directory.systemTemp.createTemp('kestrel');
    addTearDown(() => dir.delete(recursive: true));
    expect(
      () => parser.parseFile('${dir.path}/kestrel.yaml'),
      throwsA(isA<ConfigException>().having((e) => e.toString(), 'message', contains('kestrel init'))),
    );
  });
}
