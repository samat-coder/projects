import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/services/notification_service.dart';

class NotificationsViewModel extends GetxController {
  final RxString selectedFilter = 'All'.obs;
  final RxList<Reminder> filteredNotifications = <Reminder>[].obs;

  late Box<Reminder> _reminderBox;

  @override
  void onInit() {
    super.onInit();
    _reminderBox = Hive.box<Reminder>('reminders');
    _loadNotifications();
    _reminderBox.listenable().addListener(_loadNotifications);
  }

  void _loadNotifications() {
    final all = _reminderBox.values.toList();

    // Sort by date and time (most recent first)
    all.sort((a, b) {
      int dateComp = b.date.compareTo(a.date);
      if (dateComp != 0) return dateComp;
      return _compareTime(b, a); // Reverse for most recent
    });

    List<Reminder> filtered = all;

    if (selectedFilter.value == 'Completed') {
      filtered = all.where((r) => r.isCompleted).toList();
    } else if (selectedFilter.value == 'Missed') {
      filtered = all.where((r) => isMissed(r)).toList();
    } else if (selectedFilter.value == 'Snoozed') {
      filtered = all.where((r) => r.isSnoozed == true && !r.isCompleted).toList();
    }

    filteredNotifications.assignAll(filtered);
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    _loadNotifications();
  }

  int _compareTime(Reminder a, Reminder b) {
    final aTime = _safeParseTime(a.time);
    final bTime = _safeParseTime(b.time);
    return (aTime.hour * 60 + aTime.minute).compareTo(
      bTime.hour * 60 + bTime.minute,
    );
  }

  DateTime _safeParseTime(String timeStr) {
    try {
      final normalizedTime = timeStr
          .replaceAll('\u202F', ' ')
          .replaceAll('\u00A0', ' ')
          .trim();
      List<String> formats = ["h:mm a", "hh:mm a", "H:mm", "HH:mm", "h:mma"];
      for (var format in formats) {
        try {
          return DateFormat(format).parse(normalizedTime);
        } catch (_) {}
      }
      return DateTime.now();
    } catch (e) {
      return DateTime.now();
    }
  }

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

  String getBadgeText(Reminder r) {
    if (r.isCompleted) return 'COMPLETED';
    if (r.isSnoozed == true) return 'SNOOZED';
    if (isMissed(r)) return 'MISSED';
    return 'UPCOMING';
  }

  double get productivityScore {
    if (_reminderBox.isEmpty) return 0;
    final completed = _reminderBox.values.where((r) => r.isCompleted).length;
    return (completed / _reminderBox.length) * 100;
  }

  void clearAll() {
    final all = _reminderBox.values.toList();
    for (var r in all) {
      if (r.isCompleted || isMissed(r)) {
        r.delete();
      }
    }
    _loadNotifications();
    Get.snackbar(
      "Success",
      "Notification history cleared.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.white,
      colorText: const Color(0xFF2E1A8A),
    );
  }

  void deleteReminder(Reminder r) {
    try {
      final homeVm = Get.find<HomeViewModel>();
      homeVm.deleteReminder(r);
    } catch (_) {
      r.delete();
      _loadNotifications();
    }
  }

  void markAsDone(Reminder r) async {
    try {
      final homeVm = Get.find<HomeViewModel>();
      await homeVm.markAsDone(r);
    } catch (_) {
      r.isCompleted = true;
      await r.save();
      _loadNotifications();
    }
  }

  void markAsUndone(Reminder r) async {
    try {
      final homeVm = Get.find<HomeViewModel>();
      r.isCompleted = false;
      await r.save();
      homeVm.refreshHomeData();
    } catch (_) {
      r.isCompleted = false;
      await r.save();
      _loadNotifications();
    }
  }

  void updateReminderDateTime(Reminder r, DateTime newDate, String newTime) async {
    try {
      final homeVm = Get.find<HomeViewModel>();
      r.date = newDate;
      r.time = newTime;
      await r.save();
      
      // Reschedule notification
      final ns = NotificationService();
      await ns.cancelNotification(r.notificationId ?? r.createdAt.millisecondsSinceEpoch ~/ 1000);
      await ns.scheduleNotification(r);
      
      homeVm.refreshHomeData();
    } catch (_) {
      r.date = newDate;
      r.time = newTime;
      await r.save();
      _loadNotifications();
    }
  }
}
