/// brierly · Rootline. A field notebook that traces a miss back to the root it grew from.
/// Alegreya, a calligraphic book face, for page titles; Atkinson Hyperlegible Next, made for readers who must not
/// misread a character, for everything else, with tabular figures.
/// 60 herbarium-sheet canvas · 30 tonal sheets and hairlines · 10 rosehip, only for the primary action, the
/// selected destination and focus. Mastery, debt and right answers are data colours; each means one thing.
library;

import 'package:material_ui/material_ui.dart';

abstract final class Palette {
  // 60 · canvas
  static const canvas = Color(0xFFF5F2EA);
  static const surface = Color(0xFFFFFDF8); // a card or answer laid on the page
  static const sunken = Color(0xFFEAE5DA); // a recessed rail, a selected row

  // 30 · structure
  static const line = Color(0xFFE2DDD1); // hairline
  static const line2 = Color(0xFFCFC9BC); // a rule you are meant to see
  static const text = Color(0xFF1E1D1A); // 15.1:1 on canvas
  static const text2 = Color(0xFF4E4A42); // 7.9:1
  static const text3 = Color(0xFF665F55); // 5.6:1

  // 10 · accent
  static const accent = Color(
    0xFFC9392A,
  ); // rosehip: 4.6:1 on canvas, white on it 5.1:1
  static const onAccent = Color(0xFFFFFFFF);
  static const accentWash = Color(0x1FC9392A);

  // Data: one meaning each
  static const known = Color(0xFF2F5D7C); // high mastery, 6.3:1
  static const unknown = Color(0xFFE4DFD3); // low mastery
  static const owed = Color(
    0xFF9C5A0C,
  ); // knowledge debt and misses only, 4.8:1
  static const right = Color(0xFF2F6B3A); // the right answer, 5.7:1

  // Decoration only: the notebook's margin
  static const margin = Color(0x33C9392A);
}

/// Spacing on a 4px grid.
abstract final class Space {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 20.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
  static const s10 = 40.0;
  static const s12 = 48.0;
  static const s16 = 64.0;
}

/// Corner radii: controls, then cards. A card's inner radius is its radius minus its padding, never under 4.
abstract final class Radii {
  static const control = BorderRadius.all(Radius.circular(6));
  static const card = BorderRadius.all(Radius.circular(10));
}

/// One icon set: Lucide at weight 300 (a 1.5 stroke in its 24 grid), one size.
abstract final class IconSize {
  static const regular = 20.0;
  static const small = 18.0;
}

const displayFont = 'Alegreya';
const uiFont = 'Atkinson Hyperlegible Next';

/// Notebook paper: a margin line [marginX] from the left. Horizontal ruling was dropped: text that cannot sit on
/// the lines makes every gap look wrong.
class RuledPaper extends CustomPainter {
  const RuledPaper({this.marginX = 56});

  final double marginX;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width >= 600) {
      final m = Paint()
        ..color = Palette.margin
        ..strokeWidth = 1.5;
      canvas.drawLine(Offset(marginX, 0), Offset(marginX, size.height), m);
    }
  }

  @override
  bool shouldRepaint(RuledPaper old) => old.marginX != marginX;
}

/// Mastery as a fill between [Palette.unknown] and [Palette.known].
Color masteryColor(double p) =>
    Color.lerp(Palette.unknown, Palette.known, p.clamp(0, 1))!;

/// Text on a mastery fill: whichever of text or canvas contrasts more with that exact fill.
Color onMastery(double p) {
  final fill = masteryColor(p).computeLuminance();
  final onText = (fill + 0.05) / (Palette.text.computeLuminance() + 0.05);
  final onCanvas = (Palette.canvas.computeLuminance() + 0.05) / (fill + 0.05);
  return onText >= onCanvas ? Palette.text : Palette.canvas;
}

TextTheme _type(TextTheme base) {
  const tabular = [FontFeature.tabularFigures()];
  TextStyle? ui(TextStyle? s) => s?.copyWith(fontFeatures: tabular);
  TextStyle? display(TextStyle? s) =>
      s?.copyWith(fontFamily: displayFont, fontFeatures: tabular);
  return base.copyWith(
    displayLarge: display(base.displayLarge),
    displayMedium: display(base.displayMedium),
    displaySmall: display(base.displaySmall),
    headlineLarge: display(base.headlineLarge),
    headlineMedium: display(base.headlineMedium),
    headlineSmall: display(base.headlineSmall),
    titleLarge: display(base.titleLarge),
    titleMedium: ui(base.titleMedium),
    titleSmall: ui(base.titleSmall),
    bodyLarge: ui(base.bodyLarge),
    bodyMedium: ui(base.bodyMedium),
    bodySmall: ui(base.bodySmall),
    labelLarge: ui(base.labelLarge),
    labelMedium: ui(base.labelMedium),
    labelSmall: ui(base.labelSmall),
  );
}

ThemeData brierlyTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Palette.accent).copyWith(
    surface: Palette.canvas,
    onSurface: Palette.text,
    onSurfaceVariant: Palette.text2,
    primary: Palette.accent,
    onPrimary: Palette.onAccent,
    secondary: Palette.known,
    outline: Palette.line2,
    outlineVariant: Palette.line,
  );
  final base = ThemeData(colorScheme: scheme).textTheme.apply(
    fontFamily: uiFont,
    bodyColor: Palette.text,
    displayColor: Palette.text,
  );
  const control = RoundedRectangleBorder(borderRadius: Radii.control);
  return ThemeData(
    colorScheme: scheme,
    fontFamily: uiFont,
    textTheme: _type(base),
    focusColor: Palette.accentWash,
    scaffoldBackgroundColor: Palette.canvas,
    dividerColor: Palette.line,
    iconTheme: const IconThemeData(
      size: IconSize.regular,
      color: Palette.text2,
    ),
    navigationRailTheme: const NavigationRailThemeData(
      indicatorColor: Palette.sunken,
      selectedIconTheme: IconThemeData(color: Palette.accent),
      unselectedIconTheme: IconThemeData(color: Palette.text2),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: Palette.sunken,
      indicatorShape: control,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: IconSize.regular,
          color: states.contains(WidgetState.selected)
              ? Palette.accent
              : Palette.text2,
        ),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: Palette.surface,
      selectedColor: Palette.sunken,
      side: BorderSide(color: Palette.line2),
      shape: control,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.canvas,
      foregroundColor: Palette.text,
      elevation: 0,
    ),
    filledButtonTheme: const FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(64, 44)),
        shape: WidgetStatePropertyAll(control),
      ),
    ),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(64, 44)),
        foregroundColor: WidgetStatePropertyAll(Palette.text),
        side: WidgetStatePropertyAll(BorderSide(color: Palette.line2)),
        shape: WidgetStatePropertyAll(control),
      ),
    ),
    cardTheme: const CardThemeData(
      color: Palette.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Palette.line),
        borderRadius: Radii.card,
      ),
    ),
  );
}
