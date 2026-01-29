import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF1B5E20);
  static const Color primaryContainer = Color(0xFFA5D6A7);
  static const Color secondary = Color(0xFFFFCA28);
  static const Color secondaryContainer = Color(0xFFFFF8E1);
  static const Color surface = Color(0xFFFAFAFA);
  static const Color background = Color(0xFFF1F8E9);
  static const Color error = Color(0xFFB00020);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A1A1A);

  static ThemeData lightTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      background: background,
      surface: surface,
      error: error,
      brightness: Brightness.light,
    );

    final base = ThemeData.light();
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      // Use a Google Fonts text theme (fallback to notoSans)
      textTheme: GoogleFonts.notoSansTextTheme(base.textTheme),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      // Note: cardTheme / floatingActionButtonTheme may have different
      // concrete types across Flutter versions; leave defaults to avoid
      // SDK-specific type mismatches in the skeleton.
    );
  }
}
