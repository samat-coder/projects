import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/view/event_details_view.dart';
import 'package:smart_assistent/view/add_reminder_view.dart';
import 'package:smart_assistent/bindings/reminder_binding.dart';
import 'package:smart_assistent/view_model/insights_view_model.dart';

class TaskListView extends StatelessWidget {
  final String title;
  final List<Reminder> tasks;
  final Color themeColor;
  final bool isMissedMode;
  final bool canEdit;

  TaskListView({
    super.key,
    required this.title,
    required this.tasks,
    required this.themeColor,
    this.isMissedMode = false,
    this.canEdit = true,
  });

  final controller = Get.find<InsightsViewModel>();

  @override
  Widget build(BuildContext context) {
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
          title,
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Obx(() {
        // Accessing length here ensures the observable is registered
        final bool isEmpty = tasks.isEmpty;
        return isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.assignment_turned_in_outlined,
                      size: 64,
                      color: themeColor.withValues(alpha: 0.2),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No items found here',
                      style: TextStyle(
                        color: AppColors.softText.withValues(alpha: 0.8),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.all(20),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final r = tasks[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: GestureDetector(
                      onTap: () => Get.to(
                        () => EventDetailsView(),
                        arguments: {'reminder': r, 'canEdit': canEdit},
                      ),
                      child: Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x05000000),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: themeColor.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                r.type == 'Task'
                                    ? Icons.check_circle_outline
                                    : Icons.calendar_today_outlined,
                                color: themeColor,
                                size: 24,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          r.title,
                                          style: TextStyle(
                                            color: AppColors.darkText,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${DateFormat('MMM dd').format(r.date)} • ${r.time}',
                                    style: TextStyle(
                                      color: AppColors.softText,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (r.type == 'Task'
                                            ? AppColors.primary
                                            : Colors.purple)
                                        .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color:
                                      (r.type == 'Task'
                                              ? AppColors.primary
                                              : Colors.purple)
                                          .withValues(alpha: 0.2),
                                ),
                              ),
                              child: Text(
                                r.type.toUpperCase(),
                                style: TextStyle(
                                  color: r.type == 'Task'
                                      ? AppColors.primary
                                      : Colors.purple,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            if (isMissedMode)
                              IconButton(
                                icon: Icon(
                                  Icons.schedule_outlined,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                                onPressed: () => Get.to(
                                  () => AddReminderView(),
                                  binding: ReminderBinding(),
                                  arguments: {'isEdit': true, 'reminder': r},
                                ),
                              )
                            else
                              Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.softText,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
      }),
    );
  }
}
