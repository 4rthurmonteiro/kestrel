import 'dart:convert';

import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';

import '../runner.dart';

const _stores = {'app-store': Channel.appStore, 'google-play': Channel.googlePlay};

class MetadataCommand extends Command<int> {
  MetadataCommand() {
    addSubcommand(_Record());
    addSubcommand(_List());
    addSubcommand(_Delete());
    addSubcommand(_Compare());
  }

  @override
  String get name => 'metadata';

  @override
  String get description => 'Record store metadata changes and compare rankings before and after them.';
}

abstract class _MetadataSubcommand extends KestrelCommand {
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

  String describe(MetadataChangeRow c) => '#${c.id}  ${c.day}  ${c.appId}  ${c.channel.label}  ${c.note}';
}

class _Record extends _MetadataSubcommand {
  _Record() {
    argParser
      ..addOption('store', abbr: 's', allowed: _stores.keys, help: 'Required when the app is on both stores.')
      ..addOption('date', abbr: 'd', help: 'The day the change went live, YYYY-MM-DD. Defaults to today.')
      ..addOption('note', abbr: 'n', help: 'What changed, for example "New subtitle: Classic card duels".');
  }

  @override
  String get name => 'record';

  @override
  String get description => 'Record a change to an app\'s title, subtitle, keywords or description.';

  @override
  String get invocation =>
      'kestrel metadata record <app> --note "<what changed>" [--store <store>] [--date YYYY-MM-DD]';

  @override
  Future<int> run() => withDb((db, config) async {
    final args = argResults!;
    if (args.rest.length != 1) throw UsageException('Give one app id.', usage);
    final app = requireApp(config, args.rest.single);
    final note = (args['note'] as String?)?.trim() ?? '';
    if (note.isEmpty) throw UsageException('Say what changed with --note.', usage);

    final storeArg = args['store'] as String?;
    final available = [if (app.onAppStore) Channel.appStore, if (app.onGooglePlay) Channel.googlePlay];
    final Channel channel;
    if (storeArg != null) {
      channel = _stores[storeArg]!;
      if (!available.contains(channel)) throw CommandFailure('${app.id} is not on ${channel.label} in kestrel.yaml.');
    } else if (available.length == 1) {
      channel = available.single;
    } else {
      throw UsageException('${app.id} is on both stores. Choose one with --store.', usage);
    }

    final date = args['date'] as String? ?? dayKey(DateTime.now());
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) || DateTime.tryParse(date) == null) {
      throw UsageException('--date must be YYYY-MM-DD.', usage);
    }
    final change = await db.recordMetadataChange(app.id, channel, date, note);
    context.out.writeln('Recorded ${describe(change)}');
    return ExitCode.ok;
  });
}

class _List extends _MetadataSubcommand {
  @override
  String get name => 'list';

  @override
  String get description => 'List recorded metadata changes, newest first.';

  @override
  String get invocation => 'kestrel metadata list [app]';

  @override
  Future<int> run() => withDb((db, config) async {
    final rest = argResults!.rest;
    final apps = rest.isEmpty ? config.apps : [for (final id in rest) requireApp(config, id)];
    final changes = [for (final app in apps) ...await db.metadataChangesFor(app.id)]
      ..sort((a, b) => b.day.compareTo(a.day));
    if (changes.isEmpty) {
      context.out.writeln('No metadata changes recorded. Add one with: kestrel metadata record <app> --note "..."');
    }
    for (final c in changes) {
      context.out.writeln(describe(c));
    }
    return ExitCode.ok;
  });
}

class _Delete extends _MetadataSubcommand {
  @override
  String get name => 'delete';

  @override
  String get description => 'Delete a recorded metadata change by its number.';

  @override
  String get invocation => 'kestrel metadata delete <number>';

  @override
  Future<int> run() => withDb((db, config) async {
    final id = int.tryParse(argResults!.rest.firstOrNull?.replaceFirst('#', '') ?? '');
    if (id == null || argResults!.rest.length != 1) throw UsageException('Give one change number.', usage);
    if (!await db.deleteMetadataChange(id)) throw CommandFailure('No metadata change #$id.');
    context.out.writeln('Deleted #$id');
    return ExitCode.ok;
  });
}

class _Compare extends _MetadataSubcommand {
  _Compare() {
    argParser
      ..addOption('window', abbr: 'w', defaultsTo: '14', help: 'Days to compare on each side of the change.')
      ..addFlag('json', negatable: false, help: 'Print the comparison as JSON.');
  }

  @override
  String get name => 'compare';

  @override
  String get description =>
      'Compare average rankings before and after a change. The "after" days start on the day of the change.';

  @override
  String get invocation => 'kestrel metadata compare <number> [--window <days>]';

  @override
  Future<int> run() => withDb((db, config) async {
    final args = argResults!;
    final id = int.tryParse(args.rest.firstOrNull?.replaceFirst('#', '') ?? '');
    if (id == null || args.rest.length != 1) {
      throw UsageException('Give one change number. See them with: kestrel metadata list', usage);
    }
    final window = int.tryParse(args['window'] as String);
    if (window == null || window < 1 || window > 365) {
      throw UsageException('--window must be a whole number of days, 1 to 365.', usage);
    }
    final change = await db.metadataChange(id) ?? (throw CommandFailure('No metadata change #$id.'));
    final result = await db.compareAroundChange(change, window: window);

    if (args['json'] as bool) {
      context.out.writeln(const JsonEncoder.withIndent('  ').convert(result.toJson()));
      return ExitCode.ok;
    }
    final out = context.out
      ..writeln(describe(change))
      ..writeln('Average position, $window days before vs $window days from the change. Lower is better.')
      ..writeln();
    if (result.keywords.isEmpty) {
      out.writeln('No rankings in that window. Track keywords daily with "kestrel keywords track" to compare changes.');
      return ExitCode.ok;
    }
    final rows = [
      ['Keyword', 'Country', 'Before', 'After', 'Change', 'Days ranked'],
      for (final k in result.keywords)
        [
          k.keyword,
          k.country.toUpperCase(),
          _avg(k.averageBefore),
          _avg(k.averageAfter),
          _change(k),
          '${k.rankedBefore}/${k.daysBefore} -> ${k.rankedAfter}/${k.daysAfter}',
        ],
    ];
    final widths = [
      for (var i = 0; i < rows.first.length; i++) rows.map((r) => r[i].length).reduce((a, b) => a > b ? a : b),
    ];
    for (final row in rows) {
      out.writeln([for (var i = 0; i < row.length; i++) row[i].padRight(widths[i])].join('  ').trimRight());
    }
    return ExitCode.ok;
  });

  static String _avg(double? v) => v == null ? '-' : v.toStringAsFixed(1);

  static String _change(KeywordComparison k) {
    final c = k.change;
    if (c != null) return c.abs() < 0.05 ? '=' : (c > 0 ? '+${c.toStringAsFixed(1)}' : c.toStringAsFixed(1));
    if (k.rankedBefore == 0 && k.rankedAfter > 0) return 'entered';
    if (k.rankedBefore > 0 && k.rankedAfter == 0) return 'dropped out';
    return '-';
  }
}
