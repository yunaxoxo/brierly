/// brierly's look: a study notebook. Ruled paper with a margin line, index cards, divider tabs; ink, one blue for
/// what is known and one amber for what is owed.
library;

import 'package:material_ui/material_ui.dart';

abstract final class Palette {
  static const paper = Color(0xFFF7F5F0);
  static const sheet = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1C1B19);
  static const meta = Color(0xFF55524B); // 7.4:1 on paper
  static const rule = Color(0xFFE2DED4);
  static const known = Color(0xFF2B4C7E); // high mastery
  static const unknown = Color(0xFFE6E1D6); // low mastery
  static const owed = Color(0xFFA6561A); // knowledge debt, 5.2:1 on paper
  static const raised = Color(0xFFEFEAE0); // selected nav item, selected answer
  static const right = Color(0xFF2F6B3A);
  static const ruling = Color(
    0xFFDCE3EC,
  ); // the paper's ruled lines: decoration only
  static const margin = Color(0xFFE8B4AE); // the margin line: decoration only
}

/// Notebook paper: a ruled line every [pitch] logical pixels and a margin line [marginX] from the left.
class RuledPaper extends CustomPainter {
  const RuledPaper({this.pitch = 28, this.marginX = 56});

  final double pitch;
  final double marginX;

  @override
  void paint(Canvas canvas, Size size) {
    final rule = Paint()
      ..color = Palette.ruling
      ..strokeWidth = 1;
    for (var y = pitch * 3; y < size.height; y += pitch) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    if (size.width >= 600) {
      final m = Paint()
        ..color = Palette.margin
        ..strokeWidth = 1.5;
      canvas.drawLine(Offset(marginX, 0), Offset(marginX, size.height), m);
    }
  }

  @override
  bool shouldRepaint(RuledPaper old) =>
      old.pitch != pitch || old.marginX != marginX;
}

/// Mastery as a fill between [Palette.unknown] and [Palette.known].
Color masteryColor(double p) =>
    Color.lerp(Palette.unknown, Palette.known, p.clamp(0, 1))!;

/// Text on a mastery fill: whichever of ink or paper contrasts more with that exact fill.
Color onMastery(double p) {
  final fill = masteryColor(p).computeLuminance();
  final onInk = (fill + 0.05) / (Palette.ink.computeLuminance() + 0.05);
  final onPaper = (Palette.paper.computeLuminance() + 0.05) / (fill + 0.05);
  return onInk >= onPaper ? Palette.ink : Palette.paper;
}

ThemeData brierlyTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Palette.known).copyWith(
    surface: Palette.paper,
    onSurface: Palette.ink,
    primary: Palette.known,
    secondary: Palette.owed,
    outlineVariant: Palette.rule,
  );
  // Literata, a serif made for long reading, throughout: brierly is about reading your own notes.
  final base = ThemeData(colorScheme: scheme).textTheme.apply(
    fontFamily: 'Literata',
    bodyColor: Palette.ink,
    displayColor: Palette.ink,
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Literata',
    textTheme: base,
    focusColor: Palette.known.withValues(alpha: 0.16),
    scaffoldBackgroundColor: Palette.paper,
    dividerColor: Palette.rule,
    navigationRailTheme: const NavigationRailThemeData(
      indicatorColor: Palette.raised,
      selectedIconTheme: IconThemeData(color: Palette.ink),
      unselectedIconTheme: IconThemeData(color: Palette.meta),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      indicatorColor: Palette.raised,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: Palette.sheet,
      selectedColor: Palette.raised,
      side: BorderSide(color: Palette.rule),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.paper,
      foregroundColor: Palette.ink,
      elevation: 0,
    ),
    filledButtonTheme: const FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(64, 44)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
      ),
    ),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(64, 44)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
      ),
    ),
    cardTheme: const CardThemeData(
      color: Palette.sheet,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Palette.rule),
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
  );
}
