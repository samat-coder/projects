import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6236FF);
  static const Color primaryDark = Color(0xFF4A19FF);
  static const Color secondary = Color(0xFF00C2FF);
  static const Color accent = Color(0xFFFFD600);
  
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8F9FE);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  
  static const Color inputBorder = Color(0xFFE0E0E0);
  static const Color inputFill = Color(0xFFFBFBFB);
  
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color grey = Colors.grey;

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF00C2FF), // Sky Blue
      Color(0xFFFFFFFF), // White
    ],
  );
}
