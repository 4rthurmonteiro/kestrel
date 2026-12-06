import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_cli/kestrel_cli.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _Run {
  _Run(this.code, this.out, this.err);
  final int code;
  final String out;
  final String err;
}

void main() {
  late Directory dir;
  late Map<String, String> env;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_cli');
    env = {'KESTREL_HOME': p.join(dir.path, 'home'), 'HOME': dir.path};
  });
  tearDown(() => dir.delete(recursive: true));

  Future<_Run> run(
    List<String> args, {
    List<String> answers = const [],
    bool terminal = false,
    MockClientHandler? http_,
  }) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final queue = [...answers];
    final code = await KestrelRunner(
      CliContext(
        out: out,
        err: err,
        environment: env,
        workingDirectory: dir.path,
        hasTerminal: terminal,
        readLine: () => queue.isEmpty ? null : queue.removeAt(0),
        httpClient: () => MockClient(http_ ?? (_) async => http.Response('', 200)),
      ),
    ).run(args);
    return _Run(code, '$out', '$err');
  }

  File config() => File(p.join(dir.path, 'kestrel.yaml'));
  File credentialsFile() => File(p.join(dir.path, 'home', 'credentials.yaml'));

  test('--version', () async {
    final r = await run(['--version']);
    expect(r.code, 0);
    expect(r.out.trim(), 'kestrel $kestrelVersion');
  });

  test('unknown command is a usage error', () async {
    expect((await run(['nope'])).code, 64);
  });

  group('init', () {
    test('creates kestrel.yaml and a private credentials file', () async {
      final r = await run(['init']);
      expect(r.code, 0, reason: r.err);
      expect(config().readAsStringSync(), kestrelYamlTemplate);
      expect(credentialsFile().existsSync(), isTrue);
      if (!Platform.isWindows) {
        expect((credentialsFile().statSync().mode & 0x1ff).toRadixString(8), '600');
      }
      expect(r.out, contains('kestrel doctor'));
    });

    test('respects --config', () async {
      final r = await run(['--config', 'conf/my.yaml', 'init']);
      expect(r.code, 0);
      expect(File(p.join(dir.path, 'conf', 'my.yaml')).existsSync(), isTrue);
    });

    test('does not overwrite without confirmation', () async {
      config().writeAsStringSync('mine');

      final nonInteractive = await run(['init']);
      expect(nonInteractive.code, 1);
      expect(nonInteractive.err, contains('--force'));
      expect(config().readAsStringSync(), 'mine');

      final declined = await run(['init'], terminal: true, answers: ['n']);
      expect(declined.code, 0);
      expect(config().readAsStringSync(), 'mine');

      final noAnswer = await run(['init'], terminal: true);
      expect(noAnswer.code, 0);
      expect(config().readAsStringSync(), 'mine');

      final accepted = await run(['init'], terminal: true, answers: ['y']);
      expect(accepted.code, 0);
      expect(config().readAsStringSync(), kestrelYamlTemplate);
    });

    test('--force overwrites', () async {
      config().writeAsStringSync('mine');
      expect((await run(['init', '--force'])).code, 0);
      expect(config().readAsStringSync(), kestrelYamlTemplate);
    });

    test('keeps existing credentials', () async {
      await FileCredentialStore(credentialsFile().path).write('admob.refresh_token', const Secret('keep-me'));
      await run(['init']);
      expect(await FileCredentialStore(credentialsFile().path).keys(), {'admob.refresh_token'});
    });
  });

  group('doctor', () {
    test('passes right after init', () async {
      await run(['init']);
      final r = await run(['doctor']);
      expect(r.code, 0, reason: r.out);
      expect(r.out, contains('Config'));
      expect(r.out, contains('Storage'));
      expect(r.out, contains('App Store (iTunes Search API): reachable (HTTP 200)'));
      expect(r.out, contains('No problems found'));
    });

    test('fails on config errors, with the field path', () async {
      await run(['init']);
      config().writeAsStringSync(kestrelYamlTemplate.replaceFirst('model: paid', 'model: freemium'));
      final r = await run(['doctor', '--offline']);
      expect(r.code, 1);
      expect(r.out, contains('apps[0].model'));
      expect(r.out, contains('Skipped (offline)'));
    });

    test('fails without a config and points to init', () async {
      final r = await run(['doctor', '--offline']);
      expect(r.code, 1);
      expect(r.out, contains('kestrel init'));
    });

    test('never prints credential values', () async {
      await run(['init']);
      final store = FileCredentialStore(credentialsFile().path);
      await store.write('app_store_connect.issuer_id', const Secret('LEAK-CHECK-1'));
      await store.write('apple_search_ads.client_id', const Secret('LEAK-CHECK-2'));
      final r = await run(['doctor', '--offline']);
      expect('${r.out}${r.err}', isNot(contains('LEAK-CHECK')));
      expect(r.out, contains('app_store_connect.key_id'));
    });

    test('fails when a service is unreachable', () async {
      await run(['init']);
      final r = await run(['doctor'], http_: (_) async => throw const SocketException('down'));
      expect(r.code, 1);
      expect(r.out, contains('unreachable'));
    });
  });
}
