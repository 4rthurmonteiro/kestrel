import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late String configPath;
  late FileCredentialStore credentials;
  late Map<String, String> env;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_doctor');
    configPath = p.join(dir.path, 'kestrel.yaml');
    env = {'KESTREL_HOME': p.join(dir.path, 'home')};
    credentials = FileCredentialStore.defaultLocation(environment: env);
  });
  tearDown(() => dir.delete(recursive: true));

  Future<List<CheckResult>> run({http.Client? client}) => Doctor(
    configPath: configPath,
    credentials: credentials,
    httpClient: client,
    environment: env,
    endpoints: [Endpoint('Example', Uri.parse('https://example.com/'))],
  ).run();

  List<CheckResult> withStatus(List<CheckResult> r, CheckStatus s) => r.where((c) => c.status == s).toList();

  test('a fresh setup passes with no errors', () async {
    await File(configPath).writeAsString(kestrelYamlTemplate);
    await credentials.create();
    final results = await run(client: MockClient((_) async => http.Response('', 200)));
    expect(withStatus(results, CheckStatus.error), isEmpty);
    expect(results.map((r) => r.section).toSet(), {
      'Config',
      'Credentials',
      'Storage',
      'Scheduled runs',
      'Connectivity',
    });
    expect(results.where((r) => r.message.contains('App Store Connect API: missing')), hasLength(1));
  });

  test('reports config errors and a missing credentials file', () async {
    await File(configPath).writeAsString('report_currency: usd\ncountries: [br]\napps: []\n');
    final results = await run();
    expect(withStatus(results, CheckStatus.error).single.message, contains('report_currency'));
    expect(withStatus(results, CheckStatus.warning).single.hint, contains('kestrel init'));
  });

  test('reports a credentials file that is too open', () async {
    if (Platform.isWindows) return;
    await File(configPath).writeAsString(kestrelYamlTemplate);
    await credentials.create();
    await Process.run('chmod', ['644', credentials.path]);
    final results = await run();
    expect(withStatus(results, CheckStatus.error).single.hint, contains('chmod 600'));
  });

  test('never includes credential values', () async {
    await File(configPath).writeAsString(kestrelYamlTemplate);
    await credentials.write('app_store_connect.issuer_id', const Secret('TOP-SECRET-1'));
    await credentials.write('app_store_connect.key_id', const Secret('TOP-SECRET-2'));
    await credentials.write('app_store_connect.private_key_path', const Secret('TOP-SECRET-3'));
    await credentials.write('app_store_connect.vendor_number', const Secret('TOP-SECRET-4'));
    final results = await run();
    final text = results.map((r) => '${r.message} ${r.hint}').join('\n');
    expect(text, isNot(contains('TOP-SECRET')));
    expect(text, contains('App Store Connect API: all 4 keys set'));
  });

  test('reports unreachable services', () async {
    await File(configPath).writeAsString(kestrelYamlTemplate);
    final results = await run(client: MockClient((_) async => throw const SocketException('down')));
    expect(withStatus(results, CheckStatus.error).single.message, contains('Example: unreachable'));
  });
}
