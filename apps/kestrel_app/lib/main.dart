import 'dart:io';

import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'src/home_shell.dart';

/// Opens the database the CLI writes to. Pass `--database <path>` when
/// kestrel.yaml sets `storage.database`.
void main(List<String> args) {
  final index = args.indexOf('--database');
  final path = index >= 0 && index + 1 < args.length
      ? expandHome(args[index + 1], environment: Platform.environment)
      : KestrelDatabase.pathFor(const StorageConfig(), environment: Platform.environment);
  runApp(KestrelApp(databasePath: path));
}

/// The Kestrel desktop app. It reads the same database as the CLI, through
/// kestrel_core.
class KestrelApp extends StatelessWidget {
  const KestrelApp({super.key, required this.databasePath, this.database, this.initialPage = 0, this.now});

  final String databasePath;

  /// An already open database, for tests.
  final KestrelDatabase? database;

  /// 0 for keywords, 1 for performance.
  final int initialPage;

  /// Today, for tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF8A4B2A);
    return MaterialApp(
      title: 'Kestrel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed)),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      ),
      home: database != null
          ? HomeShell(db: database!, databasePath: databasePath, initialPage: initialPage, now: now)
          : _DatabaseGate(path: databasePath),
    );
  }
}

/// Shows setup help until the database exists, then the app's pages.
class _DatabaseGate extends StatefulWidget {
  const _DatabaseGate({required this.path});

  final String path;

  @override
  State<_DatabaseGate> createState() => _DatabaseGateState();
}

class _DatabaseGateState extends State<_DatabaseGate> {
  KestrelDatabase? _db;

  @override
  void initState() {
    super.initState();
    _open();
  }

  void _open() {
    if (File(widget.path).existsSync()) setState(() => _db = KestrelDatabase.open(widget.path));
  }

  @override
  void dispose() {
    _db?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final db = _db;
    if (db != null) return HomeShell(db: db, databasePath: widget.path);
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Kestrel', style: theme.textTheme.displaySmall),
              const SizedBox(height: 8),
              Text('Version $kestrelVersion', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 24),
              Text(
                'No Kestrel database at ${widget.path} yet. In a terminal, run "kestrel init", '
                '"kestrel doctor", then "kestrel keywords research --app <id>" or "kestrel sync", then check again.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _open, child: const Text('Check again')),
            ],
          ),
        ),
      ),
    );
  }
}
