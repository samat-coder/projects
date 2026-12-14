import 'package:flutter/material.dart';
import 'package:smart_assistent/theme/app_colors.dart';

class AppStyles {
  // Common Shadow for premium cards
  static List<BoxShadow> get softShadow => AppColors.softShadow;

  // Slightly heavier shadow
  static List<BoxShadow> get dropShadow => AppColors.isDark
      ? const [
          BoxShadow(
            color: Color(0x77000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x0F1C2440),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ];

  // Base border radius for most elements
  static BorderRadius defaultBorderRadius = BorderRadius.circular(20);
  static BorderRadius smallBorderRadius = BorderRadius.circular(12);
}
