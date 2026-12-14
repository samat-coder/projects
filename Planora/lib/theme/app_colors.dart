import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/view_model/theme_view_model.dart';

class AppColors {
  static bool get isDark => Get.isRegistered<ThemeViewModel>()
      ? Get.find<ThemeViewModel>().isDarkMode
      : Get.isDarkMode;

  static Color get primary =>
      isDark ? const Color(0xFF3A7F88) : const Color(0xFF3928D8);
  static Color get background =>
      isDark ? const Color(0xFF08111F) : const Color(0xFFF7F9FC);
  static Color get surface => isDark ? const Color(0xFF111827) : Colors.white;
  static Color get elevatedSurface =>
      isDark ? const Color(0xFF172033) : Colors.white;
  static Color get darkText =>
      isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
  static Color get softText =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  static Color get redColor =>
      isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
  static Color get borderLight =>
      isDark ? const Color(0xFF263244) : const Color(0xFFE2E8F0);
  static Color get greenText =>
      isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
  static Color get greenBg =>
      isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5);
  static Color get orangeText =>
      isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
  static Color get orangeBg =>
      isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7);
  static Color get redBg =>
      isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2);

  static List<BoxShadow> get softShadow => isDark
      ? const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ];
}
