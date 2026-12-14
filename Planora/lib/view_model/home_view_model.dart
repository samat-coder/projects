import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/bindings/reminder_binding.dart';
import 'package:smart_assistent/view_model/ai_chat_view_model.dart';
import 'package:smart_assistent/services/ai_service.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view/add_reminder_view.dart';
import 'package:smart_assistent/services/notification_service.dart';
import 'package:smart_assistent/model/focus_session_model.dart';
import 'package:smart_assistent/services/voice_service.dart';

import '../widgets/deep_work_success_dialog.dart';
import '../widgets/voice_assistant_sheet.dart';

class HomeViewModel extends GetxController with WidgetsBindingObserver {
  final RxInt selectedIndex = 0.obs;

  // Data Lists
  final RxList<Reminder> todayReminders = <Reminder>[].obs;
  final RxList<Reminder> upcomingReminders = <Reminder>[].obs;
  final RxDouble completionPercentage = 0.0.obs;
  final RxBool hasUnreadNotifications = false.obs;

  // Deep Work Mode
  final RxBool isDeepWorkMode = false.obs;
  final RxInt deepWorkDuration = 25.obs; // Default 60 minutes
  final RxInt remainingSeconds = 0.obs;
  final RxInt startSeconds = 0.obs;
  final RxInt totalFocusMinutesToday = 0.obs;
  final Rx<Reminder?> focusTask = Rx<Reminder?>(null);
  final RxString currentFocusQuote = "".obs;
  final RxList<int> durationOptions = [25, 45, 60, 90].obs;
  final RxList<FocusSession> focusHistory = <FocusSession>[].obs;
  final RxBool showTaskError = false.obs;

  // AI Recommendation
  final RxString aiRecommendationTitle = "Finding your focus".obs;
  final RxString aiRecommendationDetail =
      "Checking your current schedule...".obs;
  final RxBool isRecommendationLoading = false.obs;
  final RxBool showMicTip = false.obs;

  Timer? _deepWorkTimer;
  Timer? _timelineRefreshTimer;

  final List<String> focusQuotes = [
    "Focus on being productive instead of busy.",
    "Your focus is your superpower.",
    "One task at a time. Excellence over quantity.",
    "Small steps lead to big achievements.",
    "Stay focused. Stay dedicated. Stay true.",
    "Success is the sum of small efforts repeated daily.",
  ];

  late Box<Reminder> _reminderBox;

  // --- Voice Assistant ---
  final _aiService = AiService();
  final RxBool isProcessingVoice = false.obs;
  BannerAd? homeBannerAd;
  final RxBool isBannerAdLoaded = false.obs;
  bool _shouldStopSpeakingOnDismiss = true;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _reminderBox = Hive.box<Reminder>('reminders');
    _loadReminders();
    _loadFocusStats();
    _loadFocusHistory();

