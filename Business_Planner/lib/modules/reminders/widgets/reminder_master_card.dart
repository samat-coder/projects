import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/responsive.dart';
import '../../../data/model/reminder_category.dart';
import '../../../data/service/notification_service.dart';
import '../reminders_controller.dart';

class ReminderMasterCard extends StatelessWidget {
  const ReminderMasterCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final _controller = Get.find<ReminderController>();

    return Obx(
      () => Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.gap(18)),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(context.radius(24)),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          children: [
            Row(
              children: <Widget>[
                Container(
                  width: context.gap(48),
                  height: context.gap(48),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(context.radius(16)),
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    color: theme.primaryColor,
                  ),
                ),
                SizedBox(width: context.gap(14)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Reminder System',
                        style: TextStyle(
                          fontSize: context.scale(17),
                          fontWeight: FontWeight.w700,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                      SizedBox(height: context.gap(4)),
                      Text(
                        _controller.isEnabled.value
                            ? 'Daily, expense, goal, and AI reminders are active.'
                            : 'Turn reminders on to restore your scheduled alerts.',
                        style: TextStyle(
                          fontSize: context.scale(13),
                          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _controller.isEnabled.value,
                  activeColor: theme.primaryColor,
                  onChanged: (bool value) async {
                    try {
                      await _controller.toggleMaster(value);
                    } catch (_) {}
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
