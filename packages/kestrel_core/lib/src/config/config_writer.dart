import 'dart:convert';
import 'dart:io';

import 'config.dart';
import 'config_parser.dart';

/// Writes `kestrel.yaml`, for the desktop app's Settings page.
class ConfigWriter {
  const ConfigWriter();

  static const _header = '''
# Kestrel configuration, saved by the desktop app.
# Reference: https://github.com/4rthurmonteiro/kestrel/blob/main/docs/ARCHITECTURE.md#configuration
# You can edit this file, but comments are lost the next time the app saves it.
''';

  /// [config] as YAML. Text is always quoted (JSON strings are valid YAML),
  /// so a value never changes its meaning.
  String render(KestrelConfig config) {
    final out = StringBuffer(_header)
      ..writeln()
      ..writeln('report_currency: ${jsonEncode(config.reportCurrency)}')
      ..writeln('countries: ${jsonEncode(config.countries)}');
    if (config.appStoreProviderToken case final token?) out.writeln('app_store_provider_token: ${jsonEncode(token)}');

    out.writeln(config.apps.isEmpty ? '\napps: []' : '\napps:');
    for (final a in config.apps) {
      final fields = <String, Object?>{
        'id': a.id,
        'name': a.name,
        'about': ?a.about,
        'model': a.model.name,
        if (a.model == BusinessModel.free || a.monetization.isNotEmpty)
          'monetization': [for (final m in a.monetization) m.name],
        'app_store_id': ?a.appStoreId,
        'app_store_sku': ?a.appStoreSku,
        'play_package': ?a.playPackage,
        if (a.admobAppIds.isNotEmpty) 'admob_app_ids': a.admobAppIds,
        'ga4_property': ?a.ga4Property,
        if (a.seeds.isNotEmpty) 'seeds': a.seeds,
        if (a.track.isNotEmpty) 'track': a.track,
        'github_repo': ?a.githubRepo,
      };
      for (final (i, e) in fields.entries.indexed) {
        out.writeln('  ${i == 0 ? '-' : ' '} ${e.key}: ${jsonEncode(e.value)}');
      }
    }

    _map(out, 'website', {
      'search_console_property': ?config.website?.searchConsoleProperty,
      'sitemap': ?config.website?.sitemap,
      'drafts_dir': ?config.website?.draftsDir,
      'draft_template': ?config.website?.draftTemplate,
      if (config.website?.postsDirs case final dirs? when dirs.isNotEmpty) 'posts_dirs': dirs,
    });
    _map(out, 'storage', {
      'database': ?config.storage.databasePath,
      if (config.storage.rawResponseRetentionDays != StorageConfig.defaultRawResponseRetentionDays)
        'raw_response_retention_days': config.storage.rawResponseRetentionDays,
    });
    return out.toString();
  }

  static void _map(StringBuffer out, String name, Map<String, Object> fields) {
    if (fields.isEmpty) return;
    out.writeln('\n$name:');
    for (final e in fields.entries) {
      out.writeln('  ${e.key}: ${jsonEncode(e.value)}');
    }
  }

  /// Validates [config] and saves it to [path].
  ///
  /// Throws [ConfigException], leaving the file as it was, when [config] is
  /// not valid. A file edited by hand is first copied to `<path>.bak`, since
  /// its comments are lost. Returns the config as it was saved.
  Future<KestrelConfig> save(String path, KestrelConfig config) async {
    final yaml = render(config);
    const parser = ConfigParser();
    final saved = parser.parse(yaml);

    var file = File(path);
    await file.parent.create(recursive: true);
    if (await file.exists()) {
      // Write through a link rather than replace it.
      file = File(await file.resolveSymbolicLinks());
      final before = await file.readAsString();
      if (!_isOwn(before)) await file.copy('$path.bak');
    }
    // Rename over the original, so a crash never leaves half a file.
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(yaml, flush: true);
    await tmp.rename(file.path);
    return saved;
  }

  /// Whether [yaml] is exactly what [render] would write.
  bool _isOwn(String yaml) {
    try {
      return render(const ConfigParser().parse(yaml)) == yaml;
    } on ConfigException {
      return false;
    }
  }
}
