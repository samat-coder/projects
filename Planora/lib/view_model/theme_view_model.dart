import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeViewModel extends GetxController {
  ThemeViewModel({required ThemeMode initialTheme, Box? settingsBox})
    : themeMode = initialTheme.obs,
      _settingsBox = settingsBox;

  final Rx<ThemeMode> themeMode;
  Box? _settingsBox;

  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  void attachSettingsBox(Box settingsBox) {
    _settingsBox = settingsBox;
  }

  Future<void> setDarkMode(bool value) async {
    final nextTheme = value ? ThemeMode.dark : ThemeMode.light;
    themeMode.value = nextTheme;
    Get.changeThemeMode(nextTheme);
    await _settingsBox?.put('darkModeEnabled', value);
  }
}
