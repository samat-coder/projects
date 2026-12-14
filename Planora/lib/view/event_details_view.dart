import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/view/add_reminder_view.dart';
import 'package:smart_assistent/bindings/reminder_binding.dart';
import 'package:smart_assistent/services/notification_service.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class EventDetailsView extends StatelessWidget {
  const EventDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final dynamic args = Get.arguments;
    final Reminder reminder = args is Map ? args['reminder'] : args;
    final bool canEdit = args is Map ? (args['canEdit'] ?? true) : true;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Event Details',
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Container(color: AppColors.elevatedSurface, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Tags
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Color(0xFFE0E5FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    reminder.type,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (reminder.type == 'Task')
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _getPriorityColor(reminder.priority),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '${reminder.priority} Priority',
                        style: TextStyle(
                          color: _getPriorityColor(reminder.priority),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: 16),

            // Title
            Text(
              reminder.title,
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 32,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 24),

            // Cards
            _buildScheduleCard(reminder),
            SizedBox(height: 16),
            if (reminder.notes.isNotEmpty) ...[
              _buildNotesCard(reminder),
              SizedBox(height: 16),
            ],
            if (reminder.type == 'Task') _buildRepeatCard(reminder),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActions(context, reminder, canEdit),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFFD32F2F);
      case 'Medium':
        return const Color(0xFFE67E22);
      default:
        return const Color(0xFF2E8B57);
    }
  }

  Widget _buildScheduleCard(Reminder reminder) {
    return _buildBaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              SizedBox(width: 10),
              Text(
                'Schedule',
                style: TextStyle(
                  color: AppColors.darkText.withValues(alpha: 0.8),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            DateFormat('MMM dd, yyyy').format(reminder.date),
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            reminder.time,
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRepeatCard(Reminder reminder) {
    return _buildBaseCard(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          Icon(Icons.repeat_rounded, color: AppColors.darkText, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              reminder.repeat == 'None'
                  ? 'No repeat'
                  : 'Repeat: ${reminder.repeat}',
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.softText,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(Reminder reminder) {
    return _buildBaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NOTES',
            style: TextStyle(
              color: AppColors.softText,
              fontSize: 12,
              letterSpacing: 1.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),
          Text(
            reminder.notes,
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBaseCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softShadow,
      ),
      child: child,
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    Reminder reminder,
    bool canEdit,
  ) {
    final isCompleted = reminder.isCompleted;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.paddingOf(context).bottom + 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Primary Action: Mark as Done / Undo
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: isCompleted
                  ? const LinearGradient(
                      colors: [Color(0xFF059669), Color(0xFF10B981)],
                    )
                  : LinearGradient(
                      colors: [AppColors.primary, const Color(0xFF6366F1)],
                    ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (isCompleted ? Colors.green : AppColors.primary)
                      .withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () async {
                  HapticFeedback.mediumImpact();
                  if (!isCompleted) {
                    try {
                      await Get.find<HomeViewModel>().markAsDone(reminder);
                    } catch (e) {
                      reminder.isCompleted = true;
                      await reminder.save();
                      await NotificationService().cancelNotification(
                        reminder.notificationId ?? 0,
                      );
                    }
                  } else {
                    reminder.isCompleted = false;
                    await reminder.save();
                    await NotificationService().scheduleNotification(reminder);
                  }
                  Get.back();
                },
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      isCompleted ? 'Mark as Incomplete' : 'Complete Task',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (canEdit) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSecondaryAction(
                    label: 'Edit',
                    icon: Icons.edit_note_rounded,
                    color: AppColors.primary,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Get.to(
                        () => AddReminderView(),
                        binding: ReminderBinding(),
                        arguments: {'isEdit': true, 'reminder': reminder},
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSecondaryAction(
                    label: 'Delete',
                    icon: Icons.delete_sweep_rounded,
                    color: Colors.redAccent,
                    onTap: () => _showDeleteConfirmation(context, reminder),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSecondaryAction({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Reminder reminder) {
    HapticFeedback.warningNotification();
    Get.defaultDialog(
      title: "Delete Task",
      barrierDismissible: true,
      middleText: "Kya aap iss task ko delete karna chahte hain?",
      textConfirm: "Delete",
      textCancel: "Cancel",
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      onConfirm: () async {
        await NotificationService().cancelNotification(
          reminder.notificationId ?? 0,
        );
        await reminder.delete();
        Get.back(); // close dialog
        Get.back(); // go back to list
      },
    );
  }
}
