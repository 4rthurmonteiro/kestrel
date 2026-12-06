import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../version.dart';
import 'fixtures.dart';
import 'http_cache.dart';

/// When and how to retry a failed request.
class RetryPolicy {
  const RetryPolicy({
    this.maxAttempts = 4,
    this.baseDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 30),
  });

  /// Never retries.
  static const none = RetryPolicy(maxAttempts: 1);

  /// Total attempts, including the first one.
  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;

  /// Rate limited, or a temporary server error.
  bool shouldRetryStatus(int status) => status == 429 || status == 408 || (status >= 500 && status != 501);

  /// Exponential backoff with full jitter: a random delay between zero and
  /// `baseDelay * 2^(attempt - 1)`, capped at [maxDelay].
  Duration delayFor(int attempt, Random random) {
    final cap = baseDelay.inMicroseconds * pow(2, attempt - 1);
    final capped = min(cap, maxDelay.inMicroseconds.toDouble());
    return Duration(microseconds: (random.nextDouble() * capped).round());
  }
}

/// Thrown when a request fails after every retry.
class HttpRetryException implements Exception {
  HttpRetryException(this.url, this.attempts, this.lastError);

  final Uri url;
  final int attempts;
  final Object lastError;

  @override
  String toString() => 'Request to ${Fixture.redactUrl(url)} failed after $attempts attempts: $lastError';
}

/// The HTTP client every source uses.
///
/// It respects each service: per-host rate limiting, retries with backoff on
/// 429 and 5xx, an optional cache, and a recording mode that saves real
/// responses as fixtures. See docs/ARCHITECTURE.md, section Data source policy.
class KestrelHttpClient extends http.BaseClient {
  KestrelHttpClient({
    http.Client? inner,
    this.retry = const RetryPolicy(),
    Map<String, Duration> rateLimits = const {},
    this.defaultMinInterval = const Duration(milliseconds: 250),
    this.timeout = const Duration(seconds: 30),
    this.cache,
    this.recorder,
    this.userAgent = 'kestrel/$kestrelVersion',
    Future<void> Function(Duration)? sleep,
    DateTime Function()? clock,
    Random? random,
  }) : _inner = inner ?? http.Client(),
       _rateLimits = Map.of(rateLimits),
       _sleep = sleep ?? Future<void>.delayed,
       _clock = clock ?? DateTime.now,
       _random = random ?? Random();

  final http.Client _inner;
  final RetryPolicy retry;
  final Map<String, Duration> _rateLimits;

  /// Minimum time between two requests to the same host, when the host has
  /// no entry in the rate limits.
  final Duration defaultMinInterval;

  /// Time limit for one attempt.
  final Duration timeout;

  final HttpCache? cache;

  /// When set, every response is saved as a fixture.
  final FixtureRecorder? recorder;

  final String userAgent;

  final Future<void> Function(Duration) _sleep;
  final DateTime Function() _clock;
  final Random _random;

  /// When each host may receive its next request.
  final _nextSlot = <String, DateTime>{};

  /// Minimum interval between requests to [host].
  Duration minIntervalFor(String host) => _rateLimits[host] ?? defaultMinInterval;

  void setRateLimit(String host, Duration minInterval) => _rateLimits[host] = minInterval;

  /// A GET that uses the cache when [cacheFor] is given.
  ///
  /// Only successful responses are cached.
  Future<http.Response> getCached(Uri url, {Map<String, String>? headers, Duration? cacheFor}) {
    final request = http.Request('GET', url);
    if (headers != null) request.headers.addAll(headers);
    return fetch(request, cacheFor: cacheFor);
  }

