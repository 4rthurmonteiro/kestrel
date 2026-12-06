import 'dart:io';

import 'package:kestrel_cli/kestrel_cli.dart';

Future<void> main(List<String> args) async {
  final code = await KestrelRunner(CliContext()).run(args);
  await Future.wait([stdout.flush(), stderr.flush()]);
  exit(code);
}
