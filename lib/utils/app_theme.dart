
import 'package:flutter/material.dart';

class AppTheme {
  // ==========================================
  // WATERBUDDY COLOUR PALETTE
  // ==========================================

  static const Color primary = Color(0xFF0077B6);
  static const Color secondary = Color(0xFF00B4D8);
  static const Color navy = Color(0xFF123B63);
  static const Color iceBlue = Color(0xFF90E0EF);

  static const Color background = Color(0xFFEDF6FC);
  static const Color textDark = Color(0xFF102A43);
  static const Color textGrey = Color(0xFF64788A);

  // Dark Mode colours
  static const Color darkBackground = Color(0xFF0C1726);
  static const Color darkSurface = Color(0xFF192B3E);
  static const Color darkText = Color(0xFFF1F7FF);
  static const Color darkTextGrey = Color(0xFF9BAFC3);

  // ==========================================
  // LIGHT MODE
  // ==========================================



  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness ==
        Brightness.dark;
  }

  static Color pageBackground(BuildContext context) {
    return isDark(context)
        ? darkBackground
        : background;
  }

  static Color cardBackground(BuildContext context) {
    return isDark(context)
        ? darkSurface
        : Colors.white;
  }

  static Color primaryText(BuildContext context) {
    return isDark(context)
        ? darkText
        : textDark;
  }

  static Color secondaryText(BuildContext context) {
    return isDark(context)
        ? darkTextGrey
        : textGrey;
  }

  static Color accentColor(BuildContext context) {
    return isDark(context)
        ? iceBlue
        : primary;
  }

  static Color iconBackground(BuildContext context) {
    return isDark(context)
        ? const Color(0xFF254059)
        : background;
  }

  static Color borderColor(BuildContext context) {
    return isDark(context)
        ? const Color(0xFF30475E)
        : const Color(0xFFDDE8F0);
  }
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      primaryColor: primary,
      scaffoldBackgroundColor: background,
      cardColor: Colors.white,

      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: secondary,
        surface: Colors.white,
        onSurface: textDark,
        onPrimary: Colors.white,
        error: Color(0xFFDC2626),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: false,
      ),

      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xFFDDF2FC),
        elevation: 0,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 52),
          side: const BorderSide(
            color: primary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: background,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: primary,
            width: 1.5,
          ),
        ),
      ),

      dividerColor: const Color(0xFFDDE8F0),
    );
  }

  // ==========================================
  // DARK MODE
  // ==========================================

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      primaryColor: iceBlue,
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkSurface,

      colorScheme: const ColorScheme.dark(
        primary: iceBlue,
        secondary: secondary,
        surface: darkSurface,
        onSurface: darkText,
        onPrimary: textDark,
        error: Color(0xFFFF8A80),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: darkText,
        elevation: 0,
        centerTitle: false,
      ),

      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: darkSurface,
        indicatorColor: Color(0xFF254F69),
        elevation: 0,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: iceBlue,
          minimumSize: const Size(0, 52),
          side: const BorderSide(
            color: iceBlue,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: iceBlue,
            width: 1.5,
          ),
        ),
      ),

      dividerColor: const Color(0xFF30475E),
    );
  }
}