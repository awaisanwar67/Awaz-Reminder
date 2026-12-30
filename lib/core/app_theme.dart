import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const navy = Color(0xFF1E1B4B);
  static const deepViolet = Color(0xFF3B1B8F);
  static const violet = Color(0xFF6D28D9);
  static const lightViolet = Color(0xFF8B5CF6);
  static const amber = Color(0xFFFFB020);
  static const green = Color(0xFF22C55E);
  static const rose = Color(0xFFE11D74);
  static const teal = Color(0xFF0E7490);
  static const bg = Color(0xFFF7F5FF);
  static const chip = Color(0xFFF1EEFB);
  static const border = Color(0xFFDDD6FE);
  static const grey = Color(0xFF4B5563);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepViolet, violet, lightViolet],
  );

  static const cardColors = [violet, rose, teal];
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.violet),
        scaffoldBackgroundColor: AppColors.bg,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      );
}
