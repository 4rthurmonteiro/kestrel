import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/config.dart';
import '../config/config_parser.dart';
import '../credentials/credential_requirements.dart';
import '../credentials/credential_store.dart';
import '../credentials/file_credential_store.dart';
import '../http/kestrel_http_client.dart';
import '../storage/database.dart';

enum CheckStatus { ok, info, warning, error }

/// The result of one check.
///
/// Messages name settings, files and credential keys. They never contain a
/// credential value.
class CheckResult {
  const CheckResult(this.section, this.status, this.message, {this.hint});

  final String section;
  final CheckStatus status;
  final String message;

  /// What to do about it, when there is something to do.
  final String? hint;
}

/// A public endpoint Kestrel depends on.
class Endpoint {
  const Endpoint(this.label, this.url);

  final String label;
  final Uri url;
}

/// Public endpoints used for keyword research (phase 1).
final defaultEndpoints = <Endpoint>[
  Endpoint('App Store (iTunes Search API)', Uri.parse('https://itunes.apple.com/search?term=kestrel&limit=1')),
  Endpoint(
    'App Store (search hints)',
    Uri.parse(
      'https://search.itunes.apple.com/WebObjects/MZSearchHints.woa/wa/hints?clientApplication=Software&term=k',
    ),
  ),
  Endpoint('Google Play', Uri.parse('https://play.google.com/store')),
  Endpoint(
    'Google autocomplete',
    Uri.parse('https://suggestqueries.google.com/complete/search?client=firefox&q=kestrel'),
  ),
];

/// Checks config, credentials, storage and connectivity.
///
/// Shared by `kestrel doctor` and the desktop app.
class Doctor {
  Doctor({
    required this.configPath,
    required this.credentials,
    this.httpClient,
    this.endpoints,
    this.environment,
    this.timeout = const Duration(seconds: 10),
  });

  final String configPath;
  final FileCredentialStore credentials;

  /// Used for connectivity checks. When null, they are skipped.
  final http.Client? httpClient;

  final List<Endpoint>? endpoints;
  final Map<String, String>? environment;
  final Duration timeout;

  Future<List<CheckResult>> run() async {
    final results = <CheckResult>[];
    final config = await _checkConfig(results);
    final keys = await _checkCredentialsFile(results);
    if (config != null && keys != null) _checkRequirements(config, keys, results);
    await _checkDatabase(config, results);
    await _checkConnectivity(results);
    return results;
  }

  Future<KestrelConfig?> _checkConfig(List<CheckResult> results) async {
    const section = 'Config';
    try {
      final config = await const ConfigParser().parseFile(configPath);
      final apps = config.apps.length == 1 ? '1 app' : '${config.apps.length} apps';
      results.add(
        CheckResult(
          section,
          CheckStatus.ok,
          '$configPath is valid: $apps, countries ${config.countries.join(', ')}, report currency ${config.reportCurrency}',
        ),
      );
      return config;
    } on ConfigException catch (e) {
      for (final issue in e.issues) {
        results.add(CheckResult(section, CheckStatus.error, issue.toString()));
      }
      return null;
    }
  }

  Future<Set<String>?> _checkCredentialsFile(List<CheckResult> results) async {
    const section = 'Credentials';
    final path = credentials.path;
    switch (await credentials.permissionStatus()) {
      case FilePermissionStatus.missing:
        results.add(
          CheckResult(
            section,
            CheckStatus.warning,
            '$path does not exist',
            hint: 'Run `kestrel init` to create it with permission 600.',
          ),
        );
        return const {};
      case FilePermissionStatus.tooOpen:
        results.add(
          CheckResult(section, CheckStatus.error, '$path can be read by other users', hint: 'Run `chmod 600 $path`.'),
        );
      case FilePermissionStatus.ok:
        results.add(CheckResult(section, CheckStatus.ok, '$path exists with permission 600'));
      case FilePermissionStatus.unsupported:
        results.add(
          CheckResult(section, CheckStatus.info, '$path exists (permissions are not checked on this platform)'),
        );
    }
    try {
      return await credentials.keys();
    } on CredentialException catch (e) {
      results.add(CheckResult(section, CheckStatus.error, e.message));
      return null;
    }
  }

  void _checkRequirements(KestrelConfig config, Set<String> keys, List<CheckResult> results) {
    const section = 'Credentials';
    for (final r in credentialRequirements) {
      if (!r.appliesTo(config)) continue;
      final missing = r.keys.where((k) => !keys.contains(k)).toList();
      if (missing.isEmpty) {
        // Presence only. Expiry is checked once the service is integrated.
        results.add(CheckResult(section, CheckStatus.ok, '${r.label}: all ${r.keys.length} keys set'));
      } else {
        results.add(
          CheckResult(
            section,
            CheckStatus.info,
            '${r.label}: missing ${missing.join(', ')} (used from phase ${r.phase})',
          ),
        );
      }
    }
  }

  Future<void> _checkDatabase(KestrelConfig? config, List<CheckResult> results) async {
    const section = 'Storage';
    final path = KestrelDatabase.pathFor(config?.storage ?? const StorageConfig(), environment: environment);
    final db = KestrelDatabase.open(path);
    try {
      await db.customSelect('SELECT 1').get();
      results.add(CheckResult(section, CheckStatus.ok, '$path opens (schema version ${db.schemaVersion})'));
    } on Object catch (e) {
      results.add(CheckResult(section, CheckStatus.error, 'Cannot open $path: $e'));
    } finally {
      await db.close();
    }
  }

  Future<void> _checkConnectivity(List<CheckResult> results) async {
    const section = 'Connectivity';
    final client = httpClient;
    if (client == null) {
      results.add(const CheckResult(section, CheckStatus.info, 'Skipped (offline)'));
      return;
    }
    await Future.wait(
      (endpoints ?? defaultEndpoints).map((e) async {
        try {
          final response = await client.get(e.url).timeout(timeout);
          // Any answer means the host is reachable. A block shows as 403 or 429.
          final status = response.statusCode == 403 || response.statusCode == 429
              ? CheckStatus.warning
              : CheckStatus.ok;
          return CheckResult(section, status, '${e.label}: reachable (HTTP ${response.statusCode})');
        } on Object catch (error) {
          return CheckResult(
            section,
            CheckStatus.error,
            '${e.label}: unreachable (${_describe(error)})',
            hint: 'Check your network connection or proxy.',
          );
        }
      }),
    ).then(results.addAll);
  }

  /// A one-line cause, without URLs (they could carry a key).
  static String _describe(Object error) {
    final cause = error is HttpRetryException ? error.lastError : error;
    final text = switch (cause) {
      SocketException(:final message, :final osError) => osError == null ? message : '$message: ${osError.message}',
      http.ClientException(:final message) => message,
      TimeoutException() => 'timed out',
      _ => cause.toString(),
    };
    final line = text.split('\n').first.trim();
    return line.length > 120 ? '${line.substring(0, 117)}...' : line;
  }
}
