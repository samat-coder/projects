import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/view_model/ai_chat_view_model.dart';

class PlannerViewModel extends GetxController {
  final RxString selectedFilter = 'All'.obs;
  final RxBool isCalendarView = false.obs;
  final Rx<DateTime> focusedDay = DateTime.now().obs;
  final Rx<DateTime> selectedDay = DateTime.now().obs;

  // Search State
  final RxBool isSearchActive = false.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final RxBool isOptimizing = false.obs;

  final RxList<Reminder> todayReminders = <Reminder>[].obs;
  final RxList<Reminder> tomorrowReminders = <Reminder>[].obs;
  final RxList<Reminder> upcomingReminders = <Reminder>[].obs;
  final RxList<Reminder> calendarDayReminders = <Reminder>[].obs;

  // Set of dates that have at least one reminder (formatted as yyyy-MM-dd)
  // Set of dates that have at least one reminder (formatted as yyyy-MM-dd)
  final RxSet<String> datesWithReminders = <String>{}.obs;

  // Selection State
  final RxBool isSelectionMode = false.obs;
  final RxList<Reminder> selectedReminders = <Reminder>[].obs;

  late Box<Reminder> _reminderBox;

  @override
  void onInit() {
    super.onInit();
    _reminderBox = Hive.box<Reminder>('reminders');
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReminders();
    });

    _reminderBox.listenable().addListener(_loadReminders);

    ever(selectedFilter, (_) => _loadReminders());
    ever(searchQuery, (_) => _loadReminders());
    ever(selectedDay, (_) => _loadCalendarDayReminders());
  }

  void _loadReminders() {
    final all = _reminderBox.values.toList();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    // Update the set of dates with reminders
    datesWithReminders.assignAll(
      all.map((r) => DateFormat('yyyy-MM-dd').format(r.date)).toSet(),
    );

    // Apply Filters (Type + Search)
    List<Reminder> filtered = all;

    // 1. Filter by Type
    if (selectedFilter.value == 'Tasks') {
      filtered = filtered.where((r) => r.type == 'Task').toList();
    } else if (selectedFilter.value == 'Events') {
      filtered = filtered.where((r) => r.type == 'Event').toList();
    }

    // 2. Filter by Search Query
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered
          .where(
            (r) =>
                r.title.toLowerCase().contains(
                  searchQuery.value.toLowerCase(),
                ) ||
                r.notes.toLowerCase().contains(searchQuery.value.toLowerCase()),
          )
          .toList();
    }

    todayReminders.assignAll(
      filtered.where((r) => _isSameDay(r.date, today)).toList()
        ..sort((a, b) => a.time.compareTo(b.time)),
    );

    tomorrowReminders.assignAll(
      filtered.where((r) => _isSameDay(r.date, tomorrow)).toList()
        ..sort((a, b) => a.time.compareTo(b.time)),
    );

    upcomingReminders.assignAll(
      filtered.where((r) => r.date.isAfter(tomorrow)).toList()
        ..sort((a, b) => a.date.compareTo(b.date)),
    );

    _loadCalendarDayReminders();
  }

  void _loadCalendarDayReminders() {
    final all = _reminderBox.values.toList();
    List<Reminder> filtered = all;

    // Apply search filter to calendar list too
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered
          .where(
            (r) =>
                r.title.toLowerCase().contains(searchQuery.value.toLowerCase()),
          )
          .toList();
    }

    calendarDayReminders.assignAll(
      filtered.where((r) => _isSameDay(r.date, selectedDay.value)).toList()
        ..sort((a, b) => a.time.compareTo(b.time)),
    );
  }

  bool hasReminderOn(DateTime date) {
    return datesWithReminders.contains(DateFormat('yyyy-MM-dd').format(date));
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  void toggleSearch() {
    isSearchActive.value = !isSearchActive.value;
    if (!isSearchActive.value) {
      searchQuery.value = '';
      searchController.clear();
    }
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void toggleView() {
    isCalendarView.value = !isCalendarView.value;
  }

  void selectDay(DateTime day) {
    selectedDay.value = day;
  }

  void jumpToToday() {
    final today = DateTime.now();
    focusedDay.value = DateTime(today.year, today.month);
    selectedDay.value = today;
  }

  Future<void> optimizeSchedule() async {
    isOptimizing.value = true;

    // Switch to AI tab
    final homeController = Get.find<HomeViewModel>();
    homeController.selectedIndex.value = 3;

    // Send optimization prompt
    Future.delayed(const Duration(milliseconds: 400), () {
      try {
        final chatController = Get.find<AiChatViewModel>();
        chatController.sendMessage(
          "Mera aaj ka aur aane wale dino ka schedule analyze karo aur optimize karne ke liye suggestions do. Batayon konsa task kab karna best rahega.",
        );
      } catch (e) {
        debugPrint("Optimization error: $e");
      } finally {
        isOptimizing.value = false;
      }
    });
  }

  void toggleSelectionMode(bool value) {
    isSelectionMode.value = value;
    if (!value) {
      selectedReminders.clear();
    }
  }

  void toggleReminderSelection(Reminder r) {
    if (selectedReminders.contains(r)) {
      selectedReminders.remove(r);
      if (selectedReminders.isEmpty) {
        isSelectionMode.value = false;
      }
    } else {
      selectedReminders.add(r);
      isSelectionMode.value = true;
    }
  }

  bool isReminderSelected(Reminder r) {
    return selectedReminders.contains(r);
  }

  Future<void> deleteSelected() async {
    if (selectedReminders.isEmpty) return;

    for (var r in selectedReminders) {
      await r.delete();
    }
    
    Get.snackbar(
      "Deleted",
      "${selectedReminders.length} items removed successfully",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
      colorText: Colors.redAccent,
    );
    
    toggleSelectionMode(false);
  }

  Future<void> completeSelected() async {
    if (selectedReminders.isEmpty) return;

    for (var r in selectedReminders) {
      r.isCompleted = true;
      await r.save();
    }

    Get.snackbar(
      "Completed",
      "${selectedReminders.length} items marked as done",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withValues(alpha: 0.1),
      colorText: Colors.green,
    );
    
    toggleSelectionMode(false);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
