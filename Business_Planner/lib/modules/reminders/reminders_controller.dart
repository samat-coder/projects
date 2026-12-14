import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/model/reminder_category.dart';
import '../../data/model/reminder_model.dart';
import '../../data/model/reminder_repeat_type.dart';
import '../../data/service/reminder_service.dart';

/// Powers the reminder screen with reactive reminder groups and edit actions.
class ReminderController extends GetxController {
  final ReminderService _service = ReminderService.instance;

  final RxBool isEnabled = true.obs;
  final RxBool isLoading = false.obs;
  final RxList<ReminderModel> reminders = <ReminderModel>[].obs;
  final RxMap<String, bool> expandedReminders = <String, bool>{}.obs;

  /// Loads saved reminders and the master reminder toggle state.
  @override
  void onInit() {
    super.onInit();
    loadReminders();
  }

  /// Loads the latest local reminder state from Hive.
  Future<void> loadReminders() async {
    try {
      isLoading.value = true;
      isEnabled.value = _service.isMasterEnabled;
      
      await _service.cleanUpDuplicates();
      
      reminders.assignAll(_service.getAllReminders());
    } catch (_) {
      reminders.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Toggles the full reminder feature and refreshes the current list.
  Future<void> toggleMaster(bool value) async {
    try {
      isEnabled.value = value;
      await _service.setMasterEnabled(value);
      await loadReminders();
    } catch (_) {}
  }

  /// Returns reminders for one category in time order.
  List<ReminderModel> remindersFor(ReminderCategory category) {
    return reminders
        .where((ReminderModel reminder) => reminder.category == category)
        .toList();
  }

  /// Creates a new reminder inside the selected category.
  Future<void> createReminder({
    required ReminderCategory category,
    required String title,
    required String description,
    required TimeOfDay time,
    DateTime? dueDate,
  }) async {
    try {
      await _service.createManualReminder(
        category: category,
        title: title,
        description: description,
        time: time,
        dueDate: dueDate,
      );
      await loadReminders();
    } catch (_) {}
  }

  /// Saves edits to an existing reminder and refreshes the UI.
  Future<void> updateReminder({
    required ReminderModel reminder,
    required String title,
    required String description,
    required TimeOfDay time,
    DateTime? dueDate,
  }) async {
    try {
      await _service.saveReminder(
        reminder.copyWith(
          title: title,
          description: description,
          hour: time.hour,
          minute: time.minute,
          dueDate: dueDate,
          repeatType: ReminderRepeatType.once,
        ),
      );
      await loadReminders();
    } catch (_) {}
  }

  /// Enables or disables one reminder without deleting it.
  Future<void> toggleReminder(ReminderModel reminder, bool value) async {
    try {
      await _service.toggleReminder(reminder, value);
      await loadReminders();
    } catch (_) {}
  }

  /// Deletes a reminder from both Hive and the scheduled queue.
  Future<void> deleteReminder(ReminderModel reminder) async {
    try {
      await _service.deleteReminder(reminder);
      await loadReminders();
    } catch (_) {}
  }
}
