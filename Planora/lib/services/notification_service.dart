import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/view/alarm_alert_view.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:smart_assistent/view/home_view.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/model/focus_session_model.dart';

@pragma('vm:entry-point')
void notificationTapBackground(
  NotificationResponse notificationResponse,
) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ReminderAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(FocusSessionAdapter());
  }
  final box = await Hive.openBox<Reminder>('reminders');

  if (notificationResponse.payload != null) {
    final dynamic key =
        int.tryParse(notificationResponse.payload!) ??
        notificationResponse.payload;
    final reminder = box.get(key);
    if (reminder != null) {
      if (notificationResponse.actionId == 'done') {
        if (reminder.repeat != 'None') {
          final completedLog = Reminder(
            title: reminder.title,
            type: reminder.type,
            date: reminder.date,
            time: reminder.time,
            repeat: 'None',
            priority: reminder.priority,
            notes: reminder.notes,
            createdAt: DateTime.now(),
            customDays: reminder.customDays,
            remindMe: reminder.remindMe,
            customRemindTime: reminder.customRemindTime,
            isCompleted: true,
            isImportant: _isHighPriority(reminder),
            notificationId: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          );
          await box.add(completedLog);

          DateTime nextDate = _calculateNextDate(
            reminder.date,
            reminder.repeat,
            reminder.customDays,
          );
          reminder.date = nextDate;
          reminder.isSnoozed = false; // Reset snooze on completion
          await reminder.save();
        } else {
          reminder.isCompleted = true;
          reminder.isSnoozed = false; // Reset snooze on completion
          await reminder.save();
        }
      } else if (notificationResponse.actionId == 'snooze') {
        // Reschedule the original reminder for 10 minutes later
        final snoozeDate = DateTime.now().add(const Duration(minutes: 10));
        reminder.date = DateTime(
          snoozeDate.year,
          snoozeDate.month,
          snoozeDate.day,
        );
        reminder.time = DateFormat('h:mm a').format(snoozeDate);
        reminder.isSnoozed = true; // Mark as snoozed
        await reminder.save();

        final ns = NotificationService();
        await ns.init();
        await ns.scheduleNotification(reminder);
      }
    }
  }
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
      return DateTime(currentDate.year, currentDate.month + 1, currentDate.day);
    case 'Custom':
      if (customDays.isNotEmpty) {
        DateTime next = currentDate.add(const Duration(days: 1));
        for (int i = 0; i < 7; i++) {
          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          String weekdayStr = days[next.weekday - 1];
          if (customDays.contains(weekdayStr)) return next;
          next = next.add(const Duration(days: 1));
        }
      }
      return currentDate.add(const Duration(days: 1));
    default:
      return currentDate;
  }
}

