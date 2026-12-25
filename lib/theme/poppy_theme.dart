import 'package:material_ui/material_ui.dart';

class PoppyColors {
  PoppyColors._();

  // Finch-inspired pastel sky, crisp white cards, and sunny yellow accents.
  static const Color ink = Color(0xFF2B3445);
  static const Color mutedInk = Color(0xFF6E7D95);
  static const Color skyTop = Color(0xFFCDE9FF);
  static const Color skyMid = Color(0xFF9AD3FF);
  static const Color skyBottom = Color(0xFF7AC2FA);
  static const Color navBlue = Color(0xFF5FAEF2);

  static const Color white = Color(0xFFFFFFFF);
  static const Color frost = Color(0x66FFFFFF);
  static const Color inputBg = Color(0xFFF2F7FC);

  static const Color yellow = Color(0xFFFFD55C);
  static const Color softYellow = Color(0xFFFFF3CC);
  static const Color pink = Color(0xFFFFAFC8);
  static const Color softPink = Color(0xFFFFE6EF);
  static const Color mint = Color(0xFFD6F5E3);
  static const Color red = Color(0xFFE8394A);
}

class PoppyTheme {
  PoppyTheme._();

  static ThemeData get themeData {
    const baseTextTheme = TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: PoppyColors.ink,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 23,
        fontWeight: FontWeight.w700,
        color: PoppyColors.ink,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: PoppyColors.ink,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 16,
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
      scaffoldBackgroundColor: PoppyColors.skyMid,
      colorScheme: const ColorScheme.light(
        primary: PoppyColors.navBlue,
        secondary: PoppyColors.yellow,
        error: PoppyColors.red,
        surface: PoppyColors.white,
        onPrimary: PoppyColors.white,
        onSecondary: PoppyColors.ink,
        onSurface: PoppyColors.ink,
      ),
      textTheme: baseTextTheme,
      dialogTheme: DialogThemeData(
        backgroundColor: PoppyColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
    );
  }
}
