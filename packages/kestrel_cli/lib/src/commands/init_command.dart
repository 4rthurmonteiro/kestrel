import 'dart:io';

import 'package:kestrel_core/kestrel_core.dart';

import '../runner.dart';

class InitCommand extends KestrelCommand {
  InitCommand() {
    argParser.addFlag('force', abbr: 'f', negatable: false, help: 'Overwrite an existing kestrel.yaml without asking.');
  }

  @override
  String get name => 'init';

  @override
  String get description => 'Create a starter kestrel.yaml and the private credentials file.';

  @override
  Future<int> run() async {
    final out = context.out;
    final file = File(configPath);
    final force = argResults!['force'] as bool;

    var wroteConfig = false;
    if (await file.exists() && !force) {
      if (!context.interactive) {
        context.err.writeln('${file.path} already exists. Use --force to overwrite it.');
        return ExitCode.failure;
      }
      final answer = context.ask('${file.path} already exists. Overwrite it? [y/N] ')?.trim().toLowerCase();
      if (answer == 'y' || answer == 'yes') {
        await file.writeAsString(kestrelYamlTemplate);
        wroteConfig = true;
      } else {
        out.writeln('Kept the existing ${file.path}.');
      }
    } else {
      await file.parent.create(recursive: true);
      await file.writeAsString(kestrelYamlTemplate);
      wroteConfig = true;
    }
    if (wroteConfig) out.writeln('Created ${file.path}');

    final store = credentials;
    if (await store.create()) {
      out.writeln('Created ${store.path} (permission 600)');
    } else {
      out.writeln('Found ${store.path}');
    }

    out
      ..writeln()
      ..writeln('Next steps:')
      ..writeln('  1. Edit ${file.path} with your apps, countries and seed keywords.')
      ..writeln('  2. Run `kestrel doctor` to check the setup.');
    return ExitCode.ok;
  }
}
