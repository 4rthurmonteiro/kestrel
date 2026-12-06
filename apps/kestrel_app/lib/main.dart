import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const KestrelApp());
}

/// The Kestrel desktop app. It reads the same config and database as the
/// CLI, through kestrel_core. Dashboards arrive in phases 2 and 3.
class KestrelApp extends StatelessWidget {
  const KestrelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kestrel',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8A4B2A))),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8A4B2A), brightness: Brightness.dark),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Kestrel', style: theme.textTheme.displaySmall),
              const SizedBox(height: 8),
              Text('Version $kestrelVersion', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 24),
              Text(
                'Keyword research, rankings and app performance in one place. '
                'Run `kestrel init` and `kestrel doctor` in a terminal to set up.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
