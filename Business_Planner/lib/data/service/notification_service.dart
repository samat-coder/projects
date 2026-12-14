import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../model/reminder_category.dart';
import '../model/reminder_model.dart';
import '../model/reminder_repeat_type.dart';

/// Owns local notification initialization and scheduling for reminders.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  // FIX 3: Store the resolved location once so _nextScheduledTime always
  // uses the exact same tz.Location that was set during init().
  tz.Location _localLocation = tz.UTC;

  /// Initializes local notification plugins, channels, and timezone data.
  Future<void> init() async {
    try {
      if (_isInitialized) return;

      debugPrint('🔔 [NotificationService] Starting initialization...');

      tz.initializeTimeZones();

      // FIX 3: Resolve and store the location so every method uses the same one.
      try {
        _localLocation = tz.getLocation('Asia/Kolkata');
        debugPrint('🔔 [NotificationService] Timezone set to Asia/Kolkata');
      } catch (_) {
        try {
          _localLocation = tz.local;
          debugPrint('🔔 [NotificationService] Timezone set to local: ${tz.local.name}');
        } catch (_) {
          _localLocation = tz.UTC;
          debugPrint('🔔 [NotificationService] Timezone fallback to UTC');
        }
      }
      tz.setLocalLocation(_localLocation);

      const InitializationSettings settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      );

      await _plugin.initialize(settings);
      debugPrint('🔔 [NotificationService] Plugin settings initialized.');

      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          'bizbot_reminders_v2',
          'BizBot Reminders',
          description: 'Smart business reminders and alerts',
          importance: Importance.max,
        ),
      );
      debugPrint('🔔 [NotificationService] Notification channel created.');

      if (!kIsWeb) {
        final bool? notifGranted =
        await androidPlugin?.requestNotificationsPermission();
        debugPrint('🔔 [NotificationService] Notifications permission: $notifGranted');

        try {
          final bool? exactGranted =
          await androidPlugin?.requestExactAlarmsPermission();
          debugPrint('🔔 [NotificationService] Exact alarms permission: $exactGranted');
        } catch (e) {
          debugPrint('🔔 [NotificationService] Exact alarm permission error: $e');
        }
      }

      _isInitialized = true;
      debugPrint('🔔 [NotificationService] Initialization COMPLETE.');
    } catch (e, s) {
      debugPrint('🔔 [NotificationService] Init error: $e\n$s');
    }
  }

  /// Schedules one reminder using exact local notification timing.
  Future<void> scheduleReminder(ReminderModel reminder) async {
    try {
      debugPrint('🔔 [NotificationService] Scheduling: "${reminder.title}" (ID: ${reminder.id})');
      await init();
      await cancelReminderById(reminder.notificationId);

      // FIX 2: _nextScheduledTime returns null when the due date is in the past
      // for a one-time reminder — bail out instead of scheduling silently late.
      final tz.TZDateTime? scheduledAt = _nextScheduledTime(reminder);
      if (scheduledAt == null) {
        debugPrint('🔔 [NotificationService] Skipped "${reminder.title}": due date is in the past.');
        return;
      }
      debugPrint('🔔 [NotificationService] Next scheduled time: $scheduledAt');

      // FIX 1: Primary attempt uses exactAllowWhileIdle (was incorrectly
      // set to inexactAllowWhileIdle in both branches before).
      try {
        debugPrint('🔔 [NotificationService] Attempting exact schedule...');
        await _plugin.zonedSchedule(
          reminder.notificationId,
          reminder.title,
          reminder.description,
          scheduledAt,
          _notificationDetails(reminder.category),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // ✅ FIXED
          uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
          payload: reminder.id,
          matchDateTimeComponents:
          reminder.repeatType == ReminderRepeatType.daily
              ? DateTimeComponents.time
              : null,
        );
        debugPrint('🔔 [NotificationService] SUCCESS: Exact schedule registered for "${reminder.title}" at $scheduledAt');
      } catch (e) {
        debugPrint('🔔 [NotificationService] Exact alarm failed: $e. Falling back to inexact.');
        await _plugin.zonedSchedule(
          reminder.notificationId,
          reminder.title,
          reminder.description,
          scheduledAt,
          _notificationDetails(reminder.category),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, // ✅ Fallback
          uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
          payload: reminder.id,
          matchDateTimeComponents:
          reminder.repeatType == ReminderRepeatType.daily
              ? DateTimeComponents.time
              : null,
        );
        debugPrint('🔔 [NotificationService] SUCCESS: Inexact fallback registered for "${reminder.title}" at $scheduledAt');
      }
    } catch (e, s) {
      debugPrint('🔔 [NotificationService] Critical schedule error: $e\n$s');
    }
  }

  /// Cancels a scheduled reminder by its notification id.
  Future<void> cancelReminderById(int notificationId) async {
    try {
      debugPrint('🔔 [NotificationService] Canceling notification ID: $notificationId');
      await init();
      await _plugin.cancel(notificationId);
      debugPrint('🔔 [NotificationService] Notification canceled.');
    } catch (e, s) {
      debugPrint('🔔 [NotificationService] Cancel error: $e\n$s');
    }
  }

  /// Shows an immediate local notification for non-reminder alerts.
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      debugPrint('🔔 [NotificationService] Showing instant notification: "$title"');
      await init();
      await _plugin.show(
        id,
        title,
        body,
        _notificationDetails(ReminderCategory.aiSmart),
      );
      debugPrint('🔔 [NotificationService] Instant notification displayed.');
    } catch (e, s) {
      debugPrint('🔔 [NotificationService] Instant notification error: $e\n$s');
    }
  }

  /// Cancels every scheduled local notification managed by the app.
  Future<void> cancelAllNotifications() async {
    try {
      await init();
      await _plugin.cancelAll();
      debugPrint('🔔 [NotificationService] All notifications canceled.');
    } catch (e, s) {
      debugPrint('🔔 [NotificationService] Cancel all error: $e\n$s');
    }
  }

  /// Builds platform notification details with a shared reminder channel.
  NotificationDetails _notificationDetails(ReminderCategory category) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'bizbot_reminders',
        'BizBot Reminders',
        channelDescription: 'Smart business reminders and alerts',
        importance: Importance.max,
        priority: Priority.high,
        color: category.accentColor,
        visibility: NotificationVisibility.public,
        playSound: true,
        enableVibration: true,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// Computes the next valid scheduled time for a reminder.
  ///
  /// Returns null if the reminder is one-time and its due date+time is already
  /// in the past — the caller should skip scheduling in that case.
  tz.TZDateTime? _nextScheduledTime(ReminderModel reminder) {
    // FIX 3: Use _localLocation instead of tz.local so this always matches
    // the timezone that was explicitly set during init().
    final tz.TZDateTime now = tz.TZDateTime.now(_localLocation);

    if (reminder.repeatType == ReminderRepeatType.once &&
        reminder.dueDate != null) {
      final DateTime dueDate = reminder.dueDate!;
      final tz.TZDateTime scheduled = tz.TZDateTime(
        _localLocation,
        dueDate.year,
        dueDate.month,
        dueDate.day,
        reminder.hour,
        reminder.minute,
      );

      // FIX 2: Return null instead of silently adding a day when already past.
      if (!scheduled.isAfter(now)) {
        return null;
      }
      return scheduled;
    }

    // Daily (or no due date): schedule for today's time, or tomorrow if already passed.
    tz.TZDateTime scheduled = tz.TZDateTime(
      _localLocation,
      now.year,
      now.month,
      now.day,
      reminder.hour,
      reminder.minute,
    );

    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }
}