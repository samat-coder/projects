import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/model/focus_session_model.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class FocusHistorySection extends StatelessWidget {
  final HomeViewModel controller;

  const FocusHistorySection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Focus History",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              Icon(Icons.history_rounded, color: AppColors.softText, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (controller.focusHistory.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.history_toggle_off_rounded,
                    size: 40,
                    color: AppColors.softText.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "No sessions recorded yet.",
                    style: TextStyle(color: AppColors.softText, fontSize: 14),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.focusHistory.length > 5
                ? 5
                : controller.focusHistory.length,
            separatorBuilder: (c, i) => const SizedBox(height: 12),
            itemBuilder: (c, i) {
              final session = controller.focusHistory[i];
              final dateStr = DateFormat(
                'MMM d, h:mm a',
              ).format(session.startTime);
              return GestureDetector(
                onTap: () => _showSessionDetails(session),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: session.isCompleted
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.orange.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          session.isCompleted
                              ? Icons.check_circle_outline
                              : Icons.timer_outlined,
                          color: session.isCompleted
                              ? Colors.green
                              : Colors.orange,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.taskTitle,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                            ),
                            Text(
                              dateStr,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.softText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${session.durationMinutes}m",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }

  void _showSessionDetails(FocusSession session) {
    final isCompleted = session.isCompleted;
    final dateStr = DateFormat('EEEE, MMMM d, y').format(session.startTime);
    final timeStr = DateFormat('h:mm a').format(session.startTime);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: (isCompleted ? Colors.green : Colors.orange).withValues(alpha: 
                  0.1,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted ? Icons.workspace_premium : Icons.timer_outlined,
                color: isCompleted ? Colors.green : Colors.orange,
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isCompleted ? "Focus Accomplished!" : "Session Interrupted",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              session.taskTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.softText,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.elevatedSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  _detailRow(Icons.calendar_today_rounded, "Date", dateStr),
                  Divider(height: 32, color: AppColors.borderLight),
                  _detailRow(Icons.access_time_rounded, "Start Time", timeStr),
                  Divider(height: 32, color: AppColors.borderLight),
                  _detailRow(
                    Icons.hourglass_bottom_rounded,
                    "Duration",
                    "${session.durationMinutes} minutes",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Got it",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: AppColors.softText, fontSize: 14)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: AppColors.darkText,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
