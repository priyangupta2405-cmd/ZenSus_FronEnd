import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors taken from the ZensusTech site at https://zensustech.com/.
class ZensusColors {
  static const background = Color(0xFFF6F9FD);
  static const foreground = Color(0xFF0E1C36);
  static const primary = Color(0xFF1873EA);
  static const onPrimary = Color(0xFFFAFCFE);
  static const secondary = Color(0xFFEAF1F8);
  static const accent = Color(0xFFE0EEFF);
  static const muted = Color(0xFFECF2F8);
  static const border = Color(0xFFD8DFE7);
  static const heroStart = Color(0xFF091836);
  static const heroEnd = Color(0xFF040D22);
  static const heroText = Color(0xFFF8FAFD);

  static const heroGradient = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.8, 1),
    colors: [heroStart, heroEnd],
  );
}

ThemeData buildZensusTheme() {
  const base = ColorScheme(
    brightness: Brightness.light,
    primary: ZensusColors.primary,
    onPrimary: ZensusColors.onPrimary,
    secondary: ZensusColors.secondary,
    onSecondary: ZensusColors.foreground,
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    surface: Colors.white,
    onSurface: ZensusColors.foreground,
  );
  final textTheme = GoogleFonts.manropeTextTheme().apply(
    bodyColor: ZensusColors.foreground,
    displayColor: ZensusColors.foreground,
  );
  final radius = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  return ThemeData(
    useMaterial3: true,
    colorScheme: base,
    scaffoldBackgroundColor: ZensusColors.background,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: ZensusColors.foreground,
      elevation: 0,
      titleTextStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ZensusColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: radius,
        textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ZensusColors.foreground,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: ZensusColors.border),
        shape: radius,
        textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ZensusColors.primary,
        textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ZensusColors.muted,
      labelStyle: textTheme.bodyMedium?.copyWith(color: ZensusColors.foreground),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ZensusColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ZensusColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ZensusColors.primary, width: 1.6),
      ),
    ),
    dividerTheme: const DividerThemeData(color: ZensusColors.border),
  );
}
