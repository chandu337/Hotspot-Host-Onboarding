import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryBlue = Color(0xFF6C63FF);
  static const Color darkBackground = Color(0xFF0D0D0D);
  static const Color textWhite = Colors.white;
  static const Color textGrey = Color(0xFFB3B3B3);

  static ThemeData theme = ThemeData(
    scaffoldBackgroundColor: darkBackground,
    primaryColor: primaryBlue,
    textTheme: TextTheme(
      headlineLarge: GoogleFonts.spaceGrotesk(
        color: textWhite,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: GoogleFonts.inter(
        color: textGrey,
        fontSize: 16,
      ),
      labelLarge: GoogleFonts.inter(
        color: textWhite,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1A1A1A),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      hintStyle: GoogleFonts.inter(color: textGrey),
      contentPadding: const EdgeInsets.all(16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: textWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: const Size(double.infinity, 55),
      ),
    ),
  );
}
