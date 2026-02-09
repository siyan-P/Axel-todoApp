import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppPalette {
  static const Color primary = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color lightBg = Color(0xFFF9FAFB);
  static const Color darkBg = Color(0xFF0F172A);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color white = Colors.white;
  static const Color transparent = Colors.transparent;
}

class AppTheme {
  static ThemeData get lightThemeMode => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: AppPalette.primary,
      secondary: AppPalette.secondary,
      error: AppPalette.error,
      surface: AppPalette.lightBg,
      onSurface: AppPalette.textPrimary,
    ),
    scaffoldBackgroundColor: AppPalette.lightBg,
    textTheme: _textTheme,
    cardTheme: _cardTheme,
    elevatedButtonTheme: _elevatedButtonThemeData,
  );

  static ThemeData get darkThemeMode => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppPalette.primary,
      secondary: AppPalette.secondary,
      error: AppPalette.error,
      surface: AppPalette.darkBg,
      onSurface: AppPalette.white,
    ),
    scaffoldBackgroundColor: AppPalette.darkBg,
    textTheme: _textTheme.apply(
      bodyColor: AppPalette.white,
      displayColor: AppPalette.white,
    ),
    cardTheme: _cardTheme.copyWith(
      color: AppPalette.darkBg,
      surfaceTintColor: AppPalette.transparent,
    ),
    elevatedButtonTheme: _elevatedButtonThemeData,
  );

  static TextTheme get _textTheme => GoogleFonts.interTextTheme();

  static CardThemeData get _cardTheme => CardThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 2,
    shadowColor: Colors.black12,
    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
  );

  static ElevatedButtonThemeData get _elevatedButtonThemeData =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppPalette.primary,
          foregroundColor: AppPalette.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          elevation: 0,
        ),
      );
}
