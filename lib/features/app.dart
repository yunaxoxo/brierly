import 'package:material_ui/material_ui.dart';

import '../data/study_store.dart';
import 'calibration_page.dart';
import 'library_page.dart';
import 'map_page.dart';
import 'practice_page.dart';
import 'theme.dart';

class BrierlyApp extends StatelessWidget {
  const BrierlyApp({super.key, required this.store});

  final StudyStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'brierly',
      theme: brierlyTheme(),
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
            _Tabs(
              index: _index,
              onSelect: (i) => setState(() => _index = i),
              destinations: _destinations,
            ),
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
    return CustomPaint(
      painter: const RuledPaper(),
      child: SafeArea(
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
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(fontWeight: FontWeight.w600),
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
      ),
    );
  }
}

/// The notebook's divider tabs: the open page's tab joins the sheet; the others sit behind it.
class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.index,
    required this.onSelect,
    required this.destinations,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final List<(IconData, IconData, String)> destinations;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: 176,
      color: Palette.rule,
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 24),
            child: Text(
              'brierly',
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          for (final (i, (icon, selected, label)) in destinations.indexed)
            Semantics(
              selected: i == index,
              button: true,
              // A divider tab: it sticks out from the page's edge; the open one is the page's own paper.
              child: Padding(
                padding: EdgeInsets.only(left: i == index ? 8 : 16, bottom: 6),
                child: Material(
                  color: i == index ? Palette.paper : Palette.raised,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(8),
                    ),
                  ),
                  child: InkWell(
                    onTap: () => onSelect(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            Icon(
                              i == index ? selected : icon,
                              size: 20,
                              color: i == index ? Palette.ink : Palette.meta,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                label,
                                style: text.labelLarge?.copyWith(
                                  color: i == index
                                      ? Palette.ink
                                      : Palette.meta,
                                  fontWeight: i == index
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
