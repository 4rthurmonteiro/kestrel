import 'package:kestrel_core/kestrel_core.dart';

import '../runner.dart';

class DoctorCommand extends KestrelCommand {
  DoctorCommand() {
    argParser.addFlag('offline', negatable: false, help: 'Skip the connectivity checks.');
  }

  @override
  String get name => 'doctor';

  @override
  String get description => 'Check config, credentials, storage and connectivity. Never prints credential values.';

  static const _symbols = {
    CheckStatus.ok: '[ok]  ',
    CheckStatus.info: '[info]',
    CheckStatus.warning: '[warn]',
    CheckStatus.error: '[fail]',
  };

  @override
  Future<int> run() async {
    final offline = argResults!['offline'] as bool;
    final client = offline ? null : KestrelHttpClient(inner: context.httpClient(), retry: RetryPolicy.none);
    try {
      final results = await Doctor(
        configPath: configPath,
        credentials: credentials,
        httpClient: client,
        environment: context.environment,
        clock: context.clock,
      ).run();

      final out = context.out;
      String? section;
      for (final r in results) {
        if (r.section != section) {
          if (section != null) out.writeln();
          section = r.section;
          out.writeln(section);
        }
        out.writeln('  ${_symbols[r.status]} ${r.message}');
        if (r.hint != null) out.writeln('         ${r.hint}');
      }

      final errors = results.where((r) => r.status == CheckStatus.error).length;
      final warnings = results.where((r) => r.status == CheckStatus.warning).length;
      out
        ..writeln()
        ..writeln(
          errors == 0
              ? 'No problems found${warnings == 0 ? '' : ', $warnings warning${warnings == 1 ? '' : 's'}'}.'
              : '$errors problem${errors == 1 ? '' : 's'} found.',
        );
      return errors == 0 ? ExitCode.ok : ExitCode.failure;
    } finally {
      client?.close();
    }
  }
}
