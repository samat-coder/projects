import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/widgets/premium_card.dart';
import 'package:smart_assistent/view/event_details_view.dart';
import 'package:smart_assistent/view_model/notifications_view_model.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:intl/intl.dart';

class NotificationsView extends GetView<NotificationsViewModel> {
  const NotificationsView({super.key});

  // Badge Colors
  static Color redText = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.darkText),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Notifications',
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _confirmClearAll(context),
            child: Text(
              'Clear All',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Container(color: AppColors.borderLight, height: 1),
        ),
      ),
      body: Column(
        children: [
          _buildTabs(),
          Expanded(
            child: Obx(() {
              if (controller.filteredNotifications.isEmpty) {
                return _buildEmptyState();
              }

              // Group by Day
              final today = DateTime.now();
              final yesterday = today.subtract(Duration(days: 1));

              final todayItems = controller.filteredNotifications
                  .where(
                    (r) =>
                        r.date.year == today.year &&
                        r.date.month == today.month &&
                        r.date.day == today.day,
                  )
                  .toList();

              final yesterdayItems = controller.filteredNotifications
                  .where(
                    (r) =>
                        r.date.year == yesterday.year &&
                        r.date.month == yesterday.month &&
                        r.date.day == yesterday.day,
                  )
                  .toList();

              final olderItems = controller.filteredNotifications
                  .where(
                    (r) =>
                        !todayItems.contains(r) && !yesterdayItems.contains(r),
                  )
                  .toList();

              return SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (todayItems.isNotEmpty) ...[
                      _buildSectionHeader('TODAY'),
                      SizedBox(height: 12),
                      ...todayItems
                          .map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildReminderNotification(context, r),
                            ),
                          )
                          ,
                      const SizedBox(height: 24),
                    ],
                    if (yesterdayItems.isNotEmpty) ...[
                      _buildSectionHeader('YESTERDAY'),
                      const SizedBox(height: 12),
                      ...yesterdayItems
                          .map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildReminderNotification(context, r),
                            ),
                          )
                          ,
                      const SizedBox(height: 24),
                    ],
                    if (olderItems.isNotEmpty) ...[
                      _buildSectionHeader('EARLIER'),
                      const SizedBox(height: 12),
                      ...olderItems
                          .map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildReminderNotification(context, r),
                            ),
                          )
                          ,
                      SizedBox(height: 24),
                    ],
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderNotification(BuildContext context, Reminder r) {
    IconData icon;
    Color iconColor;
    Color iconBg;
    String badgeText = controller.getBadgeText(r);
    Color badgeColor;
    Color badgeBg;

    if (r.isCompleted) {
      icon = Icons.check_circle_outline_rounded;
      iconColor = AppColors.greenText;
      iconBg = AppColors.greenBg.withValues(alpha: 0.5);
      badgeColor = AppColors.greenText;
      badgeBg = AppColors.greenBg;
    } else if (r.isSnoozed == true) {
      icon = Icons.snooze_rounded;
      iconColor = Colors.orangeAccent;
      iconBg = Colors.orangeAccent.withValues(alpha: 0.1);
      badgeColor = Colors.orangeAccent;
      badgeBg = Colors.orangeAccent.withValues(alpha: 0.1);
    } else if (controller.isMissed(r)) {
      icon = Icons.cancel_outlined;
      iconColor = redText;
      iconBg = AppColors.redBg.withValues(alpha: 0.5);
      badgeColor = redText;
      badgeBg = AppColors.redBg;
    } else {
      icon = Icons.schedule_rounded;
      iconColor = AppColors.primary;
      iconBg = AppColors.primary.withValues(alpha: 0.1);
      badgeColor = AppColors.primary;
      badgeBg = AppColors.primary.withValues(alpha: 0.1);
    }

    return GestureDetector(
      onTap: () => _showSmartActionSheet(context, r),
      child: _buildNotificationItem(
        icon: icon,
        iconColor: iconColor,
        iconBg: iconBg,
        title: r.title,
        time: r.time,
        badgeText: badgeText,
        badgeColor: badgeColor,
        badgeBg: badgeBg,
      ),
    );
  }

  void _showSmartActionSheet(BuildContext context, Reminder r) {
    final isMissed = controller.isMissed(r);
    final isCompleted = r.isCompleted;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title & Time
            Text(
              r.title,
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              '${DateFormat("MMM dd, yyyy").format(r.date)} at ${r.time}',
              style: TextStyle(color: AppColors.softText, fontSize: 14),
            ),
            const SizedBox(height: 32),

            // Actions based on status
            if (isCompleted) ...[
              _buildActionTile(
                icon: Icons.undo_rounded,
                title: 'Undo Completion',
                color: AppColors.primary,
                onTap: () {
                  Get.back();
                  controller.markAsUndone(r);
                },
              ),
              _buildActionTile(
                icon: Icons.delete_outline_rounded,
                title: 'Delete Task',
                color: redText,
                onTap: () {
                  Get.back();
                  controller.deleteReminder(r);
                },
              ),
            ] else if (isMissed) ...[
              _buildActionTile(
                icon: Icons.edit_calendar_rounded,
                title: 'Reschedule',
                color: AppColors.primary,
                onTap: () {
                  Get.back();
                  _showRescheduleDialog(context, r);
                },
              ),
              _buildActionTile(
                icon: Icons.check_circle_outline_rounded,
                title: 'Mark as Done',
                color: AppColors.greenText,
                onTap: () {
                  Get.back();
                  controller.markAsDone(r);
                },
              ),
              _buildActionTile(
                icon: Icons.delete_outline_rounded,
                title: 'Delete Task',
                color: redText,
                onTap: () {
                  Get.back();
                  controller.deleteReminder(r);
                },
              ),
            ] else ...[
              // Upcoming
              _buildActionTile(
                icon: Icons.check_circle_outline_rounded,
                title: 'Mark as Done',
                color: AppColors.greenText,
                onTap: () {
                  Get.back();
                  controller.markAsDone(r);
                },
              ),
              _buildActionTile(
                icon: Icons.edit_outlined,
                title: 'Edit Full Details',
                color: AppColors.primary,
                onTap: () {
                  Get.back();
                  Get.to(() => EventDetailsView(), arguments: r);
                },
              ),
            ],
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showRescheduleDialog(BuildContext context, Reminder r) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.darkText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      if (!context.mounted) return;
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: AppColors.primary,
                onPrimary: Colors.white,
                onSurface: AppColors.darkText,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        if (!context.mounted) return;
        final timeString = pickedTime.format(context);
        controller.updateReminderDateTime(r, pickedDate, timeString);
        Get.snackbar(
          'Task Rescheduled',
          'Successfully moved to ${DateFormat("MMM dd").format(pickedDate)} at $timeString',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.greenBg,
          colorText: AppColors.greenText,
        );
      }
    }
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    String message = 'No notifications found';
    IconData icon = Icons.notifications_none_rounded;

    if (controller.selectedFilter.value == 'Completed') {
      message = 'No completed tasks yet.\nKeep pushing!';
      icon = Icons.check_circle_outline_rounded;
    } else if (controller.selectedFilter.value == 'Missed') {
      message = 'All caught up! No missed tasks.';
      icon = Icons.done_all_rounded;
    } else if (controller.selectedFilter.value == 'Snoozed') {
      message = 'No snoozed reminders.';
      icon = Icons.snooze_rounded;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.softText.withValues(alpha: 0.3)),
          SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.softText,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16),
      color: AppColors.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Obx(
          () => Row(
            children: [
              _buildTabChip(
                'All',
                isActive: controller.selectedFilter.value == 'All',
              ),
              SizedBox(width: 12),
              _buildTabChip(
                'Completed',
                isActive: controller.selectedFilter.value == 'Completed',
              ),
              SizedBox(width: 12),
              _buildTabChip(
                'Missed',
                isActive: controller.selectedFilter.value == 'Missed',
              ),
              SizedBox(width: 12),
              _buildTabChip(
                'Snoozed',
                isActive: controller.selectedFilter.value == 'Snoozed',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabChip(String label, {bool isActive = false}) {
    return GestureDetector(
      onTap: () => controller.setFilter(label),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.borderLight,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Color(0x333928D8),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : AppColors.softText,
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.softText,
        fontSize: 13,
        letterSpacing: 2.0,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String time,
    required String badgeText,
    required Color badgeColor,
    required Color badgeBg,
  }) {
    return PremiumCard(
      padding: EdgeInsets.all(16),
      borderRadius: 16,
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 12),
          Text(
            time,
            style: TextStyle(
              color: AppColors.softText,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                color: badgeColor,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmClearAll(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(Icons.delete_sweep_rounded, color: redText),
            SizedBox(width: 12),
            Text(
              'Clear Notifications?',
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Text(
          'This will remove all current notifications from your history. This action cannot be undone.',
          style: TextStyle(
            color: AppColors.softText,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.softText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.clearAll();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: redText,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Clear All',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }
}
