import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Headers that may carry credentials. They are never written to fixtures.
const _sensitiveHeaders = {
  'authorization',
  'cookie',
  'set-cookie',
  'proxy-authorization',
  'x-api-key',
  'x-goog-api-key',
  'developer-token',
};

/// Query parameters that may carry credentials. Their values are replaced.
const _sensitiveParams = {'key', 'api_key', 'apikey', 'access_token', 'token', 'client_secret', 'refresh_token'};

/// Request headers that never change the answer, so they are left out of
/// fixture names and cache keys.
const _neutralHeaders = {'user-agent', 'content-length', 'accept-encoding', 'connection'};

/// Bodies larger than this are stored gzipped in fixtures, to keep the
/// repository small. Google Play pages are over 1 MB.
const _gzipThreshold = 64 * 1024;

/// A real response saved for offline tests.
///
/// See docs/ARCHITECTURE.md, section Testing.
class Fixture {
  Fixture({
    required this.method,
    required this.url,
    required this.statusCode,
    required this.headers,
    required this.body,
  });

  factory Fixture.fromJson(Map<String, Object?> json) => Fixture(
    method: json['method'] as String,
    url: Uri.parse(json['url'] as String),
    statusCode: json['status'] as int,
    headers: (json['headers'] as Map).cast<String, String>(),
    body: json['body_gzip'] != null
        ? utf8.decode(gzip.decode(base64Decode(json['body_gzip'] as String)))
        : json['body'] as String,
  );

  final String method;
  final Uri url;
  final int statusCode;
  final Map<String, String> headers;
  final String body;

  Map<String, Object?> toJson() => {
    'method': method,
    'url': url.toString(),
    'status': statusCode,
    'headers': headers,
    if (body.length > _gzipThreshold) 'body_gzip': base64Encode(gzip.encode(utf8.encode(body))) else 'body': body,
  };

  /// The file name for a request, stable across runs.
  ///
  /// Readable host and path, plus a short hash of the method, URL, headers
  /// that change the answer and body, so requests that differ only in those
  /// get different files.
  static String fileNameFor(http.BaseRequest request) {
    final clean = redactUrl(request.url);
    final readable = '${request.method.toLowerCase()}_${clean.host}${clean.path}'
        .replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_')
        .replaceAll(RegExp(r'_+$'), '');
    final headers = varyHeaders(request.headers).entries.map((e) => '${e.key}=${e.value}').join('&');
    final body = request is http.Request ? request.body : '';
    final hash = sha256.convert(utf8.encode('${request.method} $clean $headers $body')).toString().substring(0, 10);
    final short = readable.length > 80 ? readable.substring(0, 80) : readable;
    return '${short}_$hash.json';
  }

  /// Request headers that may change the answer, without credentials, sorted.
  static Map<String, String> varyHeaders(Map<String, String> headers) {
    final keys =
        headers.keys
            .map((k) => k.toLowerCase())
            .where((k) => !_neutralHeaders.contains(k) && !_sensitiveHeaders.contains(k))
            .toList()
          ..sort();
    final lower = {for (final e in headers.entries) e.key.toLowerCase(): e.value};
    return {for (final k in keys) k: lower[k]!};
  }

  static Uri redactUrl(Uri url) {
    if (!url.queryParameters.keys.any((k) => _sensitiveParams.contains(k.toLowerCase()))) return url;
    return url.replace(
      queryParameters: {
        for (final e in url.queryParameters.entries)
          e.key: _sensitiveParams.contains(e.key.toLowerCase()) ? 'REDACTED' : e.value,
      },
    );
  }

  static Map<String, String> redactHeaders(Map<String, String> headers) => {
    for (final e in headers.entries)
      if (!_sensitiveHeaders.contains(e.key.toLowerCase())) e.key: e.value,
  };
}

/// Saves real responses as fixtures under a directory, like `test/fixtures/`.
///
/// Credentials in headers and query parameters are removed before saving.
class FixtureRecorder {
  FixtureRecorder(this.directory);

  final String directory;

  Future<File> record(http.BaseRequest request, int statusCode, Map<String, String> headers, List<int> body) async {
    final fixture = Fixture(
      method: request.method,
      url: Fixture.redactUrl(request.url),
      statusCode: statusCode,
      headers: Fixture.redactHeaders(headers),
      body: utf8.decode(body, allowMalformed: true),
    );
    final file = File(p.join(directory, Fixture.fileNameFor(request)));
    await file.parent.create(recursive: true);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(fixture.toJson()));
    return file;
  }
}

/// Thrown by [FixtureClient] when no fixture matches a request.
class MissingFixtureException implements Exception {
  MissingFixtureException(this.request, this.expectedFile);

  final String request;
  final String expectedFile;

  @override
  String toString() =>
      'No fixture for $request. Expected $expectedFile. Record it with the HTTP client in recording mode.';
}

/// An HTTP client that answers from saved fixtures and never hits the network.
class FixtureClient extends http.BaseClient {
  FixtureClient(this.directory);

  final String directory;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final file = File(p.join(directory, Fixture.fileNameFor(request)));
    if (!await file.exists()) {
      throw MissingFixtureException('${request.method} ${Fixture.redactUrl(request.url)}', file.path);
    }
    final fixture = Fixture.fromJson(jsonDecode(await file.readAsString()) as Map<String, Object?>);
    final bytes = utf8.encode(fixture.body);
    return http.StreamedResponse(
      Stream.value(bytes),
      fixture.statusCode,
      contentLength: bytes.length,
      headers: fixture.headers,
      request: request,
    );
  }
}
