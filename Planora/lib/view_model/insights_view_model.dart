import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/model/focus_session_model.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/view_model/ai_chat_view_model.dart';
import 'package:smart_assistent/services/ai_service.dart';

enum RescheduleStrategy { today, tomorrow, smartSpread }

class InsightsViewModel extends GetxController {
  final _reminderBox = Hive.box<Reminder>('reminders');

  var productivityScore = 0.0.obs;
  var completedCount = 0.obs;
  var missedCount = 0.obs;
  var pendingCount = 0.obs;
  var streakCount = 0.obs;
  var bestStreak = 0.obs;
  var lastMissedDay = "None".obs;
  var weeklyActivity = <double>[0, 0, 0, 0, 0, 0, 0].obs;
  var aiInsight = "Analyzing your productivity...".obs;
  var totalFocusMinutes = 0.obs;
  var averageFocusMinutes = 0.0.obs;
  var longestFocusMinutes = 0.obs;
  var isAiLoading = false.obs;

  final RxList<Reminder> completedTasks = <Reminder>[].obs;
  final RxList<Reminder> missedTasks = <Reminder>[].obs;
  final RxList<Reminder> pendingTasks = <Reminder>[].obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateStats();
      fetchAiInsight();
    });
    _reminderBox.listenable().addListener(_calculateStats);
  }

  void openAiWithInsight() {
    // Switch to AI tab
    final homeController = Get.find<HomeViewModel>();
    homeController.selectedIndex.value = 3;

    // Send insight prompt
    Future.delayed(const Duration(milliseconds: 400), () {
      try {
        final chatController = Get.find<AiChatViewModel>();
        chatController.sendMessage(
          "Mera productivity insight ye hai: '${aiInsight.value}'. Isko improve karne ke liye mujhe kya karna chahiye? Detail me bataiye.",
        );
      } catch (e) {
        debugPrint("Insight chat error: $e");
      }
    });
  }

  Future<void> fetchAiInsight({bool forceRefresh = false}) async {
    final settingsBox = Hive.box('settings');
    final now = DateTime.now();

    // 1. Get cached data
    final String? cachedInsight = settingsBox.get('lastAiInsightContent');
    final String? lastTimeStr = settingsBox.get('lastAiInsightTime');
    final int lastCompletedCount = settingsBox.get(
      'completedCountAtLastInsight',
      defaultValue: 0,
    );

    DateTime? lastTime = lastTimeStr != null
        ? DateTime.parse(lastTimeStr)
        : null;

    // 2. Determine if we need to refresh
    bool shouldRefresh = forceRefresh || lastTime == null;

    if (!shouldRefresh) {
      final hoursPassed = now.difference(lastTime).inHours;
      final tasksDoneSinceLast = completedCount.value - lastCompletedCount;

      // Refresh if > 12 hours OR > 5 tasks completed
      if (hoursPassed >= 12 || tasksDoneSinceLast >= 5) {
        shouldRefresh = true;
      }
    }

    if (!shouldRefresh && cachedInsight != null) {
      aiInsight.value = cachedInsight;
      return;
    }

    // 3. Fetch from AI
    isAiLoading.value = true;
    try {
      final newInsight = await AiService().getProductivityInsight();
      aiInsight.value = newInsight;

      // 4. Update cache
      await settingsBox.put('lastAiInsightContent', newInsight);
      await settingsBox.put('lastAiInsightTime', now.toIso8601String());
      await settingsBox.put(
        'completedCountAtLastInsight',
        completedCount.value,
      );
    } catch (e) {
      debugPrint("Insight error: $e");
      if (cachedInsight != null) aiInsight.value = cachedInsight;
    } finally {
      isAiLoading.value = false;
    }
  }

  void _calculateStats() {
    final allReminders = _reminderBox.values.toList();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<Reminder> completedList = [];
    List<Reminder> missedList = [];
    List<Reminder> pendingList = [];

    List<double> activity = [0, 0, 0, 0, 0, 0, 0];
    DateTime firstDayOfWeek = today.subtract(Duration(days: today.weekday - 1));
    DateTime lastDayOfWeek = firstDayOfWeek.add(const Duration(days: 6));

    DateTime? lastMissed;

    for (var r in allReminders) {
      if (r.isCompleted) {
        completedList.add(r);
        if (r.date.isAfter(
              firstDayOfWeek.subtract(const Duration(seconds: 1)),
            ) &&
            r.date.isBefore(lastDayOfWeek.add(const Duration(days: 1)))) {
          int weekdayIndex = r.date.weekday - 1;
          activity[weekdayIndex]++;
        }
      } else {
        final rFullDate = _getReminderDateTime(r);
        if (rFullDate == null) {
          pendingList.add(r);
          continue;
        }

        if (rFullDate.isBefore(now)) {
          missedList.add(r);
          if (lastMissed == null || rFullDate.isAfter(lastMissed)) {
            lastMissed = rFullDate;
          }
        } else {
          pendingList.add(r);
        }
      }
    }

    completedTasks.assignAll(completedList);
    missedTasks.assignAll(missedList);
    pendingTasks.assignAll(pendingList);

    completedCount.value = completedList.length;
    missedCount.value = missedList.length;
    pendingCount.value = pendingList.length;
    weeklyActivity.assignAll(activity);

    lastMissedDay.value = lastMissed != null
        ? DateFormat('MMM dd').format(lastMissed)
        : "None";

    if (allReminders.isNotEmpty) {
      productivityScore.value =
          (completedList.length / allReminders.length) * 100;
    } else {
      productivityScore.value = 0;
    }

    _calculateStreak(allReminders);
    _calculateFocusTime();
  }

  void _calculateFocusTime() {
    final focusBox = Hive.box<FocusSession>('focus_history');
    int total = 0;
    int maxDur = 0;
    for (var session in focusBox.values) {
      total += session.durationMinutes;
      if (session.durationMinutes > maxDur) maxDur = session.durationMinutes;
    }
    totalFocusMinutes.value = total;
    longestFocusMinutes.value = maxDur;
    averageFocusMinutes.value = focusBox.isEmpty ? 0 : total / focusBox.length;
  }

  void _calculateStreak(List<Reminder> allReminders) {
    if (allReminders.isEmpty) {
      streakCount.value = 0;
      bestStreak.value = 0;
      return;
    }

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    List<DateTime> completedDates =
        allReminders
            .where((r) => r.isCompleted)
            .map((r) => DateTime(r.date.year, r.date.month, r.date.day))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    if (completedDates.isEmpty) {
      streakCount.value = 0;
      return;
    }

    int currentStreak = 0;
    DateTime checkDate = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    if (!completedDates.any(
      (d) => DateFormat('yyyy-MM-dd').format(d) == todayStr,
    )) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    for (var date in completedDates) {
      if (DateFormat('yyyy-MM-dd').format(date) ==
          DateFormat('yyyy-MM-dd').format(checkDate)) {
        currentStreak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(checkDate)) {
        break;
      }
    }
    streakCount.value = currentStreak;
    if (currentStreak > bestStreak.value) bestStreak.value = currentStreak;
  }

  Map<String, int> get completedPriorityDistribution {
    Map<String, int> dist = {'High': 0, 'Medium': 0, 'Low': 0};
    for (var r in completedTasks) {
      if (r.type == 'Event') continue;
      if (dist.containsKey(r.priority)) {
        dist[r.priority] = (dist[r.priority] ?? 0) + 1;
      }
    }
    return dist;
  }

  List<Reminder> getCompletedTasksByPriority(String priority) {
    return completedTasks
        .where((r) => r.type != 'Event' && r.priority == priority)
        .toList();
  }

  double get averageDailyCompletion {
    if (weeklyActivity.isEmpty) return 0;
    double sum = weeklyActivity.reduce((a, b) => a + b);
    return sum / 7;
  }

  List<Reminder> getCompletedTasksForDay(int dayIndex) {
    // 0 is Monday, 6 is Sunday
    final now = DateTime.now();
    // Find the Monday of this week
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final targetDate = monday.add(Duration(days: dayIndex));

    return completedTasks.where((r) {
      return r.date.year == targetDate.year &&
          r.date.month == targetDate.month &&
          r.date.day == targetDate.day;
    }).toList();
  }

  DateTime? _getReminderDateTime(Reminder reminder) {
    final parsedTime = _parseTime(reminder.time);
    if (parsedTime == null) return null;

    return DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
      parsedTime.hour,
      parsedTime.minute,
    );
  }

  DateTime? _parseTime(String timeStr) {
    try {
      final normalizedTime = timeStr
          .replaceAll('\u202F', ' ')
          .replaceAll('\u00A0', ' ')
          .trim();

      final formats = ["h:mm a", "hh:mm a", "H:mm", "HH:mm", "h:mma"];
      for (final format in formats) {
        try {
          return DateFormat(format).parse(normalizedTime);
        } catch (_) {}
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
