import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTextStyles {
  static const double compactHeroSize = 30;
  static const double wideHeroSize = 36;

  static TextStyle heroDisplay(double fontSize) => GoogleFonts.playfairDisplay(
    fontSize: fontSize,
    fontWeight: FontWeight.w800,
    fontStyle: FontStyle.italic,
    height: 1.08,
    letterSpacing: -0.3,
    color: const Color(0xFFF3F6F9),
  );

  static TextTheme textTheme(Brightness brightness) {
    final color = brightness == Brightness.light
        ? const Color(0xFF18212B)
        : const Color(0xFFF3F6F9);
    final base = GoogleFonts.interTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(bodyColor: color, displayColor: color);
    return base.copyWith(
      displayLarge: GoogleFonts.poppins(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: color,
        height: 1.1,
        letterSpacing: -0.6,
      ),
      displayMedium: GoogleFonts.poppins(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: -0.5,
      ),
      displaySmall: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: -0.4,
      ),
      headlineLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: -0.4,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: color,
      ),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: color,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 16.5,
        fontWeight: FontWeight.w600,
        color: color,
      ),
      titleMedium: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: color,
      ),
      titleSmall: GoogleFonts.poppins(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: color,
      ),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 14.5),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 13.5),
      bodySmall: base.bodySmall?.copyWith(fontSize: 12),
      labelLarge: base.labelLarge?.copyWith(fontSize: 13),
      labelMedium: base.labelMedium?.copyWith(fontSize: 11.5),
      labelSmall: base.labelSmall?.copyWith(fontSize: 10.5),
    );
  }
}
