import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../paths.dart';
import 'credential_store.dart';

/// The result of checking the credentials file permissions.
enum FilePermissionStatus {
  /// Only the owner can read and write the file (600 or stricter).
  ok,

  /// Group or others can access the file.
  tooOpen,

  /// The platform has no POSIX permissions (Windows). Not checked.
  unsupported,

  missing,
}

/// Credentials kept in `~/.kestrel/credentials.yaml`.
///
/// The file is a YAML map grouped by service:
///
/// ```yaml
/// app_store_connect:
///   issuer_id: ...
///   key_id: ...
/// ```
///
/// It is created with permission 600. Kestrel never prints its values.
/// See docs/ARCHITECTURE.md, section Credentials.
class FileCredentialStore implements CredentialStore {
  FileCredentialStore(this.path);

  /// The store at its default location, inside [kestrelHome].
  factory FileCredentialStore.defaultLocation({Map<String, String>? environment}) =>
      FileCredentialStore(p.join(kestrelHome(environment: environment), fileName));

  static const fileName = 'credentials.yaml';

  static const template = '''
# Kestrel credentials. Keep this file private (permission 600).
# Never commit it and never paste its contents anywhere.
# Keys are grouped by service. Run `kestrel doctor` to see what is missing.
# Example:
#
# app_store_connect:
#   issuer_id: "..."
#   key_id: "..."
#   private_key_path: "~/.kestrel/AuthKey_XXXX.p8"
''';

  final String path;

  @override
  String get location => path;

  File get _file => File(path);

  Future<bool> exists() => _file.exists();

  /// Creates the file with permission 600 if it does not exist yet.
  ///
  /// Returns true when the file was created.
  Future<bool> create() async {
    if (await _file.exists()) return false;
    await _file.parent.create(recursive: true);
    await _restrictDirectory(_file.parent.path);
    // Create the file empty and restrict it before any content is written.
    await _file.create(exclusive: true);
    await _restrict(path);
    await _file.writeAsString(template, flush: true);
    return true;
  }

  Future<FilePermissionStatus> permissionStatus() async {
    final stat = await FileStat.stat(path);
    if (stat.type == FileSystemEntityType.notFound) return FilePermissionStatus.missing;
    if (Platform.isWindows) return FilePermissionStatus.unsupported;
    return stat.mode & 0x3f /* 077 */ == 0 ? FilePermissionStatus.ok : FilePermissionStatus.tooOpen;
  }

  /// Sets the file permission back to 600.
  Future<void> fixPermissions() => _restrict(path);

  @override
  Future<Secret?> read(String key) async {
    final values = await _load();
    final value = values[key];
    return value == null || value.isEmpty ? null : Secret(value);
  }

  @override
  Future<Set<String>> keys() async {
    final values = await _load();
    return {
      for (final e in values.entries)
        if (e.value.isNotEmpty) e.key,
    };
  }

  @override
  Future<void> write(String key, Secret value) async {
    _validateKey(key);
    await create();
    final values = await _load();
    if (values.keys.any((k) => k.startsWith('$key.'))) {
      throw CredentialException('$key is a group of credentials and cannot hold a value.');
    }
    final segments = key.split('.');
    for (var i = 1; i < segments.length; i++) {
      final parent = segments.take(i).join('.');
      if (values.containsKey(parent)) {
        throw CredentialException('$parent holds a value and cannot be a group of credentials.');
      }
    }
    values[key] = value.reveal();
    await _save(values);
  }

  @override
  Future<void> delete(String key) async {
    _validateKey(key);
    final values = await _load();
    if (values.remove(key) == null) return;
    await _save(values);
  }

  Future<Map<String, String>> _load() async {
    if (!await _file.exists()) return {};
    final Object? root;
    try {
      root = loadYaml(await _file.readAsString());
    } on YamlException catch (e) {
      // The span would show file content, which may hold a secret.
      final line = e.span == null ? '' : ' near line ${e.span!.start.line + 1}';
      throw CredentialException('$path is not valid YAML$line.');
    }
    if (root == null) return {};
    if (root is! YamlMap) throw CredentialException('$path must be a map of services.');
    final result = <String, String>{};
    void walk(YamlMap map, String prefix) {
      for (final e in map.entries) {
        final key = prefix.isEmpty ? '${e.key}' : '$prefix.${e.key}';
        final value = e.value;
        if (value is YamlMap) {
          walk(value, key);
        } else if (value != null) {
          result[key] = '$value';
        }
      }
    }

    walk(root, '');
    return result;
  }

  Future<void> _save(Map<String, String> values) async {
    // Write to a restricted temp file, then rename over the original, so the
    // file is never readable by others, not even for a moment.
    final tmp = File('$path.tmp');
    if (await tmp.exists()) await tmp.delete();
    await tmp.create();
    await _restrict(tmp.path);
    await tmp.writeAsString(template + _toYaml(values), flush: true);
    await tmp.rename(path);
  }

  /// Writes nested block YAML. Values are always double quoted (JSON strings
  /// are valid YAML), so special characters never change their meaning.
  static String _toYaml(Map<String, String> values) {
    final tree = <String, Object>{};
    for (final key in values.keys.toList()..sort()) {
      final segments = key.split('.');
      var node = tree;
      for (final s in segments.take(segments.length - 1)) {
        node = node.putIfAbsent(s, () => <String, Object>{}) as Map<String, Object>;
      }
      node[segments.last] = values[key]!;
    }
    final out = StringBuffer();
    void emit(Map<String, Object> map, int depth) {
      for (final e in map.entries) {
        out.write('  ' * depth);
        final value = e.value;
        if (value is Map<String, Object>) {
          out.writeln('${e.key}:');
          emit(value, depth + 1);
        } else {
          out.writeln('${e.key}: ${jsonEncode(value)}');
        }
      }
    }

    emit(tree, 0);
    return out.toString();
  }

  static final _keyPattern = RegExp(r'^[a-z0-9_]+(\.[a-z0-9_]+)*$');

  static void _validateKey(String key) {
    if (!_keyPattern.hasMatch(key)) {
      throw ArgumentError.value(key, 'key', 'expected a dotted path of lower case words, like service.key_id');
    }
  }

  static Future<void> _restrict(String path) async {
    if (Platform.isWindows) return;
    final result = await Process.run('chmod', ['600', path]);
    if (result.exitCode != 0) throw CredentialException('Could not set permission 600 on $path.');
  }

  static Future<void> _restrictDirectory(String path) async {
    if (Platform.isWindows) return;
    await Process.run('chmod', ['700', path]);
  }
}
