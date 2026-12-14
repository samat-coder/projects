import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/responsive.dart';
import '../../../data/model/reminder_model.dart';
import '../../../data/model/reminder_category.dart';
import '../reminders_controller.dart';

class ReminderDialog {
  static Future<void> show(
    BuildContext context, {
    required ReminderCategory category,
    ReminderModel? reminder,
  }) async {
    final theme = Theme.of(context);
    final _controller = Get.find<ReminderController>();
    
    final TextEditingController titleController = TextEditingController(text: reminder?.title ?? '');
    final TextEditingController descriptionController = TextEditingController(text: reminder?.description ?? '');
    
    final Rx<TimeOfDay> selectedTime = Rx<TimeOfDay>(
      TimeOfDay(hour: reminder?.hour ?? 9, minute: reminder?.minute ?? 0),
    );
    final Rx<DateTime> selectedDate = Rx<DateTime>(reminder?.dueDate ?? DateTime.now());

    await Get.bottomSheet<void>(
      Container(
        padding: EdgeInsets.fromLTRB(context.gap(18), context.gap(18), context.gap(18), context.gap(24)),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(context.radius(26))),
          border: Border.all(color: theme.dividerColor),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: context.gap(16)),
                Text(
                  reminder == null ? 'Add Reminder' : 'Edit Reminder',
                  style: TextStyle(
                    fontSize: context.scale(18),
                    fontWeight: FontWeight.w700,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                SizedBox(height: context.gap(16)),
                TextField(
                  controller: titleController,
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  decoration: InputDecoration(
                    labelText: 'Title',
                    labelStyle: TextStyle(color: theme.textTheme.bodyMedium?.color),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                SizedBox(height: context.gap(12)),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  decoration: InputDecoration(
                    labelText: 'Description',
                    labelStyle: TextStyle(color: theme.textTheme.bodyMedium?.color),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                SizedBox(height: context.gap(12)),
                Obx(
                  () => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Reminder time', style: TextStyle(color: theme.textTheme.titleMedium?.color)),
                    subtitle: Text(
                      _formatTime(selectedTime.value.hour, selectedTime.value.minute),
                      style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold),
                    ),
                    trailing: Icon(Icons.access_time_rounded, color: theme.primaryColor),
                    onTap: () async {
                      try {
                        final TimeOfDay? picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime.value,
                        );
                        if (picked != null) selectedTime.value = picked;
                      } catch (_) {}
                    },
                  ),
                ),
                Obx(
                  () => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Reminder date', style: TextStyle(color: theme.textTheme.titleMedium?.color)),
                    subtitle: Text(
                      _formatDate(selectedDate.value),
                      style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold),
                    ),
                    trailing: Icon(Icons.calendar_today_rounded, color: theme.primaryColor),
                    onTap: () async {
                      try {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate.value,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) selectedDate.value = picked;
                      } catch (_) {}
                    },
                  ),
                ),
                SizedBox(height: context.gap(10)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        final String title = titleController.text.trim();
                        final String description = descriptionController.text.trim();
                        if (title.isEmpty || description.isEmpty) {
                          Get.snackbar(
                            'Required',
                            'Please enter both title and description.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: theme.cardColor,
                            colorText: theme.textTheme.bodyLarge?.color,
                          );
                          return;
                        }

                        if (reminder == null) {
                          await _controller.createReminder(
                            category: category,
                            title: title,
                            description: description,
                            time: selectedTime.value,
                            dueDate: selectedDate.value,
                          );
                        } else {
                          await _controller.updateReminder(
                            reminder: reminder,
                            title: title,
                            description: description,
                            time: selectedTime.value,
                            dueDate: selectedDate.value,
                          );
                        }

                        Get.back<void>();
                        Get.snackbar(
                          'Saved',
                          reminder == null ? 'Reminder created successfully.' : 'Reminder updated successfully.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: theme.cardColor,
                          colorText: theme.textTheme.bodyLarge?.color,
                        );
                      } catch (_) {}
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: category.accentColor,
                      padding: EdgeInsets.symmetric(vertical: context.gap(14)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      reminder == null ? 'Create Reminder' : 'Save Changes',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  static String _formatTime(int hour, int minute) {
    final TimeOfDay time = TimeOfDay(hour: hour, minute: minute);
    final String hourLabel = ((time.hourOfPeriod == 0) ? 12 : time.hourOfPeriod).toString();
    final String minuteLabel = time.minute.toString().padLeft(2, '0');
    final String period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourLabel:$minuteLabel $period';
  }

  static String _formatDate(DateTime date) {
    final List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
