import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

/// A response kept in a cache.
class CachedResponse {
  CachedResponse({required this.statusCode, required this.headers, required this.body, required this.expiresAt});

  factory CachedResponse.fromJson(Map<String, Object?> json) => CachedResponse(
    statusCode: json['status'] as int,
    headers: (json['headers'] as Map).cast<String, String>(),
    body: base64Decode(json['body'] as String),
    expiresAt: DateTime.parse(json['expires_at'] as String),
  );

  final int statusCode;
  final Map<String, String> headers;
  final List<int> body;
  final DateTime expiresAt;

  bool isFresh(DateTime now) => now.isBefore(expiresAt);

  Map<String, Object?> toJson() => {
    'status': statusCode,
    'headers': headers,
    'body': base64Encode(body),
    'expires_at': expiresAt.toUtc().toIso8601String(),
  };
}

/// Stores responses to avoid asking a service the same thing twice.
abstract interface class HttpCache {
  Future<CachedResponse?> get(String key);
  Future<void> put(String key, CachedResponse response);
  Future<void> clear();
}

/// A cache that lives as long as the process.
class MemoryHttpCache implements HttpCache {
  final _entries = <String, CachedResponse>{};

  @override
  Future<CachedResponse?> get(String key) async => _entries[key];

  @override
  Future<void> put(String key, CachedResponse response) async => _entries[key] = response;

  @override
  Future<void> clear() async => _entries.clear();
}

/// A cache on disk, one JSON file per response, so it survives between runs.
class FileHttpCache implements HttpCache {
  FileHttpCache(this.directory);

  final String directory;

  File _file(String key) => File(p.join(directory, '${sha256.convert(utf8.encode(key))}.json'));

  @override
  Future<CachedResponse?> get(String key) async {
    final file = _file(key);
    if (!await file.exists()) return null;
    try {
      return CachedResponse.fromJson(jsonDecode(await file.readAsString()) as Map<String, Object?>);
    } on FormatException {
      await file.delete();
      return null;
    }
  }

  @override
  Future<void> put(String key, CachedResponse response) async {
    final file = _file(key);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(response.toJson()));
  }

  @override
  Future<void> clear() async {
    final dir = Directory(directory);
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
