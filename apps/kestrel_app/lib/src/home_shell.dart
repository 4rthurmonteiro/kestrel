import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'keywords_page.dart';
import 'performance_page.dart';
import 'website_page.dart';

/// The app's pages, switched from a navigation rail.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.db, this.databasePath, this.initialPage = 0, this.now});

  final KestrelDatabase db;
  final String? databasePath;

  /// 0 for keywords, 1 for performance, 2 for the website.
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
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: _page,
              children: [
                KeywordsPage(db: widget.db, databasePath: widget.databasePath),
                PerformancePage(db: widget.db, now: widget.now),
                WebsitePage(db: widget.db),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
