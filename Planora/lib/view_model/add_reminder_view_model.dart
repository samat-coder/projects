import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/services/notification_service.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class AddReminderViewModel extends GetxController {
  final titleController = TextEditingController();
  final notesController = TextEditingController();
  final customRemindController = TextEditingController();

  final stt.SpeechToText _speech = stt.SpeechToText();
  final isListening = false.obs;
  final speechEnabled = false.obs;

  final isEdit = false.obs;
  Reminder? existingReminder;

  final _selectedType = 'Task'.obs;
  String get selectedType => _selectedType.value;
  set selectedType(String value) {
    _selectedType.value = value;
    if (value == 'Task' && !priorityOptions.contains(selectedPriority)) {
      selectedPriority = 'Medium';
    }
    if (value == 'Event') {
      selectedRepeat = 'None';
    }
  }

  final _selectedDate = DateTime.now().obs;
  DateTime get selectedDate => _selectedDate.value;
  set selectedDate(DateTime value) => _selectedDate.value = value;

  final _selectedTime = TimeOfDay.now().obs;
  TimeOfDay get selectedTime => _selectedTime.value;
  set selectedTime(TimeOfDay value) => _selectedTime.value = value;

  final _selectedRepeat = 'None'.obs;
  String get selectedRepeat => _selectedRepeat.value;
  set selectedRepeat(String value) => _selectedRepeat.value = value;

  final _selectedPriority = 'Medium'.obs;
  String get selectedPriority => _selectedPriority.value;
  set selectedPriority(String value) => _selectedPriority.value = value;
  final List<String> priorityOptions = ['Low', 'Medium', 'High'];

  final selectedCustomDays = <String>[].obs;
  final List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  final remindMeOption = 'None'.obs;
  final List<String> remindMeOptions = [
    'None',
    'Before 5 min',
    'Before 10 min',
    'Before 30 min',
    'Custom',
  ];

  final List<String> reminderTypes = ['Task', 'Event'];
  final List<String> repeatOptions = [
    'None',
    'Daily',
    'Weekly',
    'Monthly',
    'Custom',
  ];

  final timeSuggestion = ''.obs;
  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;

  @override
  void onInit() {
    super.onInit();
    _handleArguments();
    titleController.addListener(_checkForTimeInTitle);
    _initSpeech();
    _loadInterstitialAd();
  }

  void _loadInterstitialAd() {
    String adUnitId = Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/1033173712'
        : 'ca-app-pub-3940256099942544/4411468910';

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint("interstitial ad loaded");
          _interstitialAd = ad;
          _isAdLoaded = true;
        },
        onAdFailedToLoad: (error) {
          debugPrint("interstitial ad load failed");
          _isAdLoaded = false;
          _interstitialAd = null;
        },
      ),
    );
  }

  void _showAd(VoidCallback onComplete) {
    if (_isAdLoaded && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          onComplete();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          onComplete();
        },
      );
      _interstitialAd!.show();
    } else {
      onComplete();
    }
  }

  void _initSpeech() async {
    try {
      speechEnabled.value = await _speech.initialize(
        onError: (val) => isListening.value = false,
        onStatus: (val) {
          if (val == 'done' || val == 'notListening') isListening.value = false;
        },
      );
    } catch (e) {
      speechEnabled.value = false;
    }
  }

  void toggleListening() async {
    if (isListening.value) {
      await _speech.stop();
      isListening.value = false;
    } else {
      if (speechEnabled.value) {
        isListening.value = true;
        await _speech.listen(
          onResult: (val) {
            titleController.text = val.recognizedWords;
            // Place cursor at the end
            titleController.selection = TextSelection.fromPosition(
              TextPosition(offset: titleController.text.length),
            );
          },
        );
      } else {
        Get.snackbar(
          'Speech Error',
          'Speech recognition not available or permission denied.',
          snackPosition: SnackPosition.BOTTOM,
        );
        _initSpeech(); // Try re-initializing
      }
    }
  }

  void _handleArguments() {
    final args = Get.arguments;
    if (args != null && args is Map) {
      isEdit.value = args['isEdit'] ?? false;
      existingReminder = args['reminder'];

      if (isEdit.value && existingReminder != null) {
        titleController.text = existingReminder!.title;
        notesController.text = existingReminder!.notes;
        selectedDate = existingReminder!.date;
        selectedType = existingReminder!.type;
        selectedRepeat = existingReminder!.repeat;
        selectedPriority = existingReminder!.priority;
        remindMeOption.value = existingReminder!.remindMe;
        customRemindController.text = existingReminder!.customRemindTime;
        selectedCustomDays.assignAll(existingReminder!.customDays);

        // Time parsing
        try {
          final timeParts = existingReminder!.time.split(' ');
          final hm = timeParts[0].split(':');
          int hour = int.parse(hm[0]);
          int minute = int.parse(hm[1]);
          if (timeParts.length > 1 &&
              timeParts[1].toLowerCase() == 'pm' &&
              hour < 12) {
            hour += 12;
          }
          if (timeParts.length > 1 &&
              timeParts[1].toLowerCase() == 'am' &&
              hour == 12) {
            hour = 0;
          }
          selectedTime = TimeOfDay(hour: hour, minute: minute);
        } catch (_) {
          _initializeDefaultTime();
        }
      } else {
        if (args['title'] != null) titleController.text = args['title'];
        if (args['date'] != null) selectedDate = args['date'];
        if (args['time'] != null) selectedTime = args['time'];
      }
    } else {
      _initializeDefaultTime();
    }
  }

  void _initializeDefaultTime() {
    final now = DateTime.now();
    int nextHour = now.hour + 1;
    if (nextHour >= 24) nextHour = 0;
    selectedTime = TimeOfDay(hour: nextHour, minute: 0);
  }

  void _checkForTimeInTitle() {
    final text = titleController.text.toLowerCase();
    final RegExp timeRegExp = RegExp(r'at\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)?');
    final match = timeRegExp.firstMatch(text);

    if (match != null) {
      String hour = match.group(1)!;
      String minute = match.group(2) ?? '00';
      String period = match.group(3) ?? '';
      timeSuggestion.value =
          'Set time to $hour:$minute ${period.toUpperCase()}?';
    } else {
      timeSuggestion.value = '';
    }
  }

  void applyTimeSuggestion() {
    final text = titleController.text.toLowerCase();
    final RegExp timeRegExp = RegExp(r'at\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)?');
    final match = timeRegExp.firstMatch(text);

    if (match != null) {
      int hour = int.parse(match.group(1)!);
      int minute = int.parse(match.group(2) ?? '00');
      String period = match.group(3) ?? '';

      if (period == 'pm' && hour < 12) hour += 12;
      if (period == 'am' && hour == 12) hour = 0;

      selectedTime = TimeOfDay(hour: hour, minute: minute);
      timeSuggestion.value = '';
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    notesController.dispose();
    customRemindController.dispose();
    _interstitialAd?.dispose();
    super.onClose();
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      selectedDate = picked;
    }
  }

  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null) {
      selectedTime = picked;
    }
  }

  void toggleCustomDay(String day) {
    if (selectedCustomDays.contains(day)) {
      selectedCustomDays.remove(day);
    } else {
      selectedCustomDays.add(day);
    }
  }

  void saveReminder() async {
    if (titleController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a reminder title',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    final notificationService = NotificationService();
    final settingsBox = Hive.box('settings');
    int currentCount = settingsBox.get('reminder_save_count', defaultValue: 0) as int;
    currentCount++;

    if (isEdit.value && existingReminder != null) {
      // Check if time or date was changed BEFORE updating
      final bool timeChanged =
          existingReminder!.time != _formatTimeForStorage(selectedTime) ||
          existingReminder!.date.year != selectedDate.year ||
          existingReminder!.date.month != selectedDate.month ||
          existingReminder!.date.day != selectedDate.day;

      existingReminder!.title = titleController.text;
      existingReminder!.type = selectedType;
      existingReminder!.date = selectedDate;
      existingReminder!.time = _formatTimeForStorage(selectedTime);
      existingReminder!.repeat = selectedType == 'Task'
          ? selectedRepeat
          : 'None';
      existingReminder!.priority = selectedType == 'Task'
          ? selectedPriority
          : 'None';
      existingReminder!.notes = notesController.text;
      existingReminder!.customDays =
          selectedType == 'Task' && selectedRepeat == 'Custom'
          ? selectedCustomDays.toList()
          : [];
      existingReminder!.remindMe = remindMeOption.value;
      existingReminder!.customRemindTime = remindMeOption.value == 'Custom'
          ? customRemindController.text
          : '';
      existingReminder!.isImportant =
          selectedType == 'Task' && selectedPriority == 'High';

      if (timeChanged) {
        existingReminder!.isCompleted = false;
      }

      await existingReminder!.save();
      await notificationService.scheduleNotification(existingReminder!);

      if (currentCount >= 3) {
        await settingsBox.put('reminder_save_count', 0); // Reset count
        _showAd(() {
          Get.back();
          Get.snackbar(
            'Success',
            'Reminder updated successfully!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        });
      } else {
        await settingsBox.put('reminder_save_count', currentCount); // Increment count
        Get.back();
        Get.snackbar(
          'Success',
          'Reminder updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } else {
      final reminder = Reminder(
        title: titleController.text,
        type: selectedType,
        date: selectedDate,
        time: _formatTimeForStorage(selectedTime),
        repeat: selectedType == 'Task' ? selectedRepeat : 'None',
        priority: selectedType == 'Task' ? selectedPriority : 'None',
        notes: notesController.text,
        createdAt: DateTime.now(),
        customDays: selectedType == 'Task' && selectedRepeat == 'Custom'
            ? selectedCustomDays.toList()
            : [],
        remindMe: remindMeOption.value,
        customRemindTime: remindMeOption.value == 'Custom'
            ? customRemindController.text
            : '',
        isImportant: selectedType == 'Task' && selectedPriority == 'High',
        notificationId: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );

      try {
        final box = Hive.box<Reminder>('reminders');
        await box.add(reminder);
        await notificationService.scheduleNotification(reminder);

        if (currentCount >= 3) {
          await settingsBox.put('reminder_save_count', 0); // Reset count
          _showAd(() {
            Get.back();
            Get.snackbar(
              'Success',
              'Reminder saved successfully!',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          });
        } else {
          await settingsBox.put('reminder_save_count', currentCount); // Increment count
          Get.back();
          Get.snackbar(
            'Success',
            'Reminder saved successfully!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to save reminder: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    }
  }

  String _formatTimeForStorage(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
