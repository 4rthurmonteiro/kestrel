import 'dart:io';

import 'package:yaml/yaml.dart';

import 'config.dart';

/// One problem found in `kestrel.yaml`.
class ConfigIssue {
  const ConfigIssue(this.path, this.message, {this.line});

  /// Dotted path to the field, like `apps[1].model`.
  final String path;
  final String message;

  /// 1-based line in the file, when known.
  final int? line;

  @override
  String toString() => line == null ? '$path: $message' : '$path (line $line): $message';
}

/// Thrown when `kestrel.yaml` cannot be used. Lists every problem found.
class ConfigException implements Exception {
  ConfigException(this.issues, {this.source});

  final List<ConfigIssue> issues;
  final String? source;

  @override
  String toString() {
    final where = source == null ? 'Invalid config' : 'Invalid config in $source';
    return '$where:\n${issues.map((i) => '  - $i').join('\n')}';
  }
}

/// Reads and validates `kestrel.yaml`.
///
/// Validation collects every issue instead of stopping at the first one, so
/// the user can fix the file in one pass.
class ConfigParser {
  const ConfigParser();

  static final _currency = RegExp(r'^[A-Z]{3}$');
  static final _country = RegExp(r'^[a-z]{2}$');
  static final _appId = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
  static final _appStoreId = RegExp(r'^[0-9]+$');
  static final _githubRepo = RegExp(r'^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$');
  static final _playPackage = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$');
  static final _admobAppId = RegExp(r'^ca-app-pub-[0-9]+~[0-9]+$');
  static final _ga4Property = RegExp(r'^[0-9]+$');

  static const _topKeys = {'report_currency', 'countries', 'apps', 'app_store_provider_token', 'website', 'storage'};
  static const _appKeys = {
    'id', 'name', 'about', 'model', 'monetization', 'app_store_id', 'app_store_sku', 'play_package', //
    'admob_app_ids', 'ga4_property', 'seeds', 'track', 'github_repo',
  };
  static const _websiteKeys = {'search_console_property', 'sitemap', 'drafts_dir', 'draft_template', 'posts_dirs'};
  static const _storageKeys = {'database', 'raw_response_retention_days'};

