import 'package:meta/meta.dart';

/// A credential value that does not leak when printed.
///
/// `toString` always returns a mask, so a secret that ends up in a log line,
/// an exception or string interpolation stays hidden. Call [reveal] only at
/// the point where the value is sent to the service that needs it.
@immutable
final class Secret {
  const Secret(this._value);

  final String _value;

  String reveal() => _value;

  bool get isEmpty => _value.isEmpty;

  @override
  String toString() => '********';

  @override
  bool operator ==(Object other) => other is Secret && other._value == _value;

  @override
  int get hashCode => _value.hashCode;
}

/// Thrown when credentials cannot be read or written.
///
/// Messages name keys and files, never values.
class CredentialException implements Exception {
  CredentialException(this.message);

  final String message;

  @override
  String toString() => 'CredentialException: $message';
}

/// Where Kestrel keeps credentials.
///
/// Keys are dotted paths grouped by service, like `app_store_connect.key_id`.
/// The MVP stores them in a local file ([FileCredentialStore]). The operating
/// system keychain (macOS Keychain, Windows Credential Manager, libsecret)
/// will implement this same interface later.
abstract interface class CredentialStore {
  /// A human readable description of where the credentials live.
  String get location;

  /// Returns the secret for [key], or null when it is not set.
  Future<Secret?> read(String key);

  /// Every key that has a non-empty value.
  Future<Set<String>> keys();

  Future<void> write(String key, Secret value);

  Future<void> delete(String key);
}

/// A credential store kept in memory. Useful in tests.
class MemoryCredentialStore implements CredentialStore {
  MemoryCredentialStore([Map<String, String> values = const {}])
    : _values = {for (final e in values.entries) e.key: Secret(e.value)};

  final Map<String, Secret> _values;

  @override
  String get location => 'memory';

  @override
  Future<Secret?> read(String key) async => _values[key];

  @override
  Future<Set<String>> keys() async => {
    for (final e in _values.entries)
      if (!e.value.isEmpty) e.key,
  };

  @override
  Future<void> write(String key, Secret value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}
