import 'dart:io';

import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

void main() {
  const writer = ConfigWriter();
  const full = KestrelConfig(
    reportCurrency: 'BRL',
    countries: ['br', 'no'],
    appStoreProviderToken: '12345',
    apps: [
      AppConfig(
        id: 'a',
        name: 'Say "hi": #1',
        model: BusinessModel.paid,
        appStoreId: '012',
        appStoreSku: 'S1',
        about: 'A card game.\nWith "quotes": yes.',
        githubRepo: 'am2/cards',
      ),
      AppConfig(
        id: 'b',
        name: 'Ação',
        model: BusinessModel.free,
        monetization: {Monetization.ads},
        playPackage: 'com.a.b',
        admobAppIds: ['ca-app-pub-1~2'],
        ga4Property: '99',
        seeds: ['yes', '123', '花札'],
        track: ['null'],
      ),
      AppConfig(id: 'c', name: 'No ads', model: BusinessModel.free, playPackage: 'com.a.c'),
    ],
    website: WebsiteConfig(
      searchConsoleProperty: 'sc-domain:example.com',
      sitemap: 'https://example.com/sitemap.xml',
      draftsDir: 'x',
      draftTemplate: 'draft.md',
      postsDirs: ['blog', 'en/blog'],
    ),
    storage: StorageConfig(databasePath: '~/k.db', rawResponseRetentionDays: 0),
  );

  test('every setting survives a round trip', () {
    final yaml = writer.render(full);
    final back = const ConfigParser().parse(yaml);
    expect(writer.render(back), yaml);
    expect(back.apps[0].name, 'Say "hi": #1');
    expect(back.apps[0].appStoreId, '012');
    expect(back.apps[0].appStoreSku, 'S1');
    expect(back.apps[0].githubRepo, 'am2/cards');
    expect(back.apps[0].about, 'A card game.\nWith "quotes": yes.');
    expect(back.apps[1].seeds, ['yes', '123', '花札']);
    expect(back.apps[1].track, ['null']);
    expect(back.apps[1].admobAppIds, ['ca-app-pub-1~2']);
    expect(back.apps[1].ga4Property, '99');
    expect(back.countries, ['br', 'no']);
    expect(back.appStoreProviderToken, '12345');
    expect(back.website!.sitemap, 'https://example.com/sitemap.xml');
    expect(back.website!.draftsDir, 'x');
    expect(back.website!.draftTemplate, 'draft.md');
    expect(back.website!.postsDirs, ['blog', 'en/blog']);
    expect(back.storage.databasePath, '~/k.db');
    expect(back.storage.rawResponseRetentionDays, 0);
  });

  group('save', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('kestrel_writer'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('backs up a hand-written file once, and rejects invalid config', () async {
      final file = File('${dir.path}/kestrel.yaml')..writeAsStringSync(kestrelYamlTemplate);
      final backup = File('${file.path}.bak');
      await writer.save(file.path, full);
      expect(backup.readAsStringSync(), kestrelYamlTemplate);
      await writer.save(file.path, full.copyWith(reportCurrency: 'USD'));
      expect(backup.readAsStringSync(), kestrelYamlTemplate, reason: 'own files are not backed up');

      final before = file.readAsStringSync();
      await expectLater(writer.save(file.path, full.copyWith(countries: ['Brazil'])), throwsA(isA<ConfigException>()));
      expect(file.readAsStringSync(), before);
    });
  });
}
