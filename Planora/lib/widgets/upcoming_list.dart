import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class UpcomingList extends StatelessWidget {
  final HomeViewModel controller;
  final Function(BuildContext, Reminder) onShowQuickActions;

  const UpcomingList({
    super.key,
    required this.controller,
    required this.onShowQuickActions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                'UPCOMING',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Obx(() {
            if (controller.upcomingReminders.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No upcoming reminders',
                    style: TextStyle(color: AppColors.softText, fontSize: 13),
                  ),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.upcomingReminders.length,
              itemBuilder: (context, index) {
                final r = controller.upcomingReminders[index];
                return GestureDetector(
                  onTap: () => onShowQuickActions(context, r),
                  child: _upcomingItemNew(reminder: r),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _upcomingItemNew({required Reminder reminder}) {
    String label = reminder.type == 'Event'
        ? 'EVENT'
        : reminder.priority.toUpperCase();
    Color color = reminder.type == 'Event'
        ? const Color(0xFF4A90E2)
        : _getPriorityColor(reminder.priority);
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final isTomorrow =
        reminder.date.year == tomorrow.year &&
        reminder.date.month == tomorrow.month &&
        reminder.date.day == tomorrow.day;

    if (reminder.type != 'Event' &&
        isTomorrow &&
        reminder.priority.toLowerCase() != 'high') {
      label = 'TOMORROW';
      color = const Color(0xFF4A90E2);
    } else if (reminder.type != 'Event' &&
        reminder.priority.toLowerCase() == 'high') {
      label = 'URGENT';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              reminder.title,
              style: TextStyle(
                color: reminder.isCompleted
                    ? AppColors.softText.withValues(alpha: 0.4)
                    : AppColors.darkText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                decoration: reminder.isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                decorationColor: reminder.isCompleted
                    ? AppColors.softText.withValues(alpha: 0.5)
                    : null,
                decorationThickness: 2.0,
              ),
            ),
          ),
          _statusPill(label, color.withValues(alpha: reminder.isCompleted ? 0.3 : 1)),
          const SizedBox(width: 12),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.softText.withValues(alpha: 0.3),
            size: 18,
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFD32F2F);
      case 'medium':
        return const Color(0xFFE67E22);
      default:
        return const Color(0xFF2E8B57);
    }
  }

  Widget _statusPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
