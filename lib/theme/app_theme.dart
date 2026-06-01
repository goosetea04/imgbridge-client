import 'package:flutter/material.dart';

class AppTheme {
  // Brand
  static const Color brandGreen      = Color(0xFF0F6E56);
  static const Color brandGreenLight = Color(0xFF1D9E75);
  static const Color brandGreenSurface = Color(0xFFE1F5EE);
  static const Color brandGreenSubtle  = Color(0xFF9FE1CB);

  // Semantic
  static const Color amber        = Color(0xFFBA7517);
  static const Color amberSurface = Color(0xFFFAEEDA);
  static const Color amberBorder  = Color(0xFFFAC775);

  static const Color red        = Color(0xFFA32D2D);
  static const Color redSurface = Color(0xFFFCEBEB);

  static const Color blue        = Color(0xFF185FA5);
  static const Color blueSurface = Color(0xFFE6F1FB);

  static const Color purple        = Color(0xFF534AB7);
  static const Color purpleSurface = Color(0xFFEEEDFE);

  static const Color coral = Color(0xFFD85A30);

  // Neutrals
  static const Color surface      = Color(0xFFF8F7F4);
  static const Color cardBg       = Color(0xFFFFFFFF);
  static const Color border       = Color(0xFFE8E6DF);
  static const Color borderStrong = Color(0xFFCECCC5);

  static const Color textPrimary   = Color(0xFF1A1A18);
  static const Color textSecondary = Color(0xFF6B6960);
  static const Color textTertiary  = Color(0xFF9E9C94);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brandGreen,
        brightness: Brightness.light,
        primary: brandGreen,
        surface: surface,
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor: surface,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: cardBg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: border,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brandGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: brandGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: red),
        ),
        hintStyle: const TextStyle(color: textTertiary, fontSize: 14),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 14),
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 0.5,
        space: 0,
      ),
    );
  }
}
