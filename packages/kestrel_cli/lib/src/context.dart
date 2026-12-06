import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:kestrel_core/kestrel_core.dart';

/// Everything a command needs from the outside world, so tests can replace it.
class CliContext {
  CliContext({
    StringSink? out,
    StringSink? err,
    this.readLine,
    this.hasTerminal,
    Map<String, String>? environment,
    String? workingDirectory,
    http.Client Function()? httpClient,
    this.sleep,
  }) : out = out ?? stdout,
       err = err ?? stderr,
       environment = environment ?? Platform.environment,
       workingDirectory = workingDirectory ?? Directory.current.path,
       httpClient = httpClient ?? (() => systemHttpClient(environment: environment));

  final StringSink out;
  final StringSink err;

  /// Reads one line from the user. Null when input is not interactive.
  final String? Function()? readLine;

  /// Whether a person is there to answer questions.
  final bool? hasTerminal;

  final Map<String, String> environment;
  final String workingDirectory;
  final http.Client Function() httpClient;

  /// How the HTTP client waits between requests. Tests skip the waits.
  final Future<void> Function(Duration)? sleep;

  bool get interactive => hasTerminal ?? stdin.hasTerminal;

  String? ask(String question) {
    out.write(question);
    return (readLine ?? stdin.readLineSync)();
  }
}
