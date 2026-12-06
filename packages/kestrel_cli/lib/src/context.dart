import 'dart:io';

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;

/// What a finished process printed and returned.
typedef ProcessOutput = ({int exitCode, String stdout, String stderr});

/// Runs a program, writing [input] to its standard input when given.
typedef ProcessRunner = Future<ProcessOutput> Function(String executable, List<String> arguments, {String? input});

Future<ProcessOutput> _runProcess(String executable, List<String> arguments, {String? input}) async {
  final process = await Process.start(executable, arguments);
  final out = process.stdout.transform(utf8.decoder).join();
  final err = process.stderr.transform(utf8.decoder).join();
  if (input != null) process.stdin.write(input);
  await process.stdin.close();
  return (exitCode: await process.exitCode, stdout: await out, stderr: await err);
}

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
    ProcessRunner? runProcess,
    String? operatingSystem,
    this.kestrelCommand,
    DateTime Function()? clock,
  }) : runProcess = runProcess ?? _runProcess,
       operatingSystem = operatingSystem ?? Platform.operatingSystem,
       clock = clock ?? DateTime.now,
       out = out ?? stdout,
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

  /// Runs `crontab` and `schtasks`. Tests replace it.
  final ProcessRunner runProcess;

  /// Like `linux`, `macos` or `windows`.
  final String operatingSystem;

  /// How a scheduled job starts Kestrel. When null, it is worked out from
  /// how this process was started: see [resolveKestrelCommand].
  final List<String>? kestrelCommand;

  final DateTime Function() clock;

  bool get isWindows => operatingSystem == 'windows';

  /// A copy that writes to [out] and [err] instead, for jobs run inside
  /// another command.
  CliContext withOutput(StringSink out, StringSink err) => CliContext(
    out: out,
    err: err,
    readLine: () => null,
    hasTerminal: false,
    environment: environment,
    workingDirectory: workingDirectory,
    httpClient: httpClient,
    sleep: sleep,
    runProcess: runProcess,
    operatingSystem: operatingSystem,
    kestrelCommand: kestrelCommand,
    clock: clock,
  );

  /// The program and arguments that start Kestrel, as absolute paths: the
  /// `kestrel` on PATH, else this compiled program, else `dart <script>`.
  List<String> resolveKestrelCommand() {
    final given = kestrelCommand;
    if (given != null) return given;
    final names = isWindows ? ['kestrel.bat', 'kestrel.exe', 'kestrel.cmd'] : ['kestrel'];
    final path = environment['PATH'] ?? '';
    for (final dir in path.split(isWindows ? ';' : ':').where((d) => d.isNotEmpty)) {
      for (final name in names) {
        final candidate = p.join(dir, name);
        if (File(candidate).existsSync()) return [candidate];
      }
    }
    final executable = Platform.resolvedExecutable;
    final script = Platform.script;
    final isDart = p.basenameWithoutExtension(executable) == 'dart';
    if (isDart && script.scheme == 'file') return [executable, script.toFilePath()];
    return [executable];
  }

  bool get interactive => hasTerminal ?? stdin.hasTerminal;

  String? ask(String question) {
    out.write(question);
    return (readLine ?? stdin.readLineSync)();
  }
}
