import 'package:material_ui/material_ui.dart';

/// The whole palette. Five families, nothing else.
///
/// The scene is a field the fire has already left, just before dawn: warm grey
/// ash, orange embers under it, deep red coal, a little pink on the far sky.
///
/// No purple and no purple-to-pink gradients: see CLAUDE.md, "Giao diện".
abstract final class Ash {
  /// Deepest background, the sky overhead.
  static const night = Color(0xFF231E1C);

  /// Behind the board.
  static const deep = Color(0xFF2B2522);

  /// Ash, untouched cell.
  static const cell = Color(0xFF4A403A);

  /// Ash, cell already touched.
  static const cellOpen = Color(0xFF342D29);

  /// Grain and edges on the ash.
  static const grain = Color(0xFF5C5049);

  /// Thin smoke, muted text.
  static const smoke = Color(0xFF9D9089);

  /// Plain text on the field.
  static const text = Color(0xFFEDE4DC);

  /// Ember, the one accent.
  static const ember = Color(0xFFE8892B);

  /// Ember, lit.
  static const emberBright = Color(0xFFFFC06B);

  /// Coal, deeper than ember.
  static const coal = Color(0xFFB4441A);

  /// The far sky at dawn. Used sparingly, never as a gradient to purple.
  static const dawn = Color(0xFFD99A8A);
}

/// Colour of the number a touch reveals.
///
/// Near reads warm and solid, far reads pale and thin, so "hot" and "cold" can
/// be seen before the digit is read (docs/GAME_DESIGN.md, "Cách vẽ").
Color readingColor(int reading, int boardSize) {
  if (reading == 0) return Ash.emberBright;
  final far = (boardSize - 1).clamp(1, 99);
  final t = ((reading - 1) / far).clamp(0.0, 1.0);
  return Color.lerp(Ash.emberBright, Ash.smoke, t)!;
}

/// Weight of the number: near is heavier.
FontWeight readingWeight(int reading) => reading <= 1
    ? FontWeight.w800
    : reading == 2
        ? FontWeight.w700
        : FontWeight.w600;

ThemeData emberTheme() {
  const scheme = ColorScheme.dark(
    primary: Ash.ember,
    onPrimary: Ash.night,
    secondary: Ash.dawn,
    onSecondary: Ash.night,
    surface: Ash.deep,
    onSurface: Ash.text,
    error: Ash.coal,
    onError: Ash.text,
  );

  TextStyle t(double size, FontWeight weight, {Color color = Ash.text}) =>
      TextStyle(
        fontFamily: 'Nunito',
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.3,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Ash.night,
    fontFamily: 'Nunito',
    splashFactory: NoSplash.splashFactory,
    textTheme: TextTheme(
      displaySmall: t(34, FontWeight.w800),
      headlineMedium: t(26, FontWeight.w800),
      headlineSmall: t(22, FontWeight.w700),
      titleLarge: t(19, FontWeight.w700),
      titleMedium: t(17, FontWeight.w600),
      bodyLarge: t(16, FontWeight.w400),
      bodyMedium: t(15, FontWeight.w400),
      bodySmall: t(13, FontWeight.w400, color: Ash.smoke),
      labelLarge: t(16, FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Ash.ember,
        foregroundColor: Ash.night,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: t(17, FontWeight.w800, color: Ash.night),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Ash.dawn,
        textStyle: t(16, FontWeight.w600, color: Ash.dawn),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Ash.ember : Ash.smoke,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? Ash.ember.withValues(alpha: 0.35)
            : Ash.cellOpen,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Ash.night,
      foregroundColor: Ash.text,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: t(21, FontWeight.w800),
    ),
    dividerColor: Ash.grain,
  );
}
