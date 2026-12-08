import 'package:material_ui/material_ui.dart';

import 'app_model.dart';
import 'job_bar.dart';
import 'keywords_page.dart';
import 'performance_page.dart';
import 'settings_page.dart';
import 'website_page.dart';

/// The app's pages, switched from a navigation rail.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.model, this.databasePath, this.initialPage = 0, this.now});

  final AppModel model;
  final String? databasePath;

  /// 0 for keywords, 1 for performance, 2 for the website, 3 for settings.
  final int initialPage;

  /// Today, for tests.
  final DateTime? now;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _page = widget.initialPage;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Row(
        children: [
          NavigationRail(
            selectedIndex: _page,
            labelType: NavigationRailLabelType.all,
            onDestinationSelected: (i) => setState(() => _page = i),
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.search), label: Text('Keywords')),
              NavigationRailDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: Text('Performance'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.language_outlined),
                selectedIcon: Icon(Icons.language),
                label: Text('Website'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: Text('Settings'),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: IndexedStack(
                    index: _page,
                    // One area per page, so a selection never reaches a hidden one.
                    children: [
                      for (final page in [
                        KeywordsPage(model: widget.model),
                        PerformancePage(model: widget.model, now: widget.now),
                        WebsitePage(model: widget.model),
                        SettingsPage(model: widget.model, databasePath: widget.databasePath),
                      ])
                        SelectionArea(child: page),
                    ],
                  ),
                ),
                SelectionArea(child: JobBar(model: widget.model)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
