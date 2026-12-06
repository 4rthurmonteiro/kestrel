import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

// Synthetic response, see test/fixtures/search_console/README.md.
Map<String, Object?> _fixture() =>
    jsonDecode(File('test/fixtures/search_console/query.json').readAsStringSync()) as Map<String, Object?>;

class _StaticTokens implements AccessTokenProvider {
  @override
  Future<Secret> token() async => const Secret('ya29');
}

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late KestrelDatabase db;
  setUp(() => db = KestrelDatabase.memory());
  tearDown(() => db.close());

  const property = 'sc-domain:example.com';
  const window = SyncWindow(apps: [], from: '2026-12-01', to: '2026-12-02');

  test('parse: keys in dimension order, countries to two letters', () {
    final rows = SearchConsoleSync.parse(_fixture());
    expect(rows, hasLength(5));
    final first = rows.first;
    expect(
      (first.day, first.query, first.page, first.country, first.impressions, first.clicks, first.position),
      ('2026-12-01', 'card game rules', 'https://example.com/rules', 'br', 300, 2, 9.4),
    );
    expect(rows[3].country, 'us');
    expect(rows.last.country, '', reason: 'zzz is an unknown country');
  });

  test('parse: short keys fail clearly', () {
    expect(
      () => SearchConsoleSync.parse({
        'rows': [
          {
            'keys': ['2026-12-01'],
            'clicks': 1,
            'impressions': 2,
            'position': 3,
          },
        ],
      }),
      throwsA(isA<SourceFormatException>()),
    );
  });

  test('sync: asks per date, query, page and country, pages through, replaces the window', () async {
    final bodies = <Map<String, Object?>>[];
    final urls = <Uri>[];
    final rows = (_fixture()['rows']! as List).cast<Map<String, Object?>>();
    final sync = SearchConsoleSync(
      property: property,
      tokens: _StaticTokens(),
      pageSize: 3,
      client: KestrelHttpClient(
        sleep: (_) async {},
        inner: MockClient((r) async {
          urls.add(r.url);
          expect(r.headers['authorization'], 'Bearer ya29');
          final body = jsonDecode(r.body) as Map<String, Object?>;
          bodies.add(body);
          final start = body['startRow']! as int;
          return _json({'rows': rows.skip(start).take(3).toList()});
        }),
      ),
    );

    await SearchConsoleSync.save(db, property, '2026-12-01', '2026-12-01', const [
      SearchQueryRecord(
        day: '2026-12-01',
        query: 'old query',
        page: 'https://example.com/old',
        country: 'br',
        impressions: 5,
        clicks: 0,
        position: 30,
      ),
    ]);
    await SearchConsoleSync.save(db, property, '2026-11-30', '2026-11-30', const [
      SearchQueryRecord(
        day: '2026-11-30',
        query: 'kept',
        page: 'https://example.com/',
        country: 'br',
        impressions: 5,
        clicks: 1,
        position: 3,
      ),
    ]);

    final result = await sync.run(db, window);
    expect(result.rows, 5);
    expect(bodies, hasLength(2), reason: '5 rows in pages of 3');
    expect(bodies.map((b) => b['startRow']), [0, 3]);
    expect(bodies.first['dimensions'], ['date', 'query', 'page', 'country']);
    expect(
      (bodies.first['startDate'], bodies.first['endDate'], bodies.first['type']),
      ('2026-12-01', '2026-12-02', 'web'),
    );
    expect(urls.first.toString(), contains('/webmasters/v3/sites/sc-domain%3Aexample.com/searchAnalytics/query'));

    final stored = await (db.select(db.searchQueries)..orderBy([(q) => OrderingTerm.asc(q.day)])).get();
    expect(stored.map((q) => q.query), isNot(contains('old query')), reason: 'days in the window are replaced');
    expect(stored.first.query, 'kept', reason: 'days outside the window stay');
    expect(stored, hasLength(6));
  });

  test('sync: no rows yet says data comes late', () async {
    final sync = SearchConsoleSync(
      property: property,
      tokens: _StaticTokens(),
      client: KestrelHttpClient(sleep: (_) async {}, inner: MockClient((_) async => _json({}))),
    );
    final result = await sync.run(db, window);
    expect(result.notes.single, contains('2 to 3 days'));
  });

  test('sync: permission errors say how to give the service account access', () async {
    final sync = SearchConsoleSync(
      property: property,
      tokens: _StaticTokens(),
      client: KestrelHttpClient(
        sleep: (_) async {},
        inner: MockClient(
          (_) async => _json({
            'error': {
              'code': 403,
              'message': 'User does not have sufficient permission for site \'sc-domain:example.com\'.',
              'status': 'PERMISSION_DENIED',
            },
          }, 403),
        ),
      ),
    );
    await expectLater(
      sync.run(db, window),
      throwsA(
        isA<SourceException>().having(
          (e) => '$e',
          'message',
          allOf(contains('sufficient permission'), contains('Users and permissions')),
        ),
      ),
    );
  });
}
