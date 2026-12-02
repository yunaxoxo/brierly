/// scry's look: a study desk. Warm paper, ink, one blue for what is known and one amber for what is owed.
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

ThemeData scryTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Palette.known).copyWith(
    surface: Palette.paper,
    onSurface: Palette.ink,
    primary: Palette.known,
    secondary: Palette.owed,
    outlineVariant: Palette.rule,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.paper,
    dividerColor: Palette.rule,
    navigationRailTheme: const NavigationRailThemeData(
      indicatorColor: Palette.raised,
      selectedIconTheme: IconThemeData(color: Palette.ink),
      unselectedIconTheme: IconThemeData(color: Palette.meta),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      indicatorColor: Palette.raised,
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: Palette.sheet,
      selectedColor: Palette.raised,
      side: BorderSide(color: Palette.rule),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.paper,
      foregroundColor: Palette.ink,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: Palette.sheet,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Palette.rule),
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
    ),
  );
}
