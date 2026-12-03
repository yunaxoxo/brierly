import 'package:lucide_icons_flutter/lucide_icons_300.dart';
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
    (LucideIcons300.bookOpen, 'Notes'),
    (LucideIcons300.network, 'Map'),
    (LucideIcons300.notebookPen, 'Practice'),
    (LucideIcons300.gauge, 'Calibration'),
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
        backgroundColor: Palette.canvas,
        destinations: [
          for (final (icon, label) in _destinations)
            NavigationDestination(icon: Icon(icon), label: label),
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
    final side = MediaQuery.sizeOf(context).width < 600 ? Space.s4 : Space.s8;
    return CustomPaint(
      painter: const RuledPaper(),
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(side, Space.s10, side, 96),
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
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        ?action,
                      ],
                    ),
                    const SizedBox(height: Space.s6),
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
  final List<(IconData, String)> destinations;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: 176,
      color: Palette.line,
      padding: const EdgeInsets.only(top: Space.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.s5, 0, Space.s3, Space.s6),
            child: Text(
              'brierly',
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          for (final (i, (icon, label)) in destinations.indexed)
            Semantics(
              selected: i == index,
              button: true,
              // A divider tab: it sticks out from the page's edge; the open one is the page's own paper.
              child: Padding(
                padding: EdgeInsets.only(
                  left: i == index ? Space.s2 : Space.s4,
                  bottom: Space.s2,
                ),
                child: Material(
                  color: i == index ? Palette.canvas : Colors.transparent,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(8),
                    ),
                  ),
                  child: InkWell(
                    onTap: () => onSelect(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.s4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              icon,
                              size: IconSize.regular,
                              color: i == index
                                  ? Palette.accent
                                  : Palette.text2,
                            ),
                            const SizedBox(width: Space.s3),
                            Flexible(
                              child: Text(
                                label,
                                style: text.labelLarge?.copyWith(
                                  color: i == index
                                      ? Palette.text
                                      : Palette.text2,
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
