import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:test/test.dart';

/// A fake clock that only moves when the client sleeps.
class _Time {
  DateTime now = DateTime.utc(2026, 12, 6);
  final sleeps = <Duration>[];

  Future<void> sleep(Duration d) async {
    sleeps.add(d);
    now = now.add(d);
  }
}

void main() {
  late _Time time;

  setUp(() => time = _Time());

  KestrelHttpClient client(
    MockClientHandler handler, {
    RetryPolicy retry = const RetryPolicy(),
    Map<String, Duration> rateLimits = const {},
    Duration defaultMinInterval = Duration.zero,
    HttpCache? cache,
    FixtureRecorder? recorder,
  }) => KestrelHttpClient(
    inner: MockClient(handler),
    retry: retry,
    rateLimits: rateLimits,
    defaultMinInterval: defaultMinInterval,
    cache: cache,
    recorder: recorder,
    sleep: time.sleep,
    clock: () => time.now,
    random: Random(1),
  );

  final url = Uri.parse('https://itunes.apple.com/search?term=roguelike');

  group('retries', () {
    test('retry on 429 and 5xx, then succeed', () async {
      final statuses = [429, 503, 200];
      var calls = 0;
      final c = client((_) async => http.Response('ok', statuses[calls++]));
      final response = await c.get(url);
      expect(response.statusCode, 200);
      expect(calls, 3);
      expect(time.sleeps, hasLength(2));
    });

    test('back off exponentially, with jitter, up to the cap', () {
      const policy = RetryPolicy(baseDelay: Duration(seconds: 1), maxDelay: Duration(seconds: 5));
      final random = Random(7);
      for (var attempt = 1; attempt <= 6; attempt++) {
        final cap = min(1000 * pow(2, attempt - 1), 5000);
        final d = policy.delayFor(attempt, random).inMilliseconds;
        expect(d, inInclusiveRange(0, cap));
      }
    });

    test('honor Retry-After', () async {
      var calls = 0;
      final c = client(
        (_) async => calls++ == 0 ? http.Response('', 429, headers: {'retry-after': '3'}) : http.Response('ok', 200),
      );
      await c.get(url);
      expect(time.sleeps, [const Duration(seconds: 3)]);
    });

    test('return the last response when retries run out', () async {
      var calls = 0;
      final c = client((_) async {
        calls++;
        return http.Response('down', 503);
      }, retry: const RetryPolicy(maxAttempts: 3));
      final response = await c.get(url);
      expect(response.statusCode, 503);
      expect(calls, 3);
    });

    test('do not retry client errors', () async {
      var calls = 0;
      final c = client((_) async {
        calls++;
        return http.Response('nope', 404);
      });
      expect((await c.get(url)).statusCode, 404);
      expect(calls, 1);
    });

    test('retry network errors and give up with a clear error', () async {
      var calls = 0;
      final c = client((_) async {
        calls++;
        throw const SocketException('connection reset');
      }, retry: const RetryPolicy(maxAttempts: 2));
      await expectLater(c.get(url), throwsA(isA<HttpRetryException>()));
      expect(calls, 2);
    });

    test('resend the request body on retry', () async {
      final bodies = <String>[];
      final c = client((r) async {
        bodies.add(r.body);
        return http.Response('', bodies.length == 1 ? 500 : 200);
      });
      await c.post(url, body: 'payload');
      expect(bodies, ['payload', 'payload']);
    });
  });

  group('rate limiting', () {
    test('space requests to the same host', () async {
      final c = client(
        (_) async => http.Response('ok', 200),
        rateLimits: {'itunes.apple.com': const Duration(seconds: 2)},
      );
      await c.get(url);
      await c.get(url);
      await c.get(url);
      expect(time.sleeps, [const Duration(seconds: 2), const Duration(seconds: 2)]);
    });

    test('hosts are limited independently', () async {
      final c = client((_) async => http.Response('ok', 200), defaultMinInterval: const Duration(seconds: 1));
      await c.get(url);
      await c.get(Uri.parse('https://play.google.com/store'));
      expect(time.sleeps, isEmpty);
    });

    test('no wait once the interval has passed', () async {
      final c = client((_) async => http.Response('ok', 200), defaultMinInterval: const Duration(seconds: 1));
      await c.get(url);
      time.now = time.now.add(const Duration(seconds: 5));
      await c.get(url);
      expect(time.sleeps, isEmpty);
    });
  });

  group('cache', () {
    test('serve fresh entries and refetch after the TTL', () async {
      var calls = 0;
      final c = client((_) async => http.Response('v${++calls}', 200), cache: MemoryHttpCache());
      expect((await c.getCached(url, cacheFor: const Duration(hours: 1))).body, 'v1');
      expect((await c.getCached(url, cacheFor: const Duration(hours: 1))).body, 'v1');
      time.now = time.now.add(const Duration(hours: 2));
      expect((await c.getCached(url, cacheFor: const Duration(hours: 1))).body, 'v2');
    });

    test('POST bodies and vary headers are part of the cache key', () async {
      var calls = 0;
      final c = client(
        (r) async => http.Response('${r.body}${r.headers['x-apple-store-front']}${++calls}', 200),
        cache: MemoryHttpCache(),
      );
      Future<String> post(String body) =>
          c.fetch(http.Request('POST', url)..body = body, cacheFor: const Duration(hours: 1)).then((r) => r.body);
      expect(await post('a'), 'anull1');
      expect(await post('a'), 'anull1');
      expect(await post('b'), 'bnull2');
      final br = await c.getCached(url, headers: {'X-Apple-Store-Front': 'br'}, cacheFor: const Duration(hours: 1));
      final us = await c.getCached(url, headers: {'X-Apple-Store-Front': 'us'}, cacheFor: const Duration(hours: 1));
      expect(br.body, isNot(us.body));
    });

    test('skip the cache without a TTL and never cache errors', () async {
      var calls = 0;
      final c = client((_) async => http.Response('x', ++calls == 1 ? 404 : 200), cache: MemoryHttpCache());
      expect((await c.getCached(url, cacheFor: const Duration(hours: 1))).statusCode, 404);
      expect((await c.getCached(url, cacheFor: const Duration(hours: 1))).statusCode, 200);
      await c.getCached(url);
      expect(calls, 3);
    });

    test('file cache survives a new client', () async {
      final dir = await Directory.systemTemp.createTemp('kestrel_cache');
      addTearDown(() => dir.delete(recursive: true));
      var calls = 0;
      handler(http.Request _) async => http.Response('v${++calls}', 200);
      await client(handler, cache: FileHttpCache(dir.path)).getCached(url, cacheFor: const Duration(days: 1));
      final second = await client(
        handler,
        cache: FileHttpCache(dir.path),
      ).getCached(url, cacheFor: const Duration(days: 1));
      expect(second.body, 'v1');
      expect(calls, 1);
    });
  });

  group('fixtures', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('kestrel_fixtures'));
    tearDown(() => dir.delete(recursive: true));

    test('record responses and replay them offline', () async {
      final recording = client(
        (_) async => http.Response('{"results":[]}', 200, headers: {'content-type': 'application/json'}),
        recorder: FixtureRecorder(dir.path),
      );
      expect((await recording.get(url)).body, '{"results":[]}');
      expect(dir.listSync(), hasLength(1));

      final replay = FixtureClient(dir.path);
      final response = await replay.get(url);
      expect(response.statusCode, 200);
      expect(jsonDecode(response.body), {'results': <Object>[]});

      await expectLater(
        replay.get(Uri.parse('https://itunes.apple.com/search?term=other')),
        throwsA(isA<MissingFixtureException>()),
      );
    });

    test('requests that differ in body or headers get different fixtures', () async {
      var n = 0;
      final c = client((_) async => http.Response('r${++n}', 200), recorder: FixtureRecorder(dir.path));
      await c.post(url, body: 'a');
      await c.post(url, body: 'b');
      await c.get(url, headers: {'X-Apple-Store-Front': '143503'});
      await c.get(url, headers: {'X-Apple-Store-Front': '143441'});
      expect(dir.listSync(), hasLength(4));
      final replay = FixtureClient(dir.path);
      expect((await replay.post(url, body: 'b')).body, 'r2');
      expect((await replay.get(url, headers: {'X-Apple-Store-Front': '143441'})).body, 'r4');
    });

    test('large bodies are stored gzipped and replay unchanged', () async {
      final big = 'é${'x' * 200000}';
      final c = client(
        (_) async => http.Response(big, 200, headers: {'content-type': 'text/html; charset=utf-8'}),
        recorder: FixtureRecorder(dir.path),
      );
      await c.get(url);
      final file = dir.listSync().single as File;
      expect(file.lengthSync(), lessThan(10000));
      expect((await FixtureClient(dir.path).get(url)).body, big);
    });

    test('never save credentials', () async {
      final secretUrl = Uri.parse('https://example.com/api?q=a&key=SECRET1');
      final c = client(
        (_) async => http.Response('ok', 200, headers: {'set-cookie': 'SECRET2'}),
        recorder: FixtureRecorder(dir.path),
      );
      await c.get(secretUrl, headers: {'Authorization': 'Bearer SECRET3'});
      final saved = (dir.listSync().single as File).readAsStringSync();
      for (final s in ['SECRET1', 'SECRET2', 'SECRET3']) {
        expect(saved, isNot(contains(s)));
      }
      expect(saved, contains('REDACTED'));
      // The replay finds it from the real URL.
      expect((await FixtureClient(dir.path).get(secretUrl)).body, 'ok');
    });
  });

  test('send a generic user agent', () async {
    String? agent;
    final c = client((r) async {
      agent = r.headers['user-agent'];
      return http.Response('', 200);
    });
    await c.get(url);
    expect(agent, 'kestrel/$kestrelVersion');
  });
}