  Future<KestrelConfig> parseFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw ConfigException([ConfigIssue(path, 'file not found. Run `kestrel init` to create it.')]);
    }
    return parse(await file.readAsString(), source: path);
  }

  KestrelConfig parse(String yaml, {String? source}) {
    final YamlNode root;
    try {
      root = loadYamlNode(yaml, sourceUrl: source == null ? null : Uri.file(source));
    } on YamlException catch (e) {
      throw ConfigException([
        ConfigIssue('(file)', e.message, line: e.span == null ? null : e.span!.start.line + 1),
      ], source: source);
    }
    final ctx = _Context();
    final config = _parseRoot(root, ctx);
    if (ctx.issues.isNotEmpty) throw ConfigException(ctx.issues, source: source);
    return config!;
  }

  KestrelConfig? _parseRoot(YamlNode root, _Context ctx) {
    if (root is! YamlMap) {
      ctx.add('(root)', 'expected a map of settings', root);
      return null;
    }
    ctx.unknownKeys(root, _topKeys, '');

    final currency = ctx.requiredString(root, 'report_currency', 'report_currency');
    if (currency != null && !_currency.hasMatch(currency)) {
      ctx.add(
        'report_currency',
        'expected an ISO 4217 code in upper case, like BRL or USD',
        root.nodes['report_currency'],
      );
    }

    final countries = ctx.stringList(root, 'countries', 'countries', required: true) ?? [];
    for (var i = 0; i < countries.length; i++) {
      if (!_country.hasMatch(countries[i])) {
        ctx.add(
          'countries[$i]',
          'expected a two-letter country code in lower case, like br or us',
          (root.nodes['countries'] as YamlList).nodes[i],
        );
      }
    }
    _duplicates(countries, 'countries', ctx, root.nodes['countries']);

    final apps = <AppConfig>[];
    final appsNode = root.nodes['apps'];
    if (appsNode == null || appsNode.value == null) {
      ctx.add('apps', 'is required. List at least one app.', root);
    } else if (appsNode is! YamlList) {
      ctx.add('apps', 'expected a list of apps', appsNode);
    } else {
      final ids = <String>{};
      for (var i = 0; i < appsNode.nodes.length; i++) {
        final app = _parseApp(appsNode.nodes[i], 'apps[$i]', ctx);
        if (app == null) continue;
        if (!ids.add(app.id)) {
          ctx.add('apps[$i].id', 'duplicate app id "${app.id}"', appsNode.nodes[i]);
        }
        apps.add(app);
      }
    }

    final providerToken = ctx.optionalString(root, 'app_store_provider_token', 'app_store_provider_token');
    if (providerToken != null && !RegExp(r'^\d{4,12}$').hasMatch(providerToken)) {
      ctx.add(
        'app_store_provider_token',
        'expected the numeric provider token (pt) from App Store Connect, in quotes',
        root.nodes['app_store_provider_token'],
      );
    }

    WebsiteConfig? website;
    final websiteNode = root.nodes['website'];
    if (websiteNode != null && websiteNode.value != null) {
      if (websiteNode is! YamlMap) {
        ctx.add('website', 'expected a map', websiteNode);
      } else {
        ctx.unknownKeys(websiteNode, _websiteKeys, 'website');
        final property = ctx.optionalString(websiteNode, 'search_console_property', 'website.search_console_property');
        if (property != null &&
            !property.startsWith('sc-domain:') &&
            !property.startsWith('https://') &&
            !property.startsWith('http://')) {
          ctx.add(
            'website.search_console_property',
            'expected sc-domain:<domain> or a URL prefix like https://example.com/',
            websiteNode.nodes['search_console_property'],
          );
        }
        final sitemap = ctx.optionalString(websiteNode, 'sitemap', 'website.sitemap');
        if (sitemap != null) {
          final uri = Uri.tryParse(sitemap);
          if (uri == null || !const {'http', 'https'}.contains(uri.scheme) || uri.host.isEmpty) {
            ctx.add(
              'website.sitemap',
              'expected a full address like https://example.com/sitemap.xml',
              websiteNode.nodes['sitemap'],
            );
          }
        }
        final drafts = ctx.optionalString(websiteNode, 'drafts_dir', 'website.drafts_dir');
        website = WebsiteConfig(
          searchConsoleProperty: property,
          sitemap: sitemap,
          draftsDir: drafts,
          draftTemplate: ctx.optionalString(websiteNode, 'draft_template', 'website.draft_template'),
          postsDirs: List.unmodifiable(ctx.stringList(websiteNode, 'posts_dirs', 'website.posts_dirs') ?? const []),
        );
      }
    }

    var storage = const StorageConfig();
    final storageNode = root.nodes['storage'];
    if (storageNode != null && storageNode.value != null) {
      if (storageNode is! YamlMap) {
        ctx.add('storage', 'expected a map', storageNode);
      } else {
        ctx.unknownKeys(storageNode, _storageKeys, 'storage');
        final database = ctx.optionalString(storageNode, 'database', 'storage.database');
        var retention = StorageConfig.defaultRawResponseRetentionDays;
        final retentionNode = storageNode.nodes['raw_response_retention_days'];
        if (retentionNode != null) {
          final value = retentionNode.value;
          if (value is! int || value < 0) {
            ctx.add('storage.raw_response_retention_days', 'expected a whole number of days, 0 or more', retentionNode);
          } else {
            retention = value;
          }
        }
        storage = StorageConfig(databasePath: database, rawResponseRetentionDays: retention);
      }
    }

    if (ctx.issues.isNotEmpty) return null;
    return KestrelConfig(
      reportCurrency: currency!,
      countries: List.unmodifiable(countries),
      apps: List.unmodifiable(apps),
      appStoreProviderToken: providerToken,
      website: website,
      storage: storage,
    );
  }

  AppConfig? _parseApp(YamlNode node, String path, _Context ctx) {
    if (node is! YamlMap) {
      ctx.add(path, 'expected a map with id, name and model', node);
      return null;
    }
    final before = ctx.issues.length;
    ctx.unknownKeys(node, _appKeys, path);

    final id = ctx.requiredString(node, 'id', '$path.id');
    if (id != null && !_appId.hasMatch(id)) {
      ctx.add('$path.id', 'expected kebab case: lower case letters, digits and hyphens', node.nodes['id']);
    }
    final name = ctx.requiredString(node, 'name', '$path.name');

    final modelText = ctx.requiredString(node, 'model', '$path.model');
    BusinessModel? model;
    if (modelText != null) {
      model = BusinessModel.values.asNameMap()[modelText];
      if (model == null) ctx.add('$path.model', 'expected paid or free, got "$modelText"', node.nodes['model']);
    }

    final monetization = <Monetization>{};
    final monetizationText = ctx.stringList(node, 'monetization', '$path.monetization') ?? [];
    for (var i = 0; i < monetizationText.length; i++) {
      final value = Monetization.values.asNameMap()[monetizationText[i]];
      if (value == null) {
        ctx.add(
          '$path.monetization[$i]',
          'expected ads or subscription, got "${monetizationText[i]}"',
          (node.nodes['monetization'] as YamlList).nodes[i],
        );
      } else {
        monetization.add(value);
      }
    }
    if (model == BusinessModel.paid && monetizationText.isNotEmpty) {
      ctx.add('$path.monetization', 'only applies to free apps', node.nodes['monetization']);
    }
    if (model == BusinessModel.free && node.nodes['monetization'] == null) {
      ctx.add('$path.monetization', 'is required for free apps: ads, subscription or both', node);
    }

    final appStoreId = ctx.optionalString(node, 'app_store_id', '$path.app_store_id');
    if (appStoreId != null && !_appStoreId.hasMatch(appStoreId)) {
      ctx.add('$path.app_store_id', 'expected digits only, like "1234567890"', node.nodes['app_store_id']);
    }
    final playPackage = ctx.optionalString(node, 'play_package', '$path.play_package');
    if (playPackage != null && !_playPackage.hasMatch(playPackage)) {
      ctx.add('$path.play_package', 'expected a package name like com.example.app', node.nodes['play_package']);
    }
    if (appStoreId == null && playPackage == null) {
      ctx.add(path, 'needs app_store_id, play_package or both', node);
    }

    final admob = ctx.stringList(node, 'admob_app_ids', '$path.admob_app_ids') ?? [];
    for (var i = 0; i < admob.length; i++) {
      if (!_admobAppId.hasMatch(admob[i])) {
        ctx.add(
          '$path.admob_app_ids[$i]',
          'expected an AdMob app id like ca-app-pub-0000000000000000~0000000000',
          (node.nodes['admob_app_ids'] as YamlList).nodes[i],
        );
      }
    }
    if (admob.isNotEmpty && model != null && !monetization.contains(Monetization.ads)) {
      ctx.add(
        '$path.admob_app_ids',
        'is set but the app does not list ads in monetization',
        node.nodes['admob_app_ids'],
      );
    }

    final sku = ctx.optionalString(node, 'app_store_sku', '$path.app_store_sku');
    final about = ctx.optionalString(node, 'about', '$path.about');
    final githubRepo = ctx.optionalString(node, 'github_repo', '$path.github_repo');
    if (githubRepo != null && !_githubRepo.hasMatch(githubRepo)) {
      ctx.add('$path.github_repo', 'expected owner/repo, like am2-studio/my-app', node.nodes['github_repo']);
    }
    final ga4 = ctx.optionalString(node, 'ga4_property', '$path.ga4_property');
    if (ga4 != null && !_ga4Property.hasMatch(ga4)) {
      ctx.add('$path.ga4_property', 'expected the numeric GA4 property id', node.nodes['ga4_property']);
    }

    final seeds = ctx.stringList(node, 'seeds', '$path.seeds') ?? [];
    for (var i = 0; i < seeds.length; i++) {
      if (seeds[i].trim().isEmpty) {
        ctx.add('$path.seeds[$i]', 'is empty', (node.nodes['seeds'] as YamlList).nodes[i]);
      }
    }

    final track = ctx.stringList(node, 'track', '$path.track') ?? [];
    final trackSeen = <String>{};
    for (var i = 0; i < track.length; i++) {
      final k = track[i].toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
      if (k.isEmpty) {
        ctx.add('$path.track[$i]', 'is empty', (node.nodes['track'] as YamlList).nodes[i]);
      } else if (!trackSeen.add(k)) {
        ctx.add('$path.track[$i]', 'lists "$k" more than once', (node.nodes['track'] as YamlList).nodes[i]);
      }
    }

    if (ctx.issues.length != before) return null;
    return AppConfig(
      id: id!,
      name: name!,
      model: model!,
      monetization: Set.unmodifiable(monetization),
      appStoreId: appStoreId,
      appStoreSku: sku,
      playPackage: playPackage,
      admobAppIds: List.unmodifiable(admob),
      ga4Property: ga4,
      seeds: List.unmodifiable(seeds.map((s) => s.trim())),
      track: List.unmodifiable(trackSeen),
      about: about,
      githubRepo: githubRepo,
    );
  }

  void _duplicates(List<String> values, String path, _Context ctx, YamlNode? node) {
    final seen = <String>{};
    for (final v in values) {
      if (!seen.add(v)) ctx.add(path, 'lists "$v" more than once', node);
    }
  }
}