  /// Sends [request] and reads the whole response, using the cache when
  /// [cacheFor] is given. Works for any method: the cache key covers the
  /// method, URL, headers and body. Only successful responses are cached.
  Future<http.Response> fetch(http.Request request, {Duration? cacheFor}) async {
    final c = cache;
    final key = cacheFor == null ? null : requestKey(request);
    if (c != null && key != null) {
      final hit = await c.get(key);
      if (hit != null && hit.isFresh(_clock())) {
        return http.Response.bytes(hit.body, hit.statusCode, headers: hit.headers, request: request);
      }
    }
    final response = await http.Response.fromStream(await send(request));
    if (c != null && key != null && response.statusCode >= 200 && response.statusCode < 300) {
      await c.put(
        key,
        CachedResponse(
          statusCode: response.statusCode,
          headers: response.headers,
          body: response.bodyBytes,
          expiresAt: _clock().add(cacheFor!),
        ),
      );
    }
    return response;
  }

  /// A stable key for a request: method, URL, headers that change the
  /// answer, and a hash of the body.
  static String requestKey(http.BaseRequest request) {
    final headers = Fixture.varyHeaders(request.headers);
    final body = request is http.Request ? request.bodyBytes : const <int>[];
    return '${request.method} ${request.url} ${headers.entries.map((e) => '${e.key}=${e.value}').join('&')} '
        '${body.isEmpty ? '' : sha256.convert(body)}';
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    request.headers.putIfAbsent('user-agent', () => userAgent);
    // A request body can be sent only once, so keep a copy for retries.
    final replayable = request is http.Request;
    final attempts = replayable ? retry.maxAttempts : 1;

    Object? lastError;
    for (var attempt = 1; attempt <= attempts; attempt++) {
      final current = attempt == 1 ? request : _copy(request as http.Request);
      await _waitForSlot(request.url.host);
      try {
        final streamed = await _inner.send(current).timeout(timeout);
        if (attempt < attempts && retry.shouldRetryStatus(streamed.statusCode)) {
          await streamed.stream.drain<void>();
          lastError = 'HTTP ${streamed.statusCode}';
          await _sleep(_retryAfter(streamed.headers) ?? retry.delayFor(attempt, _random));
          continue;
        }
        return await _maybeRecord(current, streamed);
      } on Object catch (e) {
        if (!_isTransient(e)) rethrow;
        lastError = e;
        if (attempt < attempts) await _sleep(retry.delayFor(attempt, _random));
      }
    }
    throw HttpRetryException(request.url, attempts, lastError!);
  }

  @override
  void close() => _inner.close();

  Future<void> _waitForSlot(String host) async {
    final now = _clock();
    final slot = _nextSlot[host];
    final start = slot == null || slot.isBefore(now) ? now : slot;
    // Reserve the slot before waiting, so concurrent requests queue up.
    _nextSlot[host] = start.add(minIntervalFor(host));
    final wait = start.difference(now);
    if (wait > Duration.zero) await _sleep(wait);
  }

  Duration? _retryAfter(Map<String, String> headers) {
    final value = headers['retry-after'];
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    if (seconds == null) return null;
    final d = Duration(seconds: seconds);
    return d > retry.maxDelay ? retry.maxDelay : d;
  }

  static bool _isTransient(Object e) =>
      e is TimeoutException || e is SocketException || e is HttpException || e is http.ClientException;

  static http.Request _copy(http.Request original) {
    final copy = http.Request(original.method, original.url)
      ..headers.addAll(original.headers)
      ..followRedirects = original.followRedirects
      ..maxRedirects = original.maxRedirects
      ..persistentConnection = original.persistentConnection;
    if (original.bodyBytes.isNotEmpty) copy.bodyBytes = original.bodyBytes;
    return copy;
  }

  Future<http.StreamedResponse> _maybeRecord(http.BaseRequest request, http.StreamedResponse response) async {
    final r = recorder;
    if (r == null) return response;
    final bytes = await response.stream.toBytes();
    await r.record(request, response.statusCode, response.headers, bytes);
    return http.StreamedResponse(
      Stream.value(bytes),
      response.statusCode,
      contentLength: bytes.length,
      headers: response.headers,
      request: response.request,
      reasonPhrase: response.reasonPhrase,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
    );
  }
}
