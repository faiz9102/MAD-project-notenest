import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF0B0F14);
  static const backgroundAlt = Color(0xFF10161D);
  static const surface = Color(0xFF151C24);
  static const surfaceElevated = Color(0xFF1B242E);
  static const border = Color(0xFF26313C);

  static const primaryAccent = Color(0xFFC45100);
  static const primaryAccentDark = Color(0xFF9E3F00);
  static const secondaryAccent = Color(0xFFD8A737);
  static const textPrimary = Color(0xFFF3F6F9);
  static const textSecondary = Color(0xFFB4BEC8);
  static const mutedText = Color(0xFF8995A1);
  static const success = Color(0xFF4F9B78);
  static const warning = Color(0xFFD5A747);
  static const error = Color(0xFFBE6A65);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const heroGrid = Color(0x20FFFFFF);
  static const accentMuted = Color(0xFF8F5A32);
  static const goldMuted = Color(0xFFC59A3A);

  static const lightBackground = Color(0xFFFFFFFF);
  static const lightBackgroundAlt = Color(0xFFF3F5F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightTextPrimary = Color(0xFF18212B);
  static const lightTextSecondary = Color(0xFF596674);
  static const lightBorder = Color(0xFFE0E5EA);
  static const lightSecondaryAccent = Color(0xFF795400);

  // Snackbar & feature strip tokens
  static const snackbarDarkBg = Color(0xFF1B2430);
  static const snackbarLightBg = Color(0xFFFFFFFF);
  static const snackbarSuccess = Color(0xFF2E9E6B);
  static const snackbarError = Color(0xFFD94A4A);
  static const snackbarWarning = Color(0xFFE09F24);
  static const snackbarInfo = primaryAccent;
  static const featureStripBg = Color(0xFF0E1319);
  static const backButtonBg = Color(0x730B0F14);
  static const backButtonBorder = Color(0x33FFFFFF);

  static const pdf = Color(0xFFC67A75);
  static const pptx = Color(0xFFC58B55);
  static const docx = Color(0xFF718DAA);
  static const markdown = Color(0xFF668F82);

  static const accentGradient = [primaryAccent, primaryAccentDark];
  static const heroOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x190B0F14), Color(0x990B0F14), Color(0xFF0B0F14)],
    stops: [0, 0.53, 1],
  );
  static const heroOverlayBright = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xBF0B0F14), Color(0x660B0F14), Color(0x1F0B0F14)],
    stops: [0, 0.55, 1],
  );
  static const cardGlow = RadialGradient(
    colors: [Color(0x1FC45100), Color(0x000B0F14)],
  );

  // Kept as aliases for existing presentation widgets.
  static const primary = primaryAccent;
  static const primaryDark = primaryAccentDark;
  static const secondary = secondaryAccent;
  static const accent = secondaryAccent;
  static const highlight = Color(0xFFC77972);
  static const darkHighlight = Color(0xFFD48A7C);
  static const darkPrimary = primaryAccent;
  static const darkPrimaryDark = primaryAccentDark;
  static const darkSecondary = secondaryAccent;
  static const darkAccent = secondaryAccent;
  static const darkBackground = background;
  static const darkSurface = surface;
  static const darkTextPrimary = textPrimary;
  static const darkTextSecondary = textSecondary;
  static const darkSuccess = success;
  static const orangeAccent = Color(0xFFD1783C);
  static const roseAccent = Color(0xFFBA706D);
  static const brandLight = Color(0xFFF0D6C1);
  static const brandOverlay = Color(0x55FFFFFF);
  static const logoSpark = secondaryAccent;
  static const brandGradient = accentGradient;
  static const semesterGradients = [
    [primaryAccent, primaryAccentDark],
    [secondaryAccent, Color(0xFF8F6A2B)],
    [Color(0xFF718DAA), Color(0xFF3D5267)],
    [Color(0xFF668F82), Color(0xFF38594D)],
  ];
}