bool _isHighPriority(Reminder reminder) {
  return reminder.priority.trim().toLowerCase() == 'high';
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz_data.initializeTimeZones();
    final dynamic rawTz = await FlutterTimezone.getLocalTimezone();
    final String timeZoneName = rawTz is String ? rawTz : rawTz.toString();
    try {
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // Request permissions for Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    // Request exact alarm permissions for Android 13/14+ to prevent crashes on zonedSchedule
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestExactAlarmsPermission();

    _createNotificationChannels();
    await cleanupStaleReminderChannels();
  }

  // Android 8+ treats sound as a per-channel property that cannot be changed
  // once a channel exists, so a new channel is created for every selected
  // sound (id suffixed with the sound name). Over time that leaves behind a
  // channel for every sound the user ever tried. This reaps the dynamic
  // reminder/alarm channels that don't match the currently selected sound so
  // the system settings only ever show the active one.
  static const List<String> _dynamicChannelPrefixes = <String>[
    'reminders_high_alerts_v4_',
    'reminders_medium_alerts_v4_',
    'reminders_low_v4_',
    'reminders_events_v4_',
    'important_reminders_v4_',
  ];

  Future<void> cleanupStaleReminderChannels() async {
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return;

    final settingsBox = await Hive.openBox('settings');
    final String selectedSound = settingsBox.get(
      'selectedSound',
      defaultValue: 'default',
    );

    try {
      final existing = await androidPlugin.getNotificationChannels();
      if (existing == null) return;

      for (final channel in existing) {
        final id = channel.id;
        final isDynamic = _dynamicChannelPrefixes.any(id.startsWith);
        // Keep the channels that belong to the active sound; delete the rest.
        if (isDynamic && !id.endsWith('_$selectedSound')) {
          await androidPlugin.deleteNotificationChannel(channelId: id);
        }
      }
    } catch (e) {
      debugPrint('Channel cleanup failed: $e');
    }
  }

  void _createNotificationChannels() async {
    const AndroidNotificationChannel normalChannel = AndroidNotificationChannel(
      'normal_reminders_v2',
      'Normal Reminders',
      description: 'Standard notifications for regular tasks',
      importance: Importance.high,
      playSound: true,
    );

    const AndroidNotificationChannel alarmChannel = AndroidNotificationChannel(
      'important_reminders_v2',
      'Critical Reminders',
      description: 'Persistent, loud notifications for critical tasks',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    const AndroidNotificationChannel deepWorkChannel =
        AndroidNotificationChannel(
          'deep_work_timer',
          'Deep Work Timer',
          description: 'Ongoing timer for focused work sessions',
          importance: Importance.defaultImportance,
          playSound: false,
          enableVibration: false,
          showBadge: false,
        );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(normalChannel);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(alarmChannel);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(deepWorkChannel);
  }

  void _onNotificationTap(NotificationResponse details) async {
    if (details.payload != null) {
      final box = Hive.box<Reminder>('reminders');
      final dynamic key = int.tryParse(details.payload!) ?? details.payload;
      final reminder = box.get(key);

      if (reminder != null) {
        if (details.actionId == 'done') {
          // Robust completion logic (same as HomeViewModel)
          try {
            final homeController = Get.find<HomeViewModel>();
            await homeController.markAsDone(reminder);
          } catch (e) {
            // Fallback if controller not found
            if (reminder.repeat != 'None') {
              final completedLog = Reminder(
                title: reminder.title,
                type: reminder.type,
                date: reminder.date,
                time: reminder.time,
                repeat: 'None',
                priority: reminder.priority,
                notes: reminder.notes,
                createdAt: DateTime.now(),
                customDays: reminder.customDays,
                remindMe: reminder.remindMe,
                customRemindTime: reminder.customRemindTime,
                isCompleted: true,
                isImportant: _isHighPriority(reminder),
                notificationId: DateTime.now().millisecondsSinceEpoch ~/ 1000,
              );
              await box.add(completedLog);
              reminder.date = _calculateNextDate(
                reminder.date,
                reminder.repeat,
                reminder.customDays,
              );
              reminder.isSnoozed = false; // Reset snooze
              await reminder.save();
            } else {
              reminder.isCompleted = true;
              reminder.isSnoozed = false; // Reset snooze
              await reminder.save();
              await _notificationsPlugin.cancel(
                id: reminder.notificationId ?? 0,
              );
            }
          }
          return;
        } else if (details.actionId == 'snooze') {
          final snoozeDate = DateTime.now().add(const Duration(minutes: 10));
          reminder.date = DateTime(
            snoozeDate.year,
            snoozeDate.month,
            snoozeDate.day,
          );
          reminder.time = DateFormat('h:mm a').format(snoozeDate);
          reminder.isSnoozed = true; // Mark as snoozed
          await reminder.save();
          await scheduleNotification(reminder);
          return;
        }

        // Normal tap (open app)
        if (_usesAlarmMode(reminder)) {
          Get.to(() => AlarmAlertView(reminder: reminder));
        } else {
          Get.offAll(() => HomeView());
          final homeController = Get.find<HomeViewModel>();
          homeController.selectedIndex.value = 1;
        }
      }
    }
  }

  bool _usesAlarmMode(Reminder reminder) {
    return reminder.type != 'Event' && _isHighPriority(reminder);
  }

  Future<void> scheduleNotification(Reminder reminder) async {
    final settingsBox = await Hive.openBox('settings');
    bool enabled = settingsBox.get('notificationsEnabled', defaultValue: true);
    final String? endTimeStr = settingsBox.get('deepWorkEndTime');
    bool isDeepWorkActive = false;
    if (endTimeStr != null) {
      try {
        final endTime = DateTime.parse(endTimeStr);
        if (endTime.isAfter(DateTime.now())) {
          isDeepWorkActive = true;
        }
      } catch (e) {
        isDeepWorkActive = false;
      }
    }

    if (!enabled) return;

    // Block normal notifications during Deep Work
    if (isDeepWorkActive && !_usesAlarmMode(reminder)) {
      debugPrint(
        "Deep Work Active: Blocking normal notification for ${reminder.title}",
      );
      return;
    }

    final int id =
        reminder.notificationId ??
        reminder.createdAt.millisecondsSinceEpoch ~/ 1000;

    DateTime eventDate = _getScheduledDateTime(reminder.date, reminder.time);

    DateTime scheduledDate = _applyRemindMeOffset(
      eventDate,
      reminder.remindMe,
      reminder.customRemindTime,
    );

    // If the offset time has passed but the event is still in the future,
    // notify at the event time (or now).
    if (scheduledDate.isBefore(DateTime.now())) {
      if (eventDate.isAfter(DateTime.now())) {
        scheduledDate = eventDate;
      } else {
        return; // Both offset and event have passed
      }
    }

    final tz.TZDateTime tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    final String payload = reminder.key.toString();

    if (reminder.repeat == 'Custom' && reminder.customDays.isNotEmpty) {
      for (int i = 0; i < reminder.customDays.length; i++) {
        final day = reminder.customDays[i];
        final dayInt = _getDayOfWeek(day);

        // Find next occurrence of this day
        DateTime nextDate = scheduledDate;
        while (nextDate.weekday != dayInt) {
          nextDate = nextDate.add(const Duration(days: 1));
        }

        final tz.TZDateTime tzDayDate = tz.TZDateTime.from(nextDate, tz.local);
        final int customId = id + i;

        if (_usesAlarmMode(reminder)) {
          await _scheduleAlarm(
            customId,
            reminder.title,
            "Important Task Due!",
            tzDayDate,
            payload,
            DateTimeComponents.dayOfWeekAndTime,
          );
        } else {
          await _scheduleNormal(
            customId,
            reminder.title,
            "Time for your task",
            tzDayDate,
            payload,
            reminder.priority,
            DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
      return;
    }

    final DateTimeComponents? components = _getRepeatComponent(reminder.repeat);

    if (_usesAlarmMode(reminder)) {
      await _scheduleAlarm(
        id,
        reminder.title,
        "Important Task Due!",
        tzDate,
        payload,
        components,
      );
      // Schedule a retry after 5 minutes (using a high offset ID to avoid collision)
      await _scheduleAlarm(
        id + 20,
        "RETRY: ${reminder.title}",
        "You missed this important task!",
        tzDate.add(const Duration(minutes: 5)),
        payload,
        components,
      );
    } else {
      await _scheduleNormal(
        id,
        reminder.title,
        "Time for your task",
        tzDate,
        payload,
        reminder.priority,
        components,
      );
    }
  }

  Future<void> _scheduleNormal(
    int id,
    String title,
    String body,
    tz.TZDateTime date,
    String payload,
    String taskPriority, [
    DateTimeComponents? components,
  ]) async {
    final settingsBox = await Hive.openBox('settings');
    final String selectedSound = settingsBox.get(
      'selectedSound',
      defaultValue: 'default',
    );

    final sound = selectedSound == 'default'
        ? null
        : RawResourceAndroidNotificationSound(selectedSound);

    Importance importance;
    Priority priority;

    String channelId;
    String channelName;

    final normalizedPriority = taskPriority.trim().toLowerCase();

    switch (normalizedPriority) {
      case 'high':
        importance = Importance.max;
        priority = Priority.max;
        channelId = 'reminders_high_alerts_v4_$selectedSound';
        channelName = 'High Priority Alerts';
        break;
      case 'low':
        importance = Importance.low;
        priority = Priority.low;
        channelId = 'reminders_low_v4_$selectedSound';
        channelName = 'Low Priority Reminders';
        break;
      case 'none':
        importance = Importance.defaultImportance;
        priority = Priority.defaultPriority;
        channelId = 'reminders_events_v4_$selectedSound';
        channelName = 'Event Reminders';
        break;
      case 'medium':
      default:
        importance = Importance.max;
        priority = Priority.max;
        channelId = 'reminders_medium_alerts_v4_$selectedSound';
        channelName = 'Medium Priority Alerts';
    }

    final bool shouldAlert =
        normalizedPriority == 'medium' ||
        normalizedPriority == 'high' ||
        (normalizedPriority != 'low' && normalizedPriority != 'none');

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: shouldAlert
            ? 'Popup and sound alerts for $taskPriority priority reminders'
            : 'Standard reminder notifications',
        importance: importance,
        priority: priority,
        playSound: shouldAlert,
        sound: sound,
        enableVibration: shouldAlert,
        vibrationPattern: shouldAlert
            ? Int64List.fromList(<int>[0, 500, 250, 500])
            : null,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        ticker: title,
        audioAttributesUsage: shouldAlert
            ? AudioAttributesUsage.alarm
            : AudioAttributesUsage.notification,
        styleInformation: BigTextStyleInformation(body),
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'done',
            'Done',
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            'snooze',
            'Snooze (10m)',
            showsUserInterface: true,
            cancelNotification: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: selectedSound == 'default' ? null : '$selectedSound.caf',
      ),
    );

    try {
      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: date,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
        matchDateTimeComponents: components,
      );
    } catch (_) {
      // Fallback if Exact Alarm permission is denied/revoked (prevents crash)
      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: date,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
        matchDateTimeComponents: components,
      );
    }
  }

  Future<void> _scheduleAlarm(
    int id,
    String title,
    String body,
    tz.TZDateTime date,
    String payload, [
    DateTimeComponents? components,
  ]) async {
    final settingsBox = await Hive.openBox('settings');
    final String selectedSound = settingsBox.get(
      'selectedSound',
      defaultValue: 'default',
    );

    final sound = selectedSound == 'default'
        ? null
        : RawResourceAndroidNotificationSound(selectedSound);

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'important_reminders_v4_$selectedSound',
        'Critical Reminders ($selectedSound)',
        channelDescription:
            'Full-screen popup and sound alerts for high priority tasks',
        importance: Importance.max,
        priority: Priority.max,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
        ongoing: true,
        autoCancel: false,
        playSound: true,
        sound: sound,
        enableVibration: true,
        vibrationPattern: Int64List.fromList(<int>[0, 700, 250, 700]),
        visibility: NotificationVisibility.public,
        ticker: title,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        styleInformation: BigTextStyleInformation(body),
        additionalFlags: Int32List.fromList(<int>[4]), // FLAG_INSISTENT
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'done',
            'Done',
            showsUserInterface: true,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            'snooze',
            'Snooze (10m)',
            showsUserInterface: true,
            cancelNotification: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: selectedSound == 'default'
            ? null
            : '$selectedSound.caf', // iOS uses .caf usually
        interruptionLevel: InterruptionLevel.critical,
      ),
    );

    try {
      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: date,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
        matchDateTimeComponents: components,
      );
    } catch (_) {
      // Fallback if Exact Alarm permission is denied/revoked (prevents crash)
      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: date,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
        matchDateTimeComponents: components,
      );
    }
  }

  Future<void> cancelNotification(int id) async {
    // Cancel a range of IDs to cover recurring notifications and retries
    for (int i = 0; i <= 25; i++) {
      await _notificationsPlugin.cancel(id: id + i);
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  Future<void> pauseNormalNotifications() async {
    final box = Hive.box<Reminder>('reminders');
    for (var reminder in box.values) {
      if (!_usesAlarmMode(reminder) && !reminder.isCompleted) {
        final int id =
            reminder.notificationId ??
            reminder.createdAt.millisecondsSinceEpoch ~/ 1000;
        await cancelNotification(id);
      }
    }
  }

  Future<void> resumeNormalNotifications() async {
    final box = Hive.box<Reminder>('reminders');
    for (var reminder in box.values) {
      if (!_usesAlarmMode(reminder) && !reminder.isCompleted) {
        await scheduleNotification(reminder);
      }
    }
  }

  DateTime _getScheduledDateTime(DateTime date, String timeStr) {
    try {
      // Try parsing HH:mm (24h format we will save in)
      if (timeStr.contains(':') && !timeStr.contains(' ')) {
        final parts = timeStr.split(':');
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        return DateTime(date.year, date.month, date.day, hour, minute);
      }

      // Fallback for old format (12h with AM/PM)
      final timeFormat = DateFormat("h:mm a");
      final DateTime time = timeFormat.parse(timeStr);
      return DateTime(date.year, date.month, date.day, time.hour, time.minute);
    } catch (e) {
      return date;
    }
  }

  DateTime _applyRemindMeOffset(DateTime base, String remindMe, String custom) {
    switch (remindMe) {
      case 'Before 5 min':
        return base.subtract(const Duration(minutes: 5));
      case 'Before 10 min':
        return base.subtract(const Duration(minutes: 10));
      case 'Before 15 min':
        return base.subtract(const Duration(minutes: 15));
      case 'Before 30 min':
        return base.subtract(const Duration(minutes: 30));
      case 'Before 1 hour':
        return base.subtract(const Duration(hours: 1));
      case 'Custom':
        final minutes = int.tryParse(custom) ?? 0;
        return base.subtract(Duration(minutes: minutes));
      default:
        return base;
    }
  }

  DateTimeComponents? _getRepeatComponent(String repeat) {
    switch (repeat) {
      case 'Daily':
        return DateTimeComponents.time;
      case 'Weekly':
        return DateTimeComponents.dayOfWeekAndTime;
      case 'Monthly':
        return DateTimeComponents.dayOfMonthAndTime;
      default:
        return null;
    }
  }

  int _getDayOfWeek(String day) {
    switch (day) {
      case 'Mon':
        return DateTime.monday;
      case 'Tue':
        return DateTime.tuesday;
      case 'Wed':
        return DateTime.wednesday;
      case 'Thu':
        return DateTime.thursday;
      case 'Fri':
        return DateTime.friday;
      case 'Sat':
        return DateTime.saturday;
      case 'Sun':
        return DateTime.sunday;
      default:
        return 1;
    }
  }

  // --- Deep Work Interactive Notifications ---
  static const int deepWorkNotificationId = 99999;

  Future<void> updateDeepWorkNotification({
    required int remainingSeconds,
    required int totalSeconds,
  }) async {
    final int minutes = remainingSeconds ~/ 60;
    final int seconds = remainingSeconds % 60;
    final String timeStr =
        "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
    // Guard against a zero/invalid total so progress never becomes NaN/Infinity.
    final double progress = totalSeconds > 0
        ? (1.0 - (remainingSeconds / totalSeconds)).clamp(0.0, 1.0)
        : 0.0;
    final int progressPercent = (progress * 100).toInt();

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'deep_work_timer',
          'Deep Work Timer',
          channelDescription: 'Ongoing timer for focused work sessions',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          showProgress: true,
          maxProgress: 100,
          progress: progressPercent,
          subText: 'Focusing...',
          color: const Color(0xFF6366F1),
          category: AndroidNotificationCategory.status,
          visibility: NotificationVisibility.public,
        );

    final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: false,
      presentBadge: false,
      presentSound: false,
      subtitle: 'Focusing...',
      interruptionLevel: InterruptionLevel.passive,
    );

    await _notificationsPlugin.show(
      id: deepWorkNotificationId,
      title: 'Deep Work Active 🔥',
      body: 'Time Remaining: $timeStr',
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
    );
  }

  Future<void> cancelDeepWorkNotification() async {
    await _notificationsPlugin.cancel(id: deepWorkNotificationId);
  }
}
