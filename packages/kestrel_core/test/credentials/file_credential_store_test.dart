import 'dart:io';

import 'package:kestrel_core/kestrel_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late FileCredentialStore store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kestrel_credentials');
    store = FileCredentialStore(p.join(dir.path, 'home', 'credentials.yaml'));
  });
  tearDown(() => dir.delete(recursive: true));

  test('Secret never shows its value when printed', () {
    const secret = Secret('hunter2');
    expect('$secret', isNot(contains('hunter2')));
    expect('value: $secret', 'value: ********');
    expect([secret].toString(), isNot(contains('hunter2')));
    expect(secret.reveal(), 'hunter2');
  });

  test('a missing file reads as empty', () async {
    expect(await store.exists(), isFalse);
    expect(await store.keys(), isEmpty);
    expect(await store.read('app_store_connect.key_id'), isNull);
    expect(await store.permissionStatus(), FilePermissionStatus.missing);
  });

  test('create makes the file with permission 600', () async {
    expect(await store.create(), isTrue);
    expect(await store.create(), isFalse);
    expect(await store.keys(), isEmpty);
    if (!Platform.isWindows) {
      final mode = (await File(store.path).stat()).mode & 0x1ff;
      expect(mode.toRadixString(8), '600');
      expect(await store.permissionStatus(), FilePermissionStatus.ok);
    }
  });

  test('writes, reads and deletes grouped keys', () async {
    await store.write('app_store_connect.key_id', const Secret('ABC123'));
    await store.write('app_store_connect.issuer_id', const Secret('a: "quoted" #value'));
    await store.write('admob.refresh_token', const Secret('tok'));

    expect(await store.keys(), {'app_store_connect.key_id', 'app_store_connect.issuer_id', 'admob.refresh_token'});
    expect((await store.read('app_store_connect.key_id'))!.reveal(), 'ABC123');
    expect((await store.read('app_store_connect.issuer_id'))!.reveal(), 'a: "quoted" #value');

    final contents = await File(store.path).readAsString();
    expect(contents, contains('app_store_connect:\n  issuer_id:'));

    await store.delete('admob.refresh_token');
    await store.delete('not.there');
    expect(await store.keys(), {'app_store_connect.key_id', 'app_store_connect.issuer_id'});

    if (!Platform.isWindows) {
      expect(await store.permissionStatus(), FilePermissionStatus.ok);
    }
  });

  test('reads a hand-written file', () async {
    await Directory(p.dirname(store.path)).create(recursive: true);
    await File(store.path).writeAsString('google_play:\n  reports_bucket: pubsite_prod_123\n  empty:\n');
    expect(await store.keys(), {'google_play.reports_bucket'});
  });

  test('rejects keys that clash with groups', () async {
    await store.write('admob.refresh_token', const Secret('x'));
    expect(() => store.write('admob', const Secret('y')), throwsA(isA<CredentialException>()));
    expect(() => store.write('admob.refresh_token.extra', const Secret('y')), throwsA(isA<CredentialException>()));
    expect(() => store.write('Bad Key', const Secret('y')), throwsArgumentError);
  });

  test('invalid YAML errors do not include file contents', () async {
    await Directory(p.dirname(store.path)).create(recursive: true);
    await File(store.path).writeAsString('admob:\n  refresh_token: "supersecret\n');
    await expectLater(
      store.keys(),
      throwsA(isA<CredentialException>().having((e) => e.toString(), 'message', isNot(contains('supersecret')))),
    );
  });

  test('detects and fixes a file that is too open', () async {
    if (Platform.isWindows) return;
    await store.create();
    await Process.run('chmod', ['644', store.path]);
    expect(await store.permissionStatus(), FilePermissionStatus.tooOpen);
    await store.fixPermissions();
    expect(await store.permissionStatus(), FilePermissionStatus.ok);
  });

  test('defaultLocation uses KESTREL_HOME', () {
    final s = FileCredentialStore.defaultLocation(environment: {'KESTREL_HOME': '/x/kestrel'});
    expect(s.path, p.join('/x/kestrel', 'credentials.yaml'));
  });

  test('MemoryCredentialStore', () async {
    final memory = MemoryCredentialStore({'a.b': 'c', 'a.empty': ''});
    expect(await memory.keys(), {'a.b'});
    await memory.write('a.d', const Secret('e'));
    expect((await memory.read('a.d'))!.reveal(), 'e');
  });
}
