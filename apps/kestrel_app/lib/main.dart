import 'dart:io';

import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'src/app_model.dart';
import 'src/home_shell.dart';
import 'src/reply_drafter.dart';

/// Opens `~/.kestrel/kestrel.yaml` and the database it names, the same the
/// CLI uses. `--config <path>` and `--database <path>` override them.
void main(List<String> args) {
  String? option(String name) {
    final index = args.indexOf(name);
    return index >= 0 && index + 1 < args.length ? expandHome(args[index + 1]) : null;
  }

  runApp(KestrelApp(databasePath: option('--database'), configPath: option('--config')));
}

/// The Kestrel desktop app. It shares the config and database with the CLI,
/// through kestrel_core.
class KestrelApp extends StatelessWidget {
  const KestrelApp({
    super.key,
    this.databasePath,
    this.configPath,
    this.database,
    this.jobs,
    this.replyDrafter,
    this.openUrl,
    this.initialPage,
    this.now,
  });

  /// Overrides `storage.database` in the config.
  final String? databasePath;

  /// Overrides `kestrel.yaml` in the Kestrel home directory.
  final String? configPath;

  /// An already open database, for tests.
  final KestrelDatabase? database;

  /// For tests. Needs [database].
  final KestrelJobs? jobs;

  /// For tests. Apple Intelligence otherwise.
  final ReplyDrafter? replyDrafter;

  /// For tests. The default browser otherwise.
  final Future<void> Function(Uri url)? openUrl;

  /// 0 for keywords, 1 for performance, 2 for the website, 3 for settings.
  /// When null, settings until there is an app.
  final int? initialPage;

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
      home: _Startup(app: this),
    );
  }
}

/// Loads the config and opens the database, then shows the app's pages.
class _Startup extends StatefulWidget {
  const _Startup({required this.app});

  final KestrelApp app;

  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  AppModel? _model;
  KestrelHttpClient? _client;
  late String _databasePath;
  Object? _error;

  late final _home = kestrelHome();
  late final _configPath = widget.app.configPath ?? '$_home${Platform.pathSeparator}kestrel.yaml';

  @override
  void initState() {
    super.initState();
    if (widget.app.database case final db?) {
      _databasePath = widget.app.databasePath ?? 'memory';
      _model = _createModel(db, null);
    } else {
      _open();
    }
  }

  Future<void> _open() async {
    try {
      final config = await File(_configPath).exists() ? await const ConfigParser().parseFile(_configPath) : null;
      _databasePath = widget.app.databasePath ?? KestrelDatabase.pathFor(config?.storage ?? const StorageConfig());
      final db = KestrelDatabase.open(_databasePath);
      if (config != null) await db.syncApps(config.apps);
      if (!mounted) return await db.close();
      setState(() {
        _model = _createModel(db, config);
        _error = null;
      });
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  AppModel _createModel(KestrelDatabase db, KestrelConfig? config) => AppModel(
    db: db,
    configPath: _configPath,
    config: config,
    replyDrafter: widget.app.replyDrafter ?? const AppleIntelligenceDrafter(),
    openUrl: widget.app.openUrl ?? openInBrowser,
    jobs:
        widget.app.jobs ??
        KestrelJobs(
          db: db,
          client: _client = KestrelHttpClient(
            inner: systemHttpClient(),
            cache: FileHttpCache([_home, 'cache', 'http'].join(Platform.pathSeparator)),
          ),
          credentials: FileCredentialStore.defaultLocation(),
          home: _home,
        ),
  );

  @override
  void dispose() {
    _model?.dispose();
    _client?.close();
    if (widget.app.database == null) _model?.db.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = _model;
    if (model != null) {
      return HomeShell(
        model: model,
        databasePath: _databasePath,
        initialPage: widget.app.initialPage ?? (model.config.apps.isEmpty && widget.app.database == null ? 3 : 0),
        now: widget.app.now,
      );
    }
    final error = _error;
    return Scaffold(
      body: Center(
        child: error == null
            ? const CircularProgressIndicator()
            : ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Kestrel could not start', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 16),
                    SelectableText('$error'),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _open, child: const Text('Try again')),
                  ],
                ),
              ),
      ),
    );
  }
}
