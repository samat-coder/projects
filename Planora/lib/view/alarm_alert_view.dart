import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/services/notification_service.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class AlarmAlertView extends StatelessWidget {
  final Reminder reminder;

  const AlarmAlertView({super.key, required this.reminder});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A1C1E),
      body: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 60),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1C1E),
              AppColors.primary.withValues(alpha: 0.15),
            ],
          ),
        ),
        child: Column(
          children: [
            Spacer(),
            // Animated Alarm Icon
            Container(
              padding: EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.alarm_on_rounded,
                color: AppColors.primary,
                size: 80,
              ),
            ),
            SizedBox(height: 40),
            Text(
              'IMPORTANT REMINDER',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: 20),
            Text(
              reminder.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 12),
            Text(
              reminder.time,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 20,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (reminder.notes.isNotEmpty) ...[
              SizedBox(height: 30),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  reminder.notes,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
            Spacer(),
            // Actions
            Column(
              children: [
                _actionButton(
                  label: 'MARK AS DONE',
                  icon: Icons.check_circle_rounded,
                  color: Colors.greenAccent,
                  onTap: () => _handleDone(),
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _actionButton(
                        label: 'SNOOZE',
                        icon: Icons.snooze_rounded,
                        color: Colors.orangeAccent,
                        isSecondary: true,
                        onTap: () => _showSnoozeOptions(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isSecondary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 65,
        decoration: BoxDecoration(
          color: isSecondary ? Colors.white.withValues(alpha: 0.05) : color,
          borderRadius: BorderRadius.circular(20),
          border: isSecondary
              ? Border.all(color: color.withValues(alpha: 0.3))
              : null,
          boxShadow: isSecondary
              ? []
              : [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  ),
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSecondary ? color : Colors.black87, size: 24),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSecondary ? color : Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleDone() async {
    // Attempt to use HomeViewModel if it's in memory, otherwise fallback to basic completion
    try {
      final homeController = Get.find<HomeViewModel>();
      await homeController.markAsDone(reminder);
    } catch (e) {
      reminder.isCompleted = true;
      await reminder.save();
      NotificationService().cancelNotification(reminder.notificationId ?? 0);
    }
    Get.back();
  }

  void _showSnoozeOptions(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Color(0xFF1F2124),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Snooze for...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 20),
            _snoozeItem('+5 Minutes', 5),
            _snoozeItem('+10 Minutes', 10),
            _snoozeItem('+30 Minutes', 30),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _snoozeItem(String label, int minutes) {
    return ListTile(
      leading: Icon(Icons.timer_outlined, color: Colors.orangeAccent),
      title: Text(label, style: TextStyle(color: Colors.white70)),
      onTap: () => _handleSnooze(minutes),
    );
  }

  void _handleSnooze(int minutes) async {
    final notificationService = NotificationService();
    final id =
        reminder.notificationId ??
        reminder.createdAt.millisecondsSinceEpoch ~/ 1000;
    await notificationService.cancelNotification(id);

    final snoozeDate = DateTime.now().add(Duration(minutes: minutes));
    reminder.date = DateTime(snoozeDate.year, snoozeDate.month, snoozeDate.day);
    reminder.time = DateFormat('h:mm a').format(snoozeDate);
    reminder.isSnoozed = true;
    reminder.isCompleted = false;
    await reminder.save();

    await notificationService.scheduleNotification(reminder);

    if (Get.isRegistered<HomeViewModel>()) {
      await Get.find<HomeViewModel>().refreshHomeData();
    }

    Get.back(); // Close bottom sheet
    Get.back(); // Close alarm screen
  }
}
