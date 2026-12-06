import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:kestrel_core/kestrel_core.dart';

/// Adds `--from`, `--to` and `--days` to a command.
void addPeriodOptions(ArgParser parser, {required int defaultDays}) {
  parser
    ..addOption('from', help: 'First day, YYYY-MM-DD.')
    ..addOption('to', help: 'Last day, YYYY-MM-DD. Defaults to yesterday.')
    ..addOption('days', help: 'Number of days ending on --to.', defaultsTo: '$defaultDays');
}

/// The period the options name. Store reports lag a day, so the default
/// ends yesterday.
({String from, String to}) readPeriod(ArgResults args, String usage, {DateTime? now}) {
  DateTime day(String name) {
    final value = args[name] as String;
    final parsed = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ? DateTime.tryParse(value) : null;
    if (parsed == null) throw UsageException('--$name must be a date like 2026-12-01.', usage);
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  final today = now ?? DateTime.now();
  final to = args['to'] == null ? DateTime.utc(today.year, today.month, today.day - 1) : day('to');
  final DateTime from;
  if (args['from'] != null) {
    from = day('from');
  } else {
    final days = int.tryParse(args['days'] as String);
    if (days == null || days < 1 || days > 400) throw UsageException('--days must be between 1 and 400.', usage);
    from = to.subtract(Duration(days: days - 1));
  }
  if (from.isAfter(to)) throw UsageException('--from is after --to.', usage);
  return (from: dayKey(from), to: dayKey(to));
}
