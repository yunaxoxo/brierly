import 'package:material_ui/material_ui.dart';

import '../data/study_store.dart';
import 'calibration_page.dart';
import 'library_page.dart';
import 'map_page.dart';
import 'practice_page.dart';
import 'theme.dart';

class ScryApp extends StatelessWidget {
  const ScryApp({super.key, required this.store});

  final StudyStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'scry',
      theme: scryTheme(),
      home: Shell(store: store),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.store});

  final StudyStore store;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  static const _destinations = [
    (Icons.menu_book_outlined, Icons.menu_book, 'Notes'),
    (Icons.account_tree_outlined, Icons.account_tree, 'Map'),
    (Icons.edit_note_outlined, Icons.edit_note, 'Practice'),
    (Icons.tune_outlined, Icons.tune, 'Calibration'),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      LibraryPage(store: widget.store),
      MapPage(
        store: widget.store,
        onPractise: () => setState(() => _index = 2),
      ),
      PracticePage(store: widget.store),
      CalibrationPage(store: widget.store),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final body = ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => IndexedStack(index: _index, children: pages),
    );
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              backgroundColor: Palette.paper,
              destinations: [
                for (final (icon, selected, label) in _destinations)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: Text(label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: Palette.paper,
        destinations: [
          for (final (icon, selected, label) in _destinations)
            NavigationDestination(
              icon: Icon(icon),
              selectedIcon: Icon(selected),
              label: label,
            ),
        ],
      ),
    );
  }
}

/// A page's frame: title, optional subtitle, scrolling content, readable width.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.children,
    this.action,
  });

  final String title;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      ?action,
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...children,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
