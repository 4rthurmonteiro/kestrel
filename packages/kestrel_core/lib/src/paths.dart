import 'dart:io';

import 'package:path/path.dart' as p;

/// Resolves the Kestrel home directory, `~/.kestrel` by default.
///
/// The `KESTREL_HOME` environment variable overrides it, which is useful for
/// tests and for running several setups side by side.
String kestrelHome({Map<String, String>? environment}) {
  final env = environment ?? Platform.environment;
  final override = env['KESTREL_HOME'];
  if (override != null && override.isNotEmpty) return override;
  final home = Platform.isWindows ? env['USERPROFILE'] : env['HOME'];
  if (home == null || home.isEmpty) {
    throw StateError('Cannot find the home directory. Set KESTREL_HOME.');
  }
  return p.join(home, '.kestrel');
}

/// Expands a leading `~` to the user's home directory.
String expandHome(String path, {Map<String, String>? environment}) {
  if (path != '~' && !path.startsWith('~/') && !path.startsWith(r'~\')) {
    return path;
  }
  final env = environment ?? Platform.environment;
  final home = Platform.isWindows ? env['USERPROFILE'] : env['HOME'];
  if (home == null) return path;
  return p.join(home, path.substring(path.length > 1 ? 2 : 1));
}
