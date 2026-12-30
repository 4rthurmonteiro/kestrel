import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

// Synthetic responses, written from Google's Search Console API reference.
class _StaticTokens implements AccessTokenProvider {
  @override
  Future<Secret> token() async => const Secret('ya29');
}

const _property = 'sc-domain:example.com';
final _sitemap = Uri.parse('https://example.com/sitemap.xml');

String _urlset(Map<String, String?> pages) =>
    '<?xml version="1.0"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
    '${pages.entries.map((e) => '<url><loc>${e.key}</loc>${e.value == null ? '' : '<lastmod>${e.value}</lastmod>'}</url>').join()}'
    '</urlset>';

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

http.Response _verdict(String verdict, String coverage) => _json({
  'inspectionResult': {
    'indexStatusResult': {'verdict': verdict, 'coverageState': coverage, 'lastCrawlTime': '2026-12-20T10:00:00Z'},
  },
});

KestrelHttpClient _client(Future<http.Response> Function(http.Request) handler) =>
    KestrelHttpClient(sleep: (_) async {}, inner: MockClient(handler));

void main() {
  late KestrelDatabase db;
  setUp(() => db = KestrelDatabase.memory());
  tearDown(() => db.close());

  group('SitemapReader', () {
    test('follows an index, reads gzip and lists each page once', () async {
      final pages = await SitemapReader(
        _client((r) async {
          return switch (r.url.path) {
            '/sitemap.xml' => http.Response(
              '<sitemapindex><sitemap><loc>https://example.com/a.xml</loc></sitemap>'
              '<sitemap><loc>https://example.com/b.xml.gz</loc></sitemap>'
              '<sitemap><loc>https://example.com/sitemap.xml</loc></sitemap></sitemapindex>',
              200,
            ),
            '/a.xml' => http.Response(
              _urlset({'https://example.com/': '2026-12-01', 'https://example.com/x': null}),
              200,
            ),
            _ => http.Response.bytes(gzip.encode(utf8.encode(_urlset({'https://example.com/x': '2026-12-02'}))), 200),
          };
        }),
      ).read(_sitemap);
      expect(pages.map((p) => p.url), ['https://example.com/', 'https://example.com/x']);
      expect(pages.last.lastModified, DateTime(2026, 12, 2));
    });

    test('an error page, a missing or an empty sitemap fails clearly', () {
      Future<void> read(http.Response answer) => SitemapReader(_client((_) async => answer)).read(_sitemap);
      Matcher says(String text) => throwsA(isA<SourceException>().having((e) => '$e', 'message', contains(text)));
      expect(read(http.Response('<html></html>', 200)), says('not a sitemap'));
      expect(read(http.Response('not xml', 200)), says('not valid XML'));
      expect(read(http.Response('', 404)), says('HTTP 404'));
      expect(read(http.Response('<urlset></urlset>', 200)), says('no page'));
    });

    test('the hash ignores order and notices a new date', () {
      final a = SitemapPage('https://example.com/a', lastModified: DateTime.utc(2026, 12));
      const b = SitemapPage('https://example.com/b');
      expect(sitemapHash([a, b]), sitemapHash([b, a]));
      expect(sitemapHash([a, b]), isNot(sitemapHash([SitemapPage(a.url, lastModified: DateTime.utc(2026, 12, 2)), b])));
    });
  });

  group('SearchConsoleClient', () {
    test('submits with PUT, encoded addresses and no body', () async {
      late http.Request sent;
      await SearchConsoleClient(
        property: _property,
        tokens: _StaticTokens(),
        client: _client((r) async {
          sent = r;
          return http.Response('', 204);
        }),
      ).submitSitemap(_sitemap);
      expect(sent.method, 'PUT');
      expect(sent.body, isEmpty);
      expect(sent.headers['authorization'], 'Bearer ya29');
      expect(
        '${sent.url}',
        'https://searchconsole.googleapis.com/webmasters/v3/sites/sc-domain%3Aexample.com'
            '/sitemaps/https%3A%2F%2Fexample.com%2Fsitemap.xml',
      );
    });

    test('a refused submission says which permission is missing', () {
      final client = SearchConsoleClient(
        property: _property,
        tokens: _StaticTokens(),
        client: _client(
          (_) async => _json({
            'error': {'status': 'PERMISSION_DENIED', 'message': 'no'},
          }, 403),
        ),
      );
      expect(
        client.submitSitemap(_sitemap),
        throwsA(isA<SourceException>().having((e) => '$e', 'message', contains('"Full" permission'))),
      );
    });
  });

  group('IndexMonitor', () {
    const home = 'https://example.com/';
    const old = 'https://example.com/old';
    const fresh = 'https://example.com/new';
    late Map<String, String?> pages;
    late Map<String, http.Response> answers;
    late List<String> asked;

    setUp(() {
      pages = {home: null, old: '2026-12-01', fresh: null};
      answers = {
        home: _verdict('PASS', 'Submitted and indexed'),
        old: _verdict('NEUTRAL', 'Crawled - currently not indexed'),
        fresh: _verdict('NEUTRAL', 'URL is unknown to Google'),
      };
      asked = [];
    });

    Future<IndexReport> check(DateTime now, {int limit = 500, bool all = false}) {
      final client = _client((r) async {
        if (r.url == _sitemap) return http.Response(_urlset(pages), 200);
        expect(r.url.path, '/v1/urlInspection/index:inspect');
        final body = jsonDecode(r.body) as Map;
        expect(body['siteUrl'], _property);
        asked.add(body['inspectionUrl'] as String);
        return answers[asked.last]!;
      });
      return IndexMonitor(
        db: db,
        sitemaps: SitemapReader(client),
        searchConsole: SearchConsoleClient(client: client, tokens: _StaticTokens(), property: _property),
      ).run(_sitemap, now: now, limit: limit, all: all);
    }

    List<String> urls(IndexReport r, IndexState s) => [for (final p in r.of(s)) p.row.url];
    final day1 = DateTime.utc(2026, 12, 20, 8);

    test('old pages are missing, new ones wait, then go missing after the grace period', () async {
      final first = await check(day1);
      expect(first.checked, 3);
      expect(urls(first, IndexState.indexed), [home]);
      expect(urls(first, IndexState.missing), [old], reason: 'the sitemap dates it 19 days ago');
      expect(urls(first, IndexState.waiting), [fresh]);
      expect(first.pages.first.row.coverage, 'Crawled - currently not indexed');

      asked.clear();
      final later = await check(day1.add(const Duration(days: 5)));
      expect(asked, isNot(contains(home)), reason: 'indexed pages are asked about once a week');
      expect(urls(later, IndexState.missing), unorderedEquals([old, fresh]));
    });

    test('a new sitemap date does not restart the grace period', () async {
      await check(day1);
      pages[old] = '2026-12-24';
      expect(urls(await check(day1.add(const Duration(days: 5))), IndexState.missing), contains(old));
    });

    test('an indexed page Google drops is noticed a week later', () async {
      await check(day1);
      answers[home] = _verdict('NEUTRAL', 'Crawled - currently not indexed');
      final later = await check(day1.add(const Duration(days: 7)));
      expect(urls(later, IndexState.missing), contains(home));
    });

    test('pages gone from the sitemap are forgotten, and the limit leaves the rest for later', () async {
      final limited = await check(day1, limit: 1);
      expect(limited.checked, 1);
      expect(limited.of(IndexState.unchecked), hasLength(2));
      pages.remove(old);
      final next = await check(day1, limit: 1);
      expect(next.pages.map((p) => p.row.url), isNot(contains(old)));
      expect(asked.toSet(), hasLength(2), reason: 'pages never checked go first');
    });

    test('an error stops the run and keeps what it has', () async {
      answers[fresh] = _json({
        'error': {'status': 'RESOURCE_EXHAUSTED', 'message': 'Quota exceeded'},
      }, 429);
      final report = await check(day1);
      expect('${report.error}', contains('Quota exceeded'));
      expect(urls(report, IndexState.indexed), [home]);
    });
  });

  group('AI answers', () {
    const window = SyncWindow(apps: [], from: '2026-05-16', to: '2026-05-20');

    AiSearchSync sync(Future<http.Response> Function(http.Request) handler) =>
        AiSearchSync(client: _client(handler), tokens: _StaticTokens(), property: _property, pageSize: 2);

    Map<String, Object?> row(String day, String page, String country, int impressions, int clicks) => {
      'keys': [day, page, country],
      'impressions': impressions,
      'clicks': clicks,
    };

    test('asks for the generative AI scope from its first day, pages through and adds up', () async {
      final rows = [
        row('2026-05-19', 'https://example.com/a', 'bra', 10, 1),
        row('2026-05-19', 'https://example.com/a', 'usa', 5, 0),
        row('2026-05-20', 'https://example.com/b', 'zzz', 40, 2),
        row('2026-05-20', 'https://example.com/b', 'yyy', 2, 0),
      ];
      final bodies = <Map<String, Object?>>[];
      Future<http.Response> answer(http.Request r) async {
        final body = jsonDecode(r.body) as Map<String, Object?>;
        bodies.add(body);
        return _json({'rows': rows.skip(body['startRow']! as int).take(2).toList()});
      }

      final result = await sync(answer).run(db, window);
      expect(result.rows, 3, reason: 'unknown countries are one row');
      expect(bodies.first, containsPair('scope', 'generativeAi'));
      expect(bodies.first, containsPair('type', 'web'));
      expect(bodies.first, containsPair('startDate', '2026-05-18'));
      expect(bodies.first['dimensions'], ['date', 'page', 'country']);

      await sync(answer).run(db, window);
      await db
          .into(db.pageIndexStatuses)
          .insert(
            PageIndexStatusesCompanion.insert(
              property: _property,
              url: 'https://example.com/c',
              knownSince: DateTime.utc(2026),
              verdict: const Value('PASS'),
            ),
          );
      final report = await AiSearchReport.build(db, _property, from: '2026-05-01', to: '2026-05-31');
      expect(
        [for (final p in report.pages) (p.url, p.impressions, p.clicks)],
        [('https://example.com/b', 42, 2), ('https://example.com/a', 15, 1)],
        reason: 'a second sync replaces the days',
      );
      expect(report.absent, ['https://example.com/c']);
      final brazil = await AiSearchReport.build(db, _property, from: '2026-05-01', to: '2026-05-31', country: 'br');
      expect(brazil.impressions, 10);
      expect(await AiSearchReport.latestDay(db, _property), '2026-05-20');
    });

    test('asks nothing before the first day', () async {
      final result = await sync((_) async => fail('no request expected'))
          .run(db, const SyncWindow(apps: [], from: '2026-05-01', to: '2026-05-10'));
      expect(result.notes.single, contains('2026-05-18'));
    });
  });
}
