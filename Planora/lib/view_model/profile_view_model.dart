import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:audioplayers/audioplayers.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:smart_assistent/model/focus_session_model.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/services/notification_service.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/view_model/theme_view_model.dart';
import 'package:smart_assistent/view_model/insights_view_model.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ProfileViewModel extends GetxController {
  final RxBool notificationsEnabled = true.obs;
  final RxBool darkModeEnabled = false.obs;
  final RxBool aiSuggestionsEnabled = true.obs;
  final RxString selectedSound = 'default'.obs;
  final RxString userName = 'User'.obs;
  final RxString userBio = 'Stay productive and focused.'.obs;
  final RxString appVersion = '1.0.0'.obs;
  final RxString profileImagePath = ''.obs;
  final RxString tempProfileImagePath = ''.obs;

  final _notificationService = NotificationService();
  late final ThemeViewModel _themeViewModel;
  final AudioPlayer _audioPlayer = AudioPlayer();

  late Box _settingsBox;

  @override
  void onInit() {
    super.onInit();
    _themeViewModel = Get.isRegistered<ThemeViewModel>()
        ? Get.find<ThemeViewModel>()
        : Get.put(ThemeViewModel(initialTheme: ThemeMode.light));
    darkModeEnabled.value = _themeViewModel.isDarkMode;
    ever(_themeViewModel.themeMode, (_) {
      darkModeEnabled.value = _themeViewModel.isDarkMode;
    });
    _settingsBox = Hive.box('settings');
    _themeViewModel.attachSettingsBox(_settingsBox);
    _loadSettings();
    _fetchAppVersion();
  }

  Future<void> _fetchAppVersion() async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    appVersion.value = packageInfo.version;
  }

  void _loadSettings() {
    notificationsEnabled.value = _settingsBox.get(
      'notificationsEnabled',
      defaultValue: true,
    );
    darkModeEnabled.value = _settingsBox.get(
      'darkModeEnabled',
      defaultValue: false,
    );
    aiSuggestionsEnabled.value = _settingsBox.get(
      'aiSuggestionsEnabled',
      defaultValue: true,
    );
    selectedSound.value = _settingsBox.get(
      'selectedSound',
      defaultValue: 'default',
    );
    userName.value = _settingsBox.get('userName', defaultValue: 'Alex Johnson');
    userBio.value = _settingsBox.get(
      'userBio',
      defaultValue: 'Focused on growth and productivity.',
    );
    profileImagePath.value = _settingsBox.get(
      'profileImagePath',
      defaultValue: '',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _themeViewModel.setDarkMode(darkModeEnabled.value);
    });
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
    _settingsBox.put('notificationsEnabled', value);
  }

  void toggleDarkMode(bool value) {
    darkModeEnabled.value = value;
    _themeViewModel.setDarkMode(value);
  }

  void toggleAiSuggestions(bool value) {
    aiSuggestionsEnabled.value = value;
    _settingsBox.put('aiSuggestionsEnabled', value);
  }

  void playSoundSample(String soundName) async {
    try {
      await _audioPlayer.stop();
      if (soundName == 'iphone') {
        await _audioPlayer.setReleaseMode(ReleaseMode.stop);
        await _audioPlayer.setSource(AssetSource('sounds/iphone.mp3'));
        await _audioPlayer.resume();
      } else if (soundName == 'default') {
        HapticFeedback.mediumImpact();
        SystemSound.play(SystemSoundType.click);
        Get.snackbar(
          'Sound Selected',
          'Default system sound will be used.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.white,
          colorText: const Color(0xFF6366F1), // Using a primary color like purple
          icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF6366F1)),
        );
      }
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  void changeSound(String soundName) {
    selectedSound.value = soundName;
    _settingsBox.put('selectedSound', soundName);
    playSoundSample(soundName);
    // Reap notification channels created for previously selected sounds so
    // they don't accumulate in the system settings over time.
    _notificationService.cleanupStaleReminderChannels();
  }

  Future<void> updateProfile(String name, String bio) async {
    userName.value = name;
    userBio.value = bio;
    profileImagePath.value = tempProfileImagePath.value;
    await _settingsBox.put('userName', name);
    await _settingsBox.put('userBio', bio);
    await _settingsBox.put('profileImagePath', tempProfileImagePath.value);

    Get.snackbar(
      'Profile Updated',
      'Your profile changes have been saved successfully.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
    );
  }

  Future<void> pickTempProfileImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);
      if (image != null) {
        final directory = await getApplicationDocumentsDirectory();
        final fileName = 'profile_temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final savedImage = await File(image.path).copy('${directory.path}/$fileName');
        tempProfileImagePath.value = savedImage.path;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick photo: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  void removeTempProfileImage() {
    tempProfileImagePath.value = '';
  }

  Future<void> exportData() async {
    try {
      // 1. Get Reminders
      final reminderBox = Hive.box<Reminder>('reminders');
      final remindersData = reminderBox.values
          .map(
            (r) => {
              'title': r.title,
              'type': r.type,
              'date': r.date.toIso8601String(),
              'time': r.time,
              'repeat': r.repeat,
              'priority': r.priority,
              'notes': r.notes,
              'createdAt': r.createdAt.toIso8601String(),
              'customDays': r.customDays,
              'remindMe': r.remindMe,
              'customRemindTime': r.customRemindTime,
              'isCompleted': r.isCompleted,
              'isImportant': r.isImportant,
              'notificationId': r.notificationId,
            },
          )
          .toList();

      // 2. Get Focus History
      final focusBox = Hive.box<FocusSession>('focus_history');
      final focusData = focusBox.values
          .map(
            (f) => {
              'taskTitle': f.taskTitle,
              'startTime': f.startTime.toIso8601String(),
              'durationMinutes': f.durationMinutes,
              'isCompleted': f.isCompleted,
            },
          )
          .toList();

      // 3. Get Settings
      final settingsData = {};
      for (var key in _settingsBox.keys) {
        settingsData[key.toString()] = _settingsBox.get(key);
      }

      // 4. Combine into a single JSON object
      Map<String, dynamic> backup = {
        'version': '1.0',
        'exportDate': DateTime.now().toIso8601String(),
        'userName': userName.value,
        'reminders': remindersData,
        'focusHistory': focusData,
        'settings': settingsData,
      };

      String jsonString = const JsonEncoder.withIndent('  ').convert(backup);

      final directory = await getTemporaryDirectory();
      final fileName =
          'SmartAssistant_Backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(jsonString);

      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          subject: 'Smart Assistant Backup - ${userName.value}',
        ),
      );

      if (result.status == ShareResultStatus.success) {
        Get.snackbar(
          'Export Successful',
          'Backup file successfully shared/saved.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          icon: const Icon(Icons.download_done_rounded, color: Colors.white),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Export Failed',
        'Error during backup: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  Future<void> resetAllData() async {
    Get.dialog(
      AlertDialog(
        title: const Text('Reset All Data'),
        content: const Text(
          'Are you sure you want to delete all tasks and reset settings? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await _performReset();
            },
            child: const Text(
              'Reset',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }

  Future<void> _performReset() async {
    try {
      // 1. Clear Reminders & Focus History
      final reminderBox = Hive.box<Reminder>('reminders');
      await reminderBox.clear();

      final focusHistoryBox = Hive.box<FocusSession>('focus_history');
      await focusHistoryBox.clear();

      // 2. Clear AI Chat History
      final aiHistoryBox = await Hive.openBox('ai_chat_history');
      await aiHistoryBox.clear();

      // 3. Cancel All Notifications
      await _notificationService.cancelAllNotifications();

      // 4. Reset Settings (Including Mic Tip & AI Cache)
      await _settingsBox.clear();

      // Explicitly reset these to defaults (already covered by clear but for safety)
      await _settingsBox.put('userName', 'User');
      await _settingsBox.put('hasSeenMicTip', false);

      _loadSettings(); // Reload defaults into variables

      // 5. Refresh HomeViewModel in-memory state
      if (Get.isRegistered<HomeViewModel>()) {
        final homeVm = Get.find<HomeViewModel>();
        homeVm.focusHistory.clear();
        homeVm.totalFocusMinutesToday.value = 0;
        homeVm.isDeepWorkMode.value = false;
        homeVm.remainingSeconds.value = 0;
        homeVm.startSeconds.value = 0;
        homeVm.focusTask.value = null;
        homeVm.showMicTip.value = true; // Show tip again!
      }

      // 6. Refresh InsightsViewModel state
      if (Get.isRegistered<InsightsViewModel>()) {
        final insightsVm = Get.find<InsightsViewModel>();
        insightsVm.bestStreak.value = 0;
        insightsVm.streakCount.value = 0;
        insightsVm.productivityScore.value = 0;
        insightsVm.aiInsight.value = "Analyzing your productivity...";
        // This will fetch fresh (empty) insight
        insightsVm.fetchAiInsight(forceRefresh: true);
      }

      Get.snackbar(
        'System Reset',
        'All data and settings have been restored to defaults.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1F2937),
        colorText: Colors.white,
        icon: const Icon(Icons.restore_rounded, color: Colors.white),
      );
    } catch (e) {
      Get.snackbar('Reset Error', 'Failed to clear some data: $e');
    }
  }
}
