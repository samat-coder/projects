import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/services.dart';
import '../../app/theme/app_theme.dart';

class SettingsController extends GetxController {
  final _box = GetStorage();

  // ── Notifications ──────────────────────────────────────────────
  final businessReminders = true.obs;
  final aiRecommendations = true.obs;
  final marketAlerts = false.obs;

  // ── Appearance ─────────────────────────────────────────────────
  final isDarkMode = false.obs;
  final selectedThemeIndex = 0.obs; // 0=Blue, 1=Purple, 2=Green, 3=Orange

  static const themeColors = [
    Color(0xFF4A72FF),
    Color(0xFF8B5CF6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
  ];

  static const themeNames = ['Ocean Blue', 'Royal Purple', 'Emerald', 'Amber'];

  // ── Security ───────────────────────────────────────────────────
  final isAppLockEnabled = false.obs;
  final hasPin = false.obs;
  final _pin = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadPrefs();
  }

  void _loadPrefs() {
    businessReminders.value = _box.read('businessReminders') ?? true;
    aiRecommendations.value = _box.read('aiRecommendations') ?? true;
    marketAlerts.value = _box.read('marketAlerts') ?? false;
    isDarkMode.value = _box.read('isDarkMode') ?? false;
    selectedThemeIndex.value = _box.read('themeIndex') ?? 0;
    isAppLockEnabled.value = _box.read('appLock') ?? false;
    _pin.value = _box.read('pin') ?? '';
    hasPin.value = _pin.value.isNotEmpty;
  }

  void toggleBusinessReminders(bool v) {
    businessReminders.value = v;
    _box.write('businessReminders', v);
  }

  void toggleAiRecommendations(bool v) {
    aiRecommendations.value = v;
    _box.write('aiRecommendations', v);
  }

  void toggleMarketAlerts(bool v) {
    marketAlerts.value = v;
    _box.write('marketAlerts', v);
  }

  void toggleDarkMode(bool v) {
    isDarkMode.value = v;
    _box.write('isDarkMode', v);
    _updateTheme();
  }

  void selectTheme(int index) {
    selectedThemeIndex.value = index;
    _box.write('themeIndex', index);
    _updateTheme();
  }

  void _updateTheme() {
    Get.changeTheme(AppTheme.createTheme(
      primaryColor: primaryColor,
      isDarkMode: isDarkMode.value,
    ));
  }

  Color get primaryColor => themeColors[selectedThemeIndex.value];

  void toggleAppLock(bool v) {
    if (v && !hasPin.value) {
      // Prompt to set a PIN first
      _showSetPinDialog();
      return;
    }
    isAppLockEnabled.value = v;
    _box.write('appLock', v);
  }

  void changePin() {
    _showSetPinDialog(isChange: true);
  }

  void _showSetPinDialog({bool isChange = false}) {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(isChange ? 'Change PIN' : 'Set PIN', style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Enter 4-digit PIN',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Confirm PIN',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A72FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              if (pinController.text.length == 4 && pinController.text == confirmController.text) {
                _pin.value = pinController.text;
                hasPin.value = true;
                isAppLockEnabled.value = true;
                _box.write('pin', pinController.text);
                _box.write('appLock', true);
                Get.back();
                Get.snackbar('✅ PIN Set', 'App lock is now enabled', backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
              } else {
                Get.snackbar('❌ PIN Mismatch', 'PINs do not match or are less than 4 digits', backgroundColor: Colors.red, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
              }
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  bool verifyPin(String input) => input == _pin.value;
}
