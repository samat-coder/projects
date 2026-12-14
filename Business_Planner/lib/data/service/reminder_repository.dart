import 'package:hive/hive.dart';

import 'hive_boxes.dart';
import '../model/reminder_category.dart';
import '../model/reminder_model.dart';

/// Handles all local reminder persistence in Hive.
class ReminderRepository {
  Box<ReminderModel> get _remindersBox => Hive.box<ReminderModel>(HiveBoxes.reminders);
  Box<dynamic> get _settingsBox => Hive.box<dynamic>(HiveBoxes.reminderSettings);

  static const String _masterEnabledKey = 'master_enabled';
  static const String _lastSyncBusinessKey = 'last_sync_business_key';

  /// Returns all saved reminders sorted by time and creation date.
  List<ReminderModel> getAllReminders() {
    final List<ReminderModel> reminders = _remindersBox.values.toList();
    reminders.sort((ReminderModel a, ReminderModel b) {
      final int timeCompare = (a.hour * 60 + a.minute).compareTo(
        b.hour * 60 + b.minute,
      );
      if (timeCompare != 0) {
        return timeCompare;
      }
      return a.createdAt.compareTo(b.createdAt);
    });
    return reminders;
  }

  /// Returns reminders for a specific category only.
  List<ReminderModel> getRemindersByCategory(ReminderCategory category) {
    return getAllReminders()
        .where((ReminderModel reminder) => reminder.category == category)
        .toList();
  }

  /// Saves or updates one reminder record.
  Future<void> saveReminder(ReminderModel reminder) async {
    await _remindersBox.put(reminder.id, reminder);
  }

  /// Saves multiple reminders in one write operation.
  Future<void> saveReminders(List<ReminderModel> reminders) async {
    final Map<String, ReminderModel> mapped = <String, ReminderModel>{
      for (final ReminderModel reminder in reminders) reminder.id: reminder,
    };
    await _remindersBox.putAll(mapped);
  }

  /// Deletes a reminder from local storage.
  Future<void> deleteReminder(String id) async {
    await _remindersBox.delete(id);
  }

  /// Deletes AI/system reminders for the same business to prevent duplication.
  Future<void> deleteGeneratedRemindersForBusiness(String businessType) async {
    final String normalizedBusiness = businessType.trim().toLowerCase();
    final Iterable<String> keysToDelete = _remindersBox.values
        .where(
          (ReminderModel reminder) =>
              reminder.businessType?.trim().toLowerCase() == normalizedBusiness &&
              reminder.source != 'manual',
        )
        .map((ReminderModel reminder) => reminder.id);
    await _remindersBox.deleteAll(keysToDelete);
  }

  /// Returns the saved master toggle state for the full reminder feature.
  bool isMasterEnabled() {
    return _settingsBox.get(_masterEnabledKey, defaultValue: true) as bool;
  }

  /// Persists the master toggle state.
  Future<void> setMasterEnabled(bool value) async {
    await _settingsBox.put(_masterEnabledKey, value);
  }

  /// Returns the last business key used for generated reminders.
  String getLastSyncedBusinessKey() {
    return (_settingsBox.get(_lastSyncBusinessKey, defaultValue: '') as String?) ?? '';
  }

  /// Persists the business key used for the latest reminder generation cycle.
  Future<void> setLastSyncedBusinessKey(String value) async {
    await _settingsBox.put(_lastSyncBusinessKey, value);
  }
}
