import '../model/reminder_model.dart';
import 'reminder_repository.dart';
import 'notification_service.dart';

/// Coordinates scheduling work so reminders and stored notification ids stay in sync.
class ReminderScheduler {
  ReminderScheduler({
    required NotificationService notificationService,
    required ReminderRepository repository,
  })  : _notificationService = notificationService,
        _repository = repository;

  final NotificationService _notificationService;
  final ReminderRepository _repository;

  /// Schedules or cancels one reminder based on the feature state.
  Future<void> syncReminder({
    required ReminderModel reminder,
    required bool masterEnabled,
  }) async {
    try {
      if (!masterEnabled || !reminder.isEnabled) {
        await _notificationService.cancelReminderById(reminder.notificationId);
        return;
      }

      await _notificationService.scheduleReminder(reminder);
    } catch (_) {}
  }

  /// Restores every enabled reminder after app startup.
  Future<void> restoreAll({required bool masterEnabled}) async {
    try {
      final List<ReminderModel> reminders = _repository.getAllReminders();
      for (final ReminderModel reminder in reminders) {
        await syncReminder(
          reminder: reminder,
          masterEnabled: masterEnabled,
        );
      }
    } catch (_) {}
  }

  /// Removes a reminder from the system notification queue.
  Future<void> removeReminder(ReminderModel reminder) async {
    try {
      await _notificationService.cancelReminderById(reminder.notificationId);
    } catch (_) {}
  }

  /// Cancels every notification when the master toggle is turned off.
  Future<void> cancelAll() async {
    try {
      await _notificationService.cancelAllNotifications();
    } catch (_) {}
  }
}
