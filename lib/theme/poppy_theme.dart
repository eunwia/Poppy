import 'package:material_ui/material_ui.dart';

class PoppyColors {
  PoppyColors._();

  static const Color ink = Color(0xFF1E1210);
  static const Color mutedInk = Color(0xFF6B534E);
  static const Color pink = Color(0xFFFFAFC8);
  static const Color softPink = Color(0xFFFFE5EE);
  static const Color yellow = Color(0xFFFFD55C);
  static const Color softYellow = Color(0xFFFFF4CC);
  static const Color red = Color(0xFFE8394A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color cream = Color(0xFFFFFAFB);
  static const Color mint = Color(0xFFB8F2D0);
}

class PoppyTheme {
  PoppyTheme._();

  static ThemeData get themeData {
    const baseTextTheme = TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: PoppyColors.ink,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: PoppyColors.ink,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: PoppyColors.ink,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: PoppyColors.ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: PoppyColors.ink,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: PoppyColors.mutedInk,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: PoppyColors.ink,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Fredoka',
      scaffoldBackgroundColor: PoppyColors.white,
      colorScheme: const ColorScheme.light(
        primary: PoppyColors.pink,
        secondary: PoppyColors.yellow,
        error: PoppyColors.red,
        surface: PoppyColors.white,
        onPrimary: PoppyColors.ink,
        onSecondary: PoppyColors.ink,
        onSurface: PoppyColors.ink,
      ),
      textTheme: baseTextTheme,
      dialogTheme: DialogThemeData(
        backgroundColor: PoppyColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: PoppyColors.ink, width: 3),
        ),
      ),
    );
  }
}
