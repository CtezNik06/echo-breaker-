// lib/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color backgroundPrimary = Color(0xFF0D1117);
  static const Color backgroundSurface = Color(0xFF161B22);
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color accentPrimary = Color(0xFF58A6FF);
  static const Color biasLeft = Color(0xFF388BFD);
  static const Color biasCenter = Color(0xFFA371F7);
  static const Color biasRight = Color(0xFFDA3633);
  static const Color progressTrack = Color(0xFF30363D);
}

class AppTheme {
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.backgroundPrimary,
    primaryColor: AppColors.accentPrimary,
    
    // App Bar Theme
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundPrimary,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    ),
    
    // Card Theme
    cardTheme: CardThemeData(
      color: AppColors.backgroundSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),

    // Chip Theme
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.backgroundSurface,
      disabledColor: AppColors.backgroundSurface,
      selectedColor: AppColors.accentPrimary,
      secondarySelectedColor: AppColors.accentPrimary,
      labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
      secondaryLabelStyle: GoogleFonts.inter(color: AppColors.textPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),

    // Text Theme
    textTheme: TextTheme(
      headlineLarge: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
      headlineMedium: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary), // H2
      headlineSmall: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary), // H3
      bodyLarge: GoogleFonts.inter(fontSize: 16, color: AppColors.textPrimary), // Body
      bodyMedium: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary), // Metadata
      labelSmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary, letterSpacing: 0.5), // Caption
    ),
  );
}