    _reminderBox.listenable().addListener(_loadReminders);
    _syncDeepWorkFromStorage();
    fetchAiRecommendation();
    _checkMicTip();
    _startTimelineTimer();
    _loadBannerAd();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // On returning to the app, Dart timers may have been suspended while
    // backgrounded. Re-sync the countdown from the persisted end time and
    // refresh the timeline so the UI reflects real elapsed time.
    if (state == AppLifecycleState.resumed) {
      _syncDeepWorkFromStorage();
      _loadReminders();
    }
  }

  void _loadBannerAd() {
    String adUnitId = Platform.isAndroid
        ? 'ca-app-pub-3940256099942544/6300978111'
        : 'ca-app-pub-3940256099942544/2934735716';

    homeBannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId: adUnitId,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          isBannerAdLoaded.value = true;
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          isBannerAdLoaded.value = false;
          homeBannerAd = null;
        },
      ),
      request: const AdRequest(),
    );
    homeBannerAd!.load();
  }

  void _checkMicTip() {
    final settingsBox = Hive.box('settings');
    final bool hasSeen = settingsBox.get('hasSeenMicTip', defaultValue: false);
    if (!hasSeen) {
      // Show tip after a short delay so UI is ready
      Future.delayed(const Duration(seconds: 1), () {
        showMicTip.value = true;
      });
    }
  }

  void dismissMicTip() {
    showMicTip.value = false;
    final settingsBox = Hive.box('settings');
    settingsBox.put('hasSeenMicTip', true);
  }

  void _startTimelineTimer() {
    _timelineRefreshTimer?.cancel();
    _timelineRefreshTimer = Timer.periodic(const Duration(seconds: 15), (
      timer,
    ) {
      _loadReminders(); // This will trigger UI update and re-calculate highlights
    });
  }

  void toggleVoiceCommand() {
    final voiceService = Get.find<VoiceService>();

    if (voiceService.isListening.value) {
      voiceService.stopListening();
    } else {
      _shouldStopSpeakingOnDismiss = true; // Reset flag on start
      Get.bottomSheet(
        VoiceAssistantSheet(controller: this),
        isScrollControlled: true,
        isDismissible: true,
      ).then((_) {
        // If bottom sheet is dismissed by user swipe/tap outside, stop listening
        final vs = Get.find<VoiceService>();
        if (vs.isListening.value) {
          vs.stopListening();
        }
        if (_shouldStopSpeakingOnDismiss) {
          vs.stopSpeaking();
        }
        _shouldStopSpeakingOnDismiss = true; // Reset back to default
      });

      voiceService.startListening(
        onResult: (text) {
          if (text.isNotEmpty) {
            _processVoiceInput(text);
          }
        },
      );
    }
  }

  void processVoiceInputFromSheet(String text) {
    _processVoiceInput(text);
  }

  Future<void> _processVoiceInput(String text) async {
    isProcessingVoice.value = true;
    final voiceService = Get.find<VoiceService>();
    try {
      final result = await _aiService.processVoiceCommand(text);
      if (result != null) {
        final action = result['action'];
        final aiText = result['text'];

        if (action is Map<String, dynamic>) {
          final actionMessage = await _executeAiAction(action);
          Get.snackbar(
            'Smart Action',
            actionMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.primary,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
          // Speak action message response
          voiceService.speak(actionMessage);
        } else {
          Get.defaultDialog(
            title: "Voice Assistant",
            middleText: aiText,
            textConfirm: "OK",
            confirmTextColor: Colors.white,
            onConfirm: () {
              voiceService.stopSpeaking();
              Get.back();
            },
          );
          // Speak AI response text
          voiceService.speak(aiText);
        }
      } else {
        const errorMsg = 'Voice command not understood. Please try again.';
        Get.snackbar(
          'Voice Assistant',
          errorMsg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.surface,
          colorText: AppColors.darkText,
        );
        voiceService.speak(errorMsg);
      }
    } catch (e) {
      final errorMsg = 'Could not process voice: $e';
      Get.snackbar('Error', errorMsg);
      voiceService.speak(errorMsg);
    } finally {
      isProcessingVoice.value = false;
      // Close the VoiceAssistantSheet programmatically without stopping speech
      _shouldStopSpeakingOnDismiss = false;
      if (Get.isBottomSheetOpen == true) {
        Get.back();
      }
    }
  }

  Future<String> _executeAiAction(Map<String, dynamic> action) async {
    final type = action['action'];
    if (type == 'create') {
      final title = (action['title'] ?? 'New Task').toString().trim();
      final taskType = _safeOption(action['type'], [
        'Task',
        'Event',
      ], fallback: 'Task');
      final priority = taskType == 'Event'
          ? 'None'
          : _safeOption(action['priority'], [
              'Low',
              'Medium',
              'High',
            ], fallback: 'Medium');
      final repeat = taskType == 'Event'
          ? 'None'
          : _safeOption(action['repeat'], [
              'None',
              'Daily',
              'Weekly',
              'Monthly',
              'Custom',
            ], fallback: 'None');
      final remindMe = _safeOption(action['remindMe'], [
        'None',
        'Before 5 min',
        'Before 10 min',
        'Before 15 min',
        'Before 30 min',
        'Before 1 hour',
        'Custom',
      ], fallback: 'None');
      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final reminder = Reminder(
        title: title.isEmpty ? 'New Task' : title,
        notes: (action['notes'] ?? '').toString(),
        date:
            DateTime.tryParse((action['date'] ?? '').toString()) ??
            DateTime.now(),
        time: (action['time'] ?? '12:00 PM').toString(),
        isCompleted: false,
        priority: priority,
        repeat: repeat,
        type: taskType,
        remindMe: remindMe,
        customRemindTime: (action['customRemindTime'] ?? '').toString(),
        createdAt: DateTime.now(),
        isImportant: taskType != 'Event' && priority == 'High',
        notificationId: notificationId,
      );
      await _reminderBox.add(reminder);
      await NotificationService().scheduleNotification(reminder);
      _loadReminders();
      return '✅ ${reminder.type} added: ${reminder.title}';
    } else if (type == 'delete') {
      final title = (action['title'] ?? '').toString();
      final toDelete = _findReminderByTitle(title);
      if (toDelete == null) {
        return 'Matching task not found: $title';
      }

      // Voice/speech recognition can mishear or match the wrong task, and a
      // delete is irreversible — always confirm before removing anything.
      final confirmed = await _confirmVoiceDeletion(toDelete);
      if (confirmed != true) {
        return '❎ Deletion cancelled: ${toDelete.title}';
      }

      final notifId =
          toDelete.notificationId ??
          toDelete.createdAt.millisecondsSinceEpoch ~/ 1000;
      await NotificationService().cancelNotification(notifId);
      await toDelete.delete();
      _loadReminders();
      return '🗑️ Deleted: ${toDelete.title}';
    } else if (type == 'complete') {
      final title = (action['title'] ?? '').toString();
      final toComplete = _findReminderByTitle(title, onlyIncomplete: true);
      if (toComplete != null) {
        toComplete.isCompleted = true;
        await toComplete.save();
        final notifId =
            toComplete.notificationId ??
            toComplete.createdAt.millisecondsSinceEpoch ~/ 1000;
        await NotificationService().cancelNotification(notifId);
        _loadReminders();
        return '✅ Marked as completed: ${toComplete.title}';
      }
      return 'Matching pending task not found: $title';
    } else if (type == 'update') {
      final oldTitle = (action['oldTitle'] ?? '').toString();
      final reminder = _findReminderByTitle(oldTitle);
      if (reminder == null) {
        return 'Matching task not found for update: $oldTitle';
      }

      final newTitle = (action['newTitle'] ?? '').toString().trim();
      if (newTitle.isNotEmpty) reminder.title = newTitle;
      final newType = (action['type'] ?? '').toString();
      if (newType.isNotEmpty) {
        reminder.type = _safeOption(newType, [
          'Task',
          'Event',
        ], fallback: reminder.type);
      }
      final newDate = DateTime.tryParse((action['date'] ?? '').toString());
      if (newDate != null) reminder.date = newDate;
      final newTime = (action['time'] ?? '').toString();
      if (newTime.isNotEmpty) reminder.time = newTime;
      final isEvent = reminder.type == 'Event';
      final newPriority = (action['priority'] ?? '').toString();
      if (!isEvent && newPriority.isNotEmpty) {
        reminder.priority = _safeOption(newPriority, [
          'Low',
          'Medium',
          'High',
        ], fallback: reminder.priority);
        reminder.isImportant = reminder.priority == 'High';
      }
      final newRepeat = (action['repeat'] ?? '').toString();
      if (!isEvent && newRepeat.isNotEmpty) {
        reminder.repeat = _safeOption(newRepeat, [
          'None',
          'Daily',
          'Weekly',
          'Monthly',
          'Custom',
        ], fallback: reminder.repeat);
      }
      final newRemindMe = (action['remindMe'] ?? '').toString();
      if (newRemindMe.isNotEmpty) {
        reminder.remindMe = _safeOption(newRemindMe, [
          'None',
          'Before 5 min',
          'Before 10 min',
          'Before 15 min',
          'Before 30 min',
          'Before 1 hour',
          'Custom',
        ], fallback: reminder.remindMe);
      }
      if (action.containsKey('customRemindTime')) {
        reminder.customRemindTime = action['customRemindTime'].toString();
      }
      final notes = (action['notes'] ?? '').toString();
      if (notes.isNotEmpty) reminder.notes = notes;

      if (isEvent) {
        reminder.repeat = 'None';
        reminder.priority = 'None';
        reminder.isImportant = false;
      }

      await reminder.save();
      final notifId =
          reminder.notificationId ??
          reminder.createdAt.millisecondsSinceEpoch ~/ 1000;
      await NotificationService().cancelNotification(notifId);
      await NotificationService().scheduleNotification(reminder);
      _loadReminders();
      return '✅ Updated: ${reminder.title}';
    }

    return 'Voice action could not be handled.';
  }

  Future<bool?> _confirmVoiceDeletion(Reminder reminder) {
    return Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Delete task?',
          style: TextStyle(
            color: AppColors.darkText,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Do you want to delete "${reminder.title}"? This can\'t be undone.',
          style: TextStyle(color: AppColors.softText),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.softText),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }

  Reminder? _findReminderByTitle(String title, {bool onlyIncomplete = false}) {
    final query = title.trim().toLowerCase();
    if (query.isEmpty) return null;

    final candidates = _reminderBox.values
        .where((r) => !(onlyIncomplete && r.isCompleted))
        .toList();

    // 1. Exact title match — highest confidence.
    final exact = candidates.firstWhereOrNull(
      (r) => r.title.toLowerCase() == query,
    );
    if (exact != null) return exact;

    // 2. Title starts with the query — e.g. "call" -> "Call dentist".
    final prefix = candidates.firstWhereOrNull(
      (r) => r.title.toLowerCase().startsWith(query),
    );
    if (prefix != null) return prefix;

    // 3. Fuzzy contains — only when the query is specific enough (>= 4 chars)
    //    to avoid a single short word hijacking the wrong task. The reverse
    //    (query contains title) is also guarded so trivial titles like "a"
    //    can't match an unrelated command.
    if (query.length >= 4) {
      return candidates.firstWhereOrNull((r) {
        final t = r.title.toLowerCase();
        return t.contains(query) || (t.length >= 4 && query.contains(t));
      });
    }

    return null;
  }

  String _safeOption(
    dynamic value,
    List<String> allowed, {
    required String fallback,
  }) {
    final raw = (value ?? '').toString().trim();
    if (raw.isEmpty) return fallback;

    return allowed.firstWhere(
      (option) => option.toLowerCase() == raw.toLowerCase(),
      orElse: () => fallback,
    );
  }

  void openAiWithRecommendation() {
    selectedIndex.value = 3;
    // Delay to let AiChatViewModel initialize if needed
    Future.delayed(const Duration(milliseconds: 300), () {
      try {
        final chatController = Get.find<AiChatViewModel>();
        chatController.sendMessage(
          "I saw your tip: '${aiRecommendationTitle.value}'. ${aiRecommendationDetail.value}. Can you explain this to me?",
        );
      } catch (e) {
        debugPrint("Could not find AiChatViewModel: $e");
      }
    });
  }

  Future<void> fetchAiRecommendation() async {
    isRecommendationLoading.value = true;
    try {
      final rec = await AiService().getRecommendation();
      aiRecommendationTitle.value = rec['title'] ?? 'Stay Focused';
      aiRecommendationDetail.value =
          rec['detail'] ?? 'Keep moving forward with your tasks.';
    } catch (e) {
      debugPrint('Recommendation error: $e');
    } finally {
      isRecommendationLoading.value = false;
    }
  }

  Future<void> refreshHomeData() async {
    _loadReminders();
    _loadFocusStats();
    _loadFocusHistory();
    await fetchAiRecommendation();
  }

  void _loadFocusStats() {
    final settingsBox = Hive.box('settings');
    final String lastDate = settingsBox.get('lastFocusDate', defaultValue: '');
    final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (lastDate == todayDate) {
      totalFocusMinutesToday.value = settingsBox.get(
        'focusMinutesToday',
        defaultValue: 0,
      );
    } else {
      totalFocusMinutesToday.value = 0;
      settingsBox.put('lastFocusDate', todayDate);
      settingsBox.put('focusMinutesToday', 0);
    }
  }

  void _loadFocusHistory() {
    final box = Hive.box<FocusSession>('focus_history');
    focusHistory.value = box.values.toList().reversed.toList();
  }

  void selectFocusTask(Reminder? task) {
    focusTask.value = task;
    if (task != null) {
      showTaskError.value = false;
    }
  }

  void _syncDeepWorkFromStorage() {
    final settingsBox = Hive.box('settings');
    final String? endTimeStr = settingsBox.get('deepWorkEndTime');
    if (endTimeStr == null) return;

    final endTime = DateTime.tryParse(endTimeStr);
    if (endTime == null) {
      // Corrupted value — clear it instead of crashing.
      settingsBox.delete('deepWorkEndTime');
      settingsBox.delete('deepWorkStartTime');
      return;
    }

    final now = DateTime.now();
    if (endTime.isAfter(now)) {
      isDeepWorkMode.value = true;

      // Recover the original total duration so the progress ring and
      // notification never divide by zero after a cold/warm resume.
      final startStr = settingsBox.get('deepWorkStartTime')?.toString();
      final startTime = startStr == null ? null : DateTime.tryParse(startStr);
      if (startTime != null) {
        startSeconds.value = endTime.difference(startTime).inSeconds;
      } else if (startSeconds.value == 0) {
        startSeconds.value = endTime.difference(now).inSeconds;
      }

      remainingSeconds.value = endTime.difference(now).inSeconds;
      _startTimer();
    } else {
      stopDeepWork();
    }
  }

  void _loadReminders() {
    final allReminders = _reminderBox.values.toList();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Load and sort today's reminders
    final todayList = allReminders.where((r) {
      final rDate = DateTime(r.date.year, r.date.month, r.date.day);
      return rDate.isAtSameMomentAs(today);
    }).toList();

    todayList.sort((a, b) => _compareTime(a, b));
    todayReminders.assignAll(todayList);

    // Load and sort upcoming reminders
    final upcomingList = allReminders.where((r) {
      final rDate = DateTime(r.date.year, r.date.month, r.date.day);
      return rDate.isAfter(today);
    }).toList();

    upcomingList.sort((a, b) {
      int dateComp = a.date.compareTo(b.date);
      if (dateComp != 0) return dateComp;
      return _compareTime(a, b);
    });
    upcomingReminders.assignAll(upcomingList);

    if (todayReminders.isNotEmpty) {
      final completedCount = todayReminders.where((r) => r.isCompleted).length;
      completionPercentage.value = completedCount / todayReminders.length;

      // Auto-trigger badge if there's a missed task we haven't "seen" yet
      if (todayReminders.any((r) => isMissed(r) && !r.isCompleted)) {
        hasUnreadNotifications.value = true;
      }
    } else {
      completionPercentage.value = 0.0;
    }
  }

  void clearNotificationBadge() {
    hasUnreadNotifications.value = false;
  }

  int _compareTime(Reminder a, Reminder b) {
    final aTime = _safeParseTime(a.time);
    final bTime = _safeParseTime(b.time);
    return (aTime.hour * 60 + aTime.minute).compareTo(
      bTime.hour * 60 + bTime.minute,
    );
  }

  int get focusIndex {
    final now = DateTime.now();
    return todayReminders.indexWhere((r) {
      if (r.isCompleted) return false;
      final rTime = _safeParseTime(r.time);
      final rFullDate = DateTime(
        r.date.year,
        r.date.month,
        r.date.day,
        rTime.hour,
        rTime.minute,
      );
      // Focus on the first incomplete task that is in the future
      // or exactly right now. Shifting focus as soon as the time passes.
      return rFullDate.isAfter(now);
    });
  }

  // Safe Time Parser to avoid FormatException
  DateTime _safeParseTime(String timeStr) {
    try {
      // Normalize spaces (handle non-breaking spaces like \u202F)
      final normalizedTime = timeStr
          .replaceAll('\u202F', ' ')
          .replaceAll('\u00A0', ' ')
          .trim();

      // Try multiple common formats
      List<String> formats = ["h:mm a", "hh:mm a", "H:mm", "HH:mm", "h:mma"];
      for (var format in formats) {
        try {
          return DateFormat(format).parse(normalizedTime);
        } catch (_) {}
      }

      // Fallback to current time if all fail
      return DateTime.now();
    } catch (e) {
      return DateTime.now();
    }
  }

  // --- Quick Actions ---

  Future<void> markAsDone(Reminder reminder) async {
    HapticFeedback.mediumImpact();

    if (reminder.repeat != 'None') {
      // Create a history record for today
      final completedLog = Reminder(
        title: reminder.title,
        type: reminder.type,
        date: reminder.date,
        time: reminder.time,
        repeat: 'None', // History record doesn't repeat
        priority: reminder.priority,
        notes: reminder.notes,
        createdAt: DateTime.now(),
        customDays: reminder.customDays,
        remindMe: reminder.remindMe,
        customRemindTime: reminder.customRemindTime,
        isCompleted: true,
        isImportant: reminder.isImportant,
        notificationId: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
      await _reminderBox.add(completedLog);

      // Advance the current reminder to the next occurrence
      DateTime nextDate = _calculateNextDate(
        reminder.date,
        reminder.repeat,
        reminder.customDays,
      );
      reminder.date = nextDate;
      // Keep isCompleted = false for the next occurrence!
      await reminder.save();
    } else {
      reminder.isCompleted = true;
      reminder.isSnoozed = false; // Reset snooze on completion
      await reminder.save();
      // Cancel the OS notification since it's done
      final int id =
          reminder.notificationId ??
          reminder.createdAt.millisecondsSinceEpoch ~/ 1000;
      NotificationService().cancelNotification(id);
    }

    _loadReminders();
  }

  Future<void> markAsIncomplete(Reminder reminder) async {
    HapticFeedback.mediumImpact();
    reminder.isCompleted = false;
    reminder.isSnoozed = false; // Reset snooze if marking incomplete
    await reminder.save();

    // Re-schedule notification if it's in the future
    final rTime = _safeParseTime(reminder.time);
    final reminderFullDate = DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
      rTime.hour,
      rTime.minute,
    );

    if (reminderFullDate.isAfter(DateTime.now())) {
      await NotificationService().scheduleNotification(reminder);
    }

    _loadReminders();
  }

  DateTime _calculateNextDate(
    DateTime currentDate,
    String repeat,
    List<String> customDays,
  ) {
    switch (repeat) {
      case 'Daily':
        return currentDate.add(const Duration(days: 1));
      case 'Weekly':
        return currentDate.add(const Duration(days: 7));
      case 'Monthly':
        return DateTime(
          currentDate.year,
          currentDate.month + 1,
          currentDate.day,
        );
      case 'Custom':
        if (customDays.isNotEmpty) {
          DateTime next = currentDate.add(const Duration(days: 1));
          for (int i = 0; i < 7; i++) {
            if (customDays.contains(_getWeekdayStr(next.weekday))) return next;
            next = next.add(const Duration(days: 1));
          }
        }
        return currentDate.add(const Duration(days: 1));
      default:
        return currentDate;
    }
  }

  String _getWeekdayStr(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  Future<void> deleteReminder(Reminder reminder) async {
    HapticFeedback.heavyImpact();
    await reminder.delete();
    _loadReminders();
  }

  Future<void> snoozeReminder(Reminder reminder, int minutes) async {
    HapticFeedback.lightImpact();

    DateTime now = DateTime.now();
    DateTime baseTime = _safeParseTime(reminder.time);

    // Create a full DateTime for comparison
    DateTime scheduledFullDate = DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
      baseTime.hour,
      baseTime.minute,
    );

    // If task is already missed, snooze from NOW. Otherwise, snooze from original time.
    DateTime newDateTime = (scheduledFullDate.isBefore(now))
        ? now.add(Duration(minutes: minutes))
        : scheduledFullDate.add(Duration(minutes: minutes));

    reminder.date =
        newDateTime; // Update date as well (in case it moves to next day)
    reminder.time = DateFormat("h:mm a").format(newDateTime);
    reminder.isSnoozed = true; // Mark as snoozed
    await reminder.save();
    _loadReminders();
  }

  Future<void> moveToToday(Reminder reminder, {String? newTime}) async {
    HapticFeedback.mediumImpact();
    final now = DateTime.now();
    reminder.date = DateTime(now.year, now.month, now.day);
    if (newTime != null) {
      reminder.time = newTime;
    }
    reminder.isSnoozed = false; // Reset snooze on move
    await reminder.save();

    // Re-schedule notification
    final int id =
        reminder.notificationId ??
        reminder.createdAt.millisecondsSinceEpoch ~/ 1000;
    await NotificationService().cancelNotification(id);
    await NotificationService().scheduleNotification(reminder);

    _loadReminders();
  }

  void editReminder(Reminder reminder) {
    HapticFeedback.lightImpact();

    DateTime timeDateTime = _safeParseTime(reminder.time);
    TimeOfDay timeOfDay = TimeOfDay(
      hour: timeDateTime.hour,
      minute: timeDateTime.minute,
    );

    Get.to(
      () => AddReminderView(),
      binding: ReminderBinding(),
      arguments: {
        'reminder': reminder,
        'title': reminder.title,
        'date': reminder.date,
        'time': timeOfDay,
        'isEdit': true,
      },
    );
  }

  // --- Helpers ---

  bool isMissed(Reminder reminder) {
    if (reminder.isCompleted) return false;

    final now = DateTime.now();
    DateTime rTime = _safeParseTime(reminder.time);

    final reminderFullDate = DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
      rTime.hour,
      rTime.minute,
    );
    return reminderFullDate.isBefore(now);
  }

  bool isActiveSlot(Reminder reminder) {
    final now = DateTime.now();
    DateTime rTime = _safeParseTime(reminder.time);

    final reminderFullDate = DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
      rTime.hour,
      rTime.minute,
    );

    final diff = reminderFullDate.difference(now).inMinutes;
    return diff >= -15 && diff <= 45; // Increased range for "Active"
  }

  // --- Existing Logic ---

  void toggleDeepWork(bool value) {
    if (value) {
      if (focusTask.value == null) {
        showTaskError.value = true;
        return;
      }
      showTaskError.value = false;
      startDeepWork();
    } else {
      stopDeepWork();
    }
  }

  void startDeepWork() {
    isDeepWorkMode.value = true;
    remainingSeconds.value = deepWorkDuration.value * 60;
    startSeconds.value = remainingSeconds.value;

    // Pick a random quote
    currentFocusQuote.value =
        focusQuotes[DateTime.now().second % focusQuotes.length];

    final startTime = DateTime.now();
    final endTime = startTime.add(Duration(minutes: deepWorkDuration.value));
    final settingsBox = Hive.box('settings');
    settingsBox.put('deepWorkStartTime', startTime.toIso8601String());
    settingsBox.put('deepWorkEndTime', endTime.toIso8601String());

    NotificationService().pauseNormalNotifications();

    _startTimer();
  }

  void _startTimer() {
    _deepWorkTimer?.cancel();
    _deepWorkTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;

        // Throttle the ongoing notification update (every 5s, plus the final
        // few seconds) instead of hammering the platform channel every second.
        if (remainingSeconds.value % 5 == 0 || remainingSeconds.value <= 5) {
          NotificationService().updateDeepWorkNotification(
            remainingSeconds: remainingSeconds.value,
            totalSeconds: startSeconds.value,
          );
        }
      } else {
        final finishedTask = focusTask.value;
        final duration = deepWorkDuration.value;

        stopDeepWork();

        // Auto mark as completed
        if (finishedTask != null) {
          markAsDone(finishedTask);
        }

        // Haptic feedback for completion
        HapticFeedback.vibrate();

        // Show success dialog
        DeepWorkSuccessDialog.show(
          minutes: duration,
          task: finishedTask,
          controller: this,
        );
      }
    });
  }

  void stopDeepWork() {
    // Calculate elapsed minutes before stopping
    if (isDeepWorkMode.value) {
      int elapsedSeconds = startSeconds.value - remainingSeconds.value;
      if (elapsedSeconds > 30) {
        // Only count if more than 30s
        int elapsedMinutes = elapsedSeconds ~/ 60;
        if (elapsedMinutes == 0 && elapsedSeconds > 0) elapsedMinutes = 1;

        totalFocusMinutesToday.value += elapsedMinutes;
        final settingsBox = Hive.box('settings');
        settingsBox.put('focusMinutesToday', totalFocusMinutesToday.value);

        // Save to history
        final session = FocusSession(
          taskTitle: focusTask.value?.title ?? "General Focus",
          startTime: DateTime.now().subtract(Duration(seconds: elapsedSeconds)),
          durationMinutes: elapsedMinutes,
          isCompleted: remainingSeconds.value == 0,
        );
        Hive.box<FocusSession>('focus_history').add(session);
        _loadFocusHistory();
      }
    }

    isDeepWorkMode.value = false;
    remainingSeconds.value = 0;
    startSeconds.value = 0;
    focusTask.value = null;
    deepWorkDuration.value = 25; // Reset so 'Custom' button clears its label
    _deepWorkTimer?.cancel();
    _deepWorkTimer = null;

    final settingsBox = Hive.box('settings');
    settingsBox.delete('deepWorkEndTime');
    settingsBox.delete('deepWorkStartTime');

    NotificationService().resumeNormalNotifications();
    NotificationService().cancelDeepWorkNotification();
  }

  String get formattedRemainingTime {
    int minutes = remainingSeconds.value ~/ 60;
    int seconds = remainingSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _deepWorkTimer?.cancel();
    _timelineRefreshTimer?.cancel();
    homeBannerAd?.dispose();
    super.onClose();
  }
}
