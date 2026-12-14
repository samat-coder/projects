import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/responsive.dart';
import '../../../data/model/reminder_model.dart';
import '../../../data/model/reminder_category.dart';
import '../reminders_controller.dart';
import 'reminder_dialog.dart';

class ReminderCard extends StatelessWidget {
  final ReminderModel reminder;
  
  const ReminderCard({super.key, required this.reminder});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final _controller = Get.find<ReminderController>();
    final String timeLabel = _formatTime(reminder.hour, reminder.minute);
    
    return Obx(() {
      final bool isExpanded = _controller.expandedReminders[reminder.id] ?? false;
      
      return Container(
        decoration: BoxDecoration(
          color: reminder.category.softColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.15 : 0.6),
          borderRadius: BorderRadius.circular(context.radius(18)),
          border: Border.all(
            color: reminder.category.accentColor.withValues(alpha: 0.16),
          ),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: () => _controller.expandedReminders[reminder.id] = !isExpanded,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: EdgeInsets.all(context.gap(14)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        reminder.title,
                        style: TextStyle(
                          fontSize: context.scale(15),
                          fontWeight: FontWeight.w700,
                          color: theme.textTheme.titleMedium?.color,
                        ),
                      ),
                    ),
                    Switch(
                      value: reminder.isEnabled,
                      activeColor: theme.primaryColor,
                      onChanged: (bool value) async {
                        try {
                          await _controller.toggleReminder(reminder, value);
                        } catch (_) {}
                      },
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: reminder.category.accentColor,
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded)
              Padding(
                padding: EdgeInsets.fromLTRB(context.gap(14), 0, context.gap(14), context.gap(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1),
                    SizedBox(height: context.gap(12)),
                    Text(
                      _stripMarkdown(reminder.description),
                      style: TextStyle(
                        fontSize: context.scale(13),
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: context.gap(16)),
                    Wrap(
                      spacing: context.gap(8),
                      runSpacing: context.gap(8),
                      children: [
                        _buildChip(context, icon: Icons.schedule_rounded, label: timeLabel),
                        _buildChip(
                          context, 
                          icon: Icons.calendar_today_rounded, 
                          label: _formatDate(reminder.dueDate ?? reminder.createdAt),
                        ),
                      ],
                    ),
                    SizedBox(height: context.gap(16)),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => ReminderDialog.show(context, category: reminder.category, reminder: reminder),
                            icon: const Icon(Icons.edit_rounded, size: 16),
                            label: const Text('Edit'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primaryColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.25 : 0.1),
                              foregroundColor: theme.brightness == Brightness.dark ? Colors.white : theme.primaryColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              try {
                                await _controller.deleteReminder(reminder);
                              } catch (_) {}
                            },
                            icon: const Icon(Icons.delete_outline_rounded, size: 16),
                            label: const Text('Delete'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: (theme.brightness == Brightness.dark ? Colors.redAccent : const Color(0xFFC62828)).withValues(alpha: theme.brightness == Brightness.dark ? 0.25 : 0.1),
                              foregroundColor: theme.brightness == Brightness.dark ? Colors.redAccent : const Color(0xFFC62828),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildChip(BuildContext context, {required IconData icon, required String label}) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: context.gap(10), vertical: context.gap(7)),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(context.radius(12)),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: theme.primaryColor),
          SizedBox(width: context.gap(6)),
          Text(
            label,
            style: TextStyle(
              fontSize: context.scale(12),
              color: theme.textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int hour, int minute) {
    final TimeOfDay time = TimeOfDay(hour: hour, minute: minute);
    final String hourLabel = ((time.hourOfPeriod == 0) ? 12 : time.hourOfPeriod).toString();
    final String minuteLabel = time.minute.toString().padLeft(2, '0');
    final String period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourLabel:$minuteLabel $period';
  }

  String _formatDate(DateTime date) {
    final List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _stripMarkdown(String text) {
    return text
        .replaceAll(RegExp(r'#+\s*'), '')
        .replaceAll(RegExp(r'\*\*'), '')
        .replaceAll(RegExp(r'\*'), '')
        .replaceAll(RegExp(r'_+'), '')
        .replaceAll(RegExp(r'`+'), '')
        .trim();
  }
}
