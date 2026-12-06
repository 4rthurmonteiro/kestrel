import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

import '../runner.dart';
import 'period.dart';

/// Tracked store links and results per campaign.
class CampaignCommand extends Command<int> {
  CampaignCommand() {
    addSubcommand(_Link());
    addSubcommand(_List());
    addSubcommand(_Delete());
    addSubcommand(_Report());
  }

  @override
  String get name => 'campaign';

  @override
  String get description => 'Make tracked store links for a campaign and see its page views, downloads and revenue.';
}

abstract class _CampaignSubcommand extends KestrelCommand {
  Future<int> withDb(Future<int> Function(KestrelDatabase db, KestrelConfig config) body) async {
    final config = await loadConfig();
    final db = openDatabase(config);
    try {
      await db.syncApps(config.apps);
      return await body(db, config);
    } finally {
      await db.close();
    }
  }
}

class _Link extends _CampaignSubcommand {
  _Link() {
    argParser
      ..addOption('source', help: 'utm_source on Google Play, like newsletter or instagram.', defaultsTo: 'kestrel')
      ..addOption('medium', help: 'utm_medium on Google Play, like email, social or cpc.', defaultsTo: 'link')
      ..addOption('note', abbr: 'n', help: 'What the campaign is, for your own reference.')
      ..addFlag('json', negatable: false, help: 'Print the campaign as JSON.');
  }

  @override
  String get name => 'link';

  @override
  String get description =>
      'Make App Store and Google Play links for a campaign and save it. The name becomes the App Store campaign '
      'token (ct) and the Google Play utm_campaign, so results from both stores match.';

  @override
  String get invocation => 'kestrel campaign link <app> <name> [--source <source>] [--medium <medium>]';

  @override
  Future<int> run() => withDb((db, config) async {
    final args = argResults!;
    if (args.rest.length != 2) throw UsageException('Give an app and a campaign name.', usage);
    final app = requireApp(config, args.rest[0]);
    final name = args.rest[1];
    final source = args['source'] as String;
    final medium = args['medium'] as String;
    final CampaignLinks links;
    try {
      links = CampaignLinks.forApp(
        app,
        name,
        providerToken: config.appStoreProviderToken,
        source: source,
        medium: medium,
      );
    } on CampaignException catch (e) {
      throw CommandFailure(e.message);
    }
    final existed = (await db.storedCampaigns(appId: app.id)).any((c) => c.name == name);
    await db.saveCampaign(
      appId: app.id,
      name: name,
      source: source.trim(),
      medium: medium.trim(),
      note: args['note'] as String?,
      links: links,
    );
    final out = context.out;
    if (args['json'] as bool) {
      out.writeln(
        const JsonEncoder.withIndent('  ').convert({
          'app': app.id,
          'name': name,
          'source': source.trim(),
          'medium': medium.trim(),
          'app_store_url': links.appStore?.toString(),
          'google_play_url': links.googlePlay?.toString(),
        }),
      );
      return ExitCode.ok;
    }
    out.writeln('${existed ? 'Updated' : 'Saved'} campaign "$name" for ${app.id}.');
    if (links.appStore != null) out.writeln('App Store:   ${links.appStore}');
    if (links.googlePlay != null) out.writeln('Google Play: ${links.googlePlay}');
    if (app.onAppStore && links.appStore == null) {
      out.writeln(
        'No App Store link: set app_store_provider_token in $configPath (App Store Connect, Analytics, '
        'Acquisition, Campaigns, Generate a link).',
      );
    }
    out.writeln('Results appear in "kestrel campaign report ${app.id}" after "kestrel sync".');
    return ExitCode.ok;
  });
}

class _List extends _CampaignSubcommand {
  _List() {
    argParser
      ..addOption('app', abbr: 'a', help: 'Only this app.')
      ..addFlag('json', negatable: false, help: 'Print the campaigns as JSON.');
  }

  @override
  String get name => 'list';

  @override
  String get description => 'List saved campaigns and their links.';

  @override
  Future<int> run() => withDb((db, config) async {
    final args = argResults!;
    final appId = args['app'] as String?;
    if (appId != null) requireApp(config, appId);
    final campaigns = await db.storedCampaigns(appId: appId);
    final out = context.out;
    if (args['json'] as bool) {
      out.writeln(
        const JsonEncoder.withIndent('  ').convert([
          for (final c in campaigns)
            {
              'app': c.appId,
              'name': c.name,
              'source': c.source,
              'medium': c.medium,
              'note': c.note,
              'app_store_url': c.appStoreUrl,
              'google_play_url': c.googlePlayUrl,
              'created_at': c.createdAt.toUtc().toIso8601String(),
            },
        ]),
      );
      return ExitCode.ok;
    }
    if (campaigns.isEmpty) {
      out.writeln('No campaigns yet. Make one with "kestrel campaign link <app> <name>".');
      return ExitCode.ok;
    }
    for (final c in campaigns) {
      out.writeln('${c.appId}  ${c.name}  ${c.source}/${c.medium}${c.note == null ? '' : '  ${c.note}'}');
      if (c.appStoreUrl != null) out.writeln('  App Store:   ${c.appStoreUrl}');
      if (c.googlePlayUrl != null) out.writeln('  Google Play: ${c.googlePlayUrl}');
    }
    return ExitCode.ok;
  });
}

class _Delete extends _CampaignSubcommand {
  @override
  String get name => 'delete';

  @override
  String get description => 'Delete a saved campaign and its stored results. Links already shared keep working.';

  @override
  String get invocation => 'kestrel campaign delete <app> <name>';

  @override
  Future<int> run() => withDb((db, config) async {
    final args = argResults!;
    if (args.rest.length != 2) throw UsageException('Give an app and a campaign name.', usage);
    final app = requireApp(config, args.rest[0]);
    if (!await db.deleteCampaign(app.id, args.rest[1])) {
      throw CommandFailure('No campaign "${args.rest[1]}" for ${app.id}.');
    }
    context.out.writeln('Deleted campaign "${args.rest[1]}" for ${app.id}.');
    return ExitCode.ok;
  });
}

class _Report extends _CampaignSubcommand {
  _Report() {
    argParser
      ..addOption('format', abbr: 'f', allowed: ReportFormat.values.map((f) => f.name), defaultsTo: 'terminal')
      ..addOption('output', abbr: 'o', help: 'Write the report to this file instead of the terminal.');
    addPeriodOptions(argParser, defaultDays: 30);
  }

  @override
  String get name => 'report';

  @override
  String get description =>
      'Page views, downloads, conversion and revenue per campaign, from data saved by "kestrel sync".';

  @override
  String get invocation => 'kestrel campaign report <app> [--days 30 | --from <day> --to <day>]';

  @override
  Future<int> run() => withDb((db, config) async {
    final args = argResults!;
    if (args.rest.length != 1) throw UsageException('Name one app.', usage);
    final app = requireApp(config, args.rest.single);
    final period = readPeriod(args, usage);
    final report = await CampaignReport.build(
      db,
      app,
      from: period.from,
      to: period.to,
      reportCurrency: config.reportCurrency,
    );
    final rendered = renderCampaignReport(report, ReportFormat.values.byName(args['format'] as String));
    final output = args['output'] as String?;
    if (output == null) {
      context.out.write(rendered);
    } else {
      final file = File(p.isAbsolute(output) ? output : p.join(context.workingDirectory, output));
      await file.parent.create(recursive: true);
      await file.writeAsString(rendered);
      context.out.writeln('Wrote ${file.path}');
    }
    return ExitCode.ok;
  });
}