class _Context {
  final issues = <ConfigIssue>[];

  void add(String path, String message, YamlNode? node) {
    final line = node?.span.start.line;
    issues.add(ConfigIssue(path, message, line: line == null ? null : line + 1));
  }

  void unknownKeys(YamlMap map, Set<String> allowed, String prefix) {
    for (final key in map.nodes.keys) {
      final name = key is YamlNode ? key.value : key;
      if (!allowed.contains(name)) {
        final path = prefix.isEmpty ? '$name' : '$prefix.$name';
        add(path, 'unknown setting. Allowed here: ${allowed.join(', ')}', key is YamlNode ? key : map);
      }
    }
  }

  String? requiredString(YamlMap map, String key, String path) {
    final node = map.nodes[key];
    if (node == null || node.value == null) {
      add(path, 'is required', map);
      return null;
    }
    return _string(node, path);
  }

  String? optionalString(YamlMap map, String key, String path) {
    final node = map.nodes[key];
    if (node == null || node.value == null) return null;
    return _string(node, path);
  }

  String? _string(YamlNode node, String path) {
    final value = node.value;
    // Store ids are often written without quotes and parse as numbers.
    if (value is int) return value.toString();
    if (value is String && value.trim().isNotEmpty) return value.trim();
    add(path, 'expected text', node);
    return null;
  }

  List<String>? stringList(YamlMap map, String key, String path, {bool required = false}) {
    final node = map.nodes[key];
    if (node == null || node.value == null) {
      if (required) add(path, 'is required', map);
      return null;
    }
    if (node is! YamlList) {
      add(path, 'expected a list, like [a, b]', node);
      return null;
    }
    final result = <String>[];
    for (var i = 0; i < node.nodes.length; i++) {
      final s = _string(node.nodes[i], '$path[$i]');
      if (s != null) result.add(s);
    }
    if (required && result.isEmpty && node.nodes.isEmpty) add(path, 'must not be empty', node);
    return result;
  }
}
