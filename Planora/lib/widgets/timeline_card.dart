import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class TimelineCard extends StatelessWidget {
  final HomeViewModel controller;
  final Function(BuildContext, Reminder) onShowQuickActions;

  const TimelineCard({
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
          Text(
            "TODAY'S TIMELINE",
            style: TextStyle(
              color: AppColors.softText,
              fontSize: 12,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          Obx(() {
            if (controller.todayReminders.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No reminders for today',
                    style: TextStyle(color: AppColors.softText, fontSize: 13),
                  ),
                ),
              );
            }

            final focusIndex = controller.focusIndex;

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.todayReminders.length,
              itemBuilder: (context, index) {
                final r = controller.todayReminders[index];
                final isActive = index == focusIndex;
                final isLast = index == controller.todayReminders.length - 1;
                return GestureDetector(
                  onTap: () => onShowQuickActions(context, r),
                  child: _timelineItemNew(
                    reminder: r,
                    isActive: isActive,
                    isLast: isLast,
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _timelineItemNew({
    required Reminder reminder,
    bool isActive = false,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: reminder.isCompleted
                      ? const Color(0xFF2E8B57)
                      : (isActive
                            ? AppColors.primary
                            : const Color(0xFFD1D6E2)),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 1.5, color: AppColors.borderLight),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: isActive
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.elevatedSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatTime(reminder.time),
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  reminder.title,
                                  style: TextStyle(
                                    color: AppColors.darkText,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              _statusPill(
                                reminder.type == 'Event'
                                    ? 'EVENT'
                                    : reminder.priority.toUpperCase(),
                                reminder.type == 'Event'
                                    ? const Color(0xFF4A90E2)
                                    : _getPriorityColor(reminder.priority),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.softText.withValues(alpha: 0.5),
                                size: 18,
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: reminder.isCompleted
                            ? AppColors.background.withValues(alpha: 0.5)
                            : (controller.isMissed(reminder)
                                  ? Colors.redAccent.withValues(alpha: 0.05)
                                  : AppColors.background.withValues(alpha: 0.8)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: controller.isMissed(reminder)
                              ? Colors.redAccent.withValues(alpha: 0.2)
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatTime(reminder.time),
                            style: TextStyle(
                              color: reminder.isCompleted
                                  ? AppColors.softText.withValues(alpha: 0.7)
                                  : (controller.isMissed(reminder)
                                        ? Colors.redAccent.withValues(alpha: 0.8)
                                        : AppColors.softText),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  reminder.title,
                                  style: TextStyle(
                                    color: reminder.isCompleted
                                        ? AppColors.softText.withValues(alpha: 0.6)
                                        : (controller.isMissed(reminder)
                                              ? const Color(
                                                  0xFFB91C1C,
                                                ) // Dark Red for Missed
                                              : const Color(0xFF657086)),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.softText.withValues(alpha: 0.3),
                                size: 18,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String timeStr) {
    if (timeStr.isEmpty) return "";
    try {
      final parts = timeStr.split(':');
      if (parts.length != 2) return timeStr;
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);
      final period = hour >= 12 ? 'pm' : 'am';
      hour = hour % 12;
      if (hour == 0) hour = 12;
      return '$hour:${minute.toString().padLeft(2, '0')} $period';
    } catch (e) {
      return timeStr;
    }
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
