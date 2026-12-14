import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class HomeBottomSheets {
  static void showQuickActions(BuildContext context, Reminder reminder, HomeViewModel controller) {
    HapticFeedback.lightImpact();
    final now = DateTime.now();
    final isToday = DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
    ).isAtSameMomentAs(DateTime(now.year, now.month, now.day));
    final isMissed = controller.isMissed(reminder);
    final isCompleted = reminder.isCompleted;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Header Section
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (isCompleted ? Colors.green : AppColors.primary)
                        .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCompleted
                        ? Icons.check_circle_rounded
                        : (isMissed
                              ? Icons.priority_high_rounded
                              : Icons.task_alt_rounded),
                    color: isCompleted
                        ? Colors.green
                        : (isMissed ? Colors.red : AppColors.primary),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${DateFormat('EEEE, MMM dd').format(reminder.date)} • ${_formatTime(reminder.time)}',
                        style: TextStyle(
                          color: AppColors.softText,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (isCompleted) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      color: Colors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "You've completed this task! Great job.",
                        style: TextStyle(
                          color: Colors.green[800],
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Main Action Button
            if (!isCompleted) ...[
              _primaryActionButton(
                icon: Icons.check_circle_outline_rounded,
                label: "Mark as Completed",
                color: AppColors.primary,
                onTap: () {
                  Get.back();
                  controller.markAsDone(reminder);
                },
              ),
            ] else ...[
              _primaryActionButton(
                icon: Icons.undo_rounded,
                label: "Mark as Incomplete",
                color: const Color(0xFF657086),
                onTap: () {
                  Get.back();
                  controller.markAsIncomplete(reminder);
                },
              ),
            ],

            const SizedBox(height: 28),

            // Secondary Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                if (!isMissed)
                  _actionItem(
                    Icons.edit_note_rounded,
                    'Edit',
                    const Color(0xFF4B5563),
                    () {
                      Get.back();
                      controller.editReminder(reminder);
                    },
                  ),
                // Snooze only if time has passed
                if (!isCompleted && isMissed)
                  _actionItem(
                    Icons.snooze_rounded,
                    'Snooze',
                    const Color(0xFFE67E22),
                    () => showSnoozeOptions(context, reminder, controller),
                  ),
                if (!isToday && !isCompleted)
                  _actionItem(
                    Icons.today_rounded,
                    'To Today',
                    AppColors.primary,
                    () async {
                      Get.back();
                      final TimeOfDay? picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null) {
                        final now = DateTime.now();
                        final dt = DateTime(
                          now.year,
                          now.month,
                          now.day,
                          picked.hour,
                          picked.minute,
                        );
                        final formattedTime = DateFormat("h:mm a").format(dt);
                        controller.moveToToday(
                          reminder,
                          newTime: formattedTime,
                        );
                      }
                    },
                  ),
                _actionItem(
                  Icons.delete_outline_rounded,
                  'Delete',
                  const Color(0xFFDC2626),
                  () {
                    Get.back();
                    confirmDelete(context, reminder, controller);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  static void showSnoozeOptions(BuildContext context, Reminder reminder, HomeViewModel controller) {
    final isMissed = controller.isMissed(reminder);
    Get.back();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Snooze Reminder',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Take a quick break and handle this later.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.softText, fontSize: 14),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _modernPillBtn(
                  isMissed ? 'In 30m' : '10 mins',
                  Icons.timer_outlined,
                  () {
                    Get.back();
                    controller.snoozeReminder(reminder, isMissed ? 30 : 10);
                  },
                ),
                _modernPillBtn(
                  isMissed ? 'In 1 hr' : '30 mins',
                  Icons.hourglass_bottom_rounded,
                  () {
                    Get.back();
                    controller.snoozeReminder(reminder, isMissed ? 60 : 30);
                  },
                ),
                _modernPillBtn('Tomorrow', Icons.wb_sunny_rounded, () {
                  Get.back();
                  controller.snoozeReminder(reminder, 1440);
                }),
              ],
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () {
                Get.back();
                controller.editReminder(reminder);
              },
              icon: const Icon(Icons.edit_calendar_rounded, size: 20),
              label: const Text("Custom Date & Time"),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  static void confirmDelete(BuildContext context, Reminder reminder, HomeViewModel controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Reminder?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteReminder(reminder);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }

  static void showTaskSelector(BuildContext context, HomeViewModel controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select Focus Task",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: Obx(() {
                final tasks = controller.todayReminders
                    .where((r) => !r.isCompleted && r.type == 'Task')
                    .toList();
                if (tasks.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        "No pending tasks for today",
                        style: TextStyle(color: AppColors.softText),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: tasks.length,
                  separatorBuilder: (c, i) =>
                      Divider(height: 24, color: AppColors.borderLight),
                  itemBuilder: (c, i) {
                    final task = tasks[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.task_alt,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                      ),
                      subtitle: Text(
                        task.time,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.softText,
                        ),
                      ),
                      onTap: () {
                        controller.selectFocusTask(task);
                        Get.back();
                      },
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  controller.selectFocusTask(null);
                  Get.back();
                },
                child: const Text(
                  "Clear Selection",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  static Widget _actionItem(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _modernPillBtn(String text, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: AppColors.darkText,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _primaryActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatTime(String time) {
    final normalized = time
        .replaceAll('\u202F', ' ')
        .replaceAll('\u00A0', ' ')
        .trim();
    final match = RegExp(
      r'^(\d{1,2})([:.])(\d{1,2})(?:\s*([AaPp][Mm]))?$',
    ).firstMatch(normalized);

    if (match == null) return normalized;

    final hour = match.group(1)!.padLeft(2, '0');
    final separator = match.group(2)!;
    final minute = match.group(3)!.padLeft(2, '0');
    final period = match.group(4);

    return period == null
        ? '$hour$separator$minute'
        : '$hour$separator$minute ${period.toUpperCase()}';
  }
}
