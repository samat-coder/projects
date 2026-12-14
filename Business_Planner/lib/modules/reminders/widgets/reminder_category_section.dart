import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/responsive.dart';
import '../../../app/widget/app_loading_indicator.dart';
import '../../../data/model/reminder_model.dart';
import '../../../data/model/reminder_category.dart';
import '../reminders_controller.dart';
import 'reminder_card.dart';
import 'reminder_dialog.dart';

class ReminderCategorySection extends StatelessWidget {
  final ReminderCategory category;
  
  const ReminderCategorySection({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final _controller = Get.find<ReminderController>();

    return Obx(() {
      final List<ReminderModel> items = _controller.remindersFor(category);
      final bool isLoading = _controller.isLoading.value;
      final bool isEnabled = _controller.isEnabled.value;

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.gap(18)),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(context.radius(24)),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: context.gap(44),
                  height: context.gap(44),
                  decoration: BoxDecoration(
                    color: category.softColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.2 : 1.0),
                    borderRadius: BorderRadius.circular(context.radius(14)),
                  ),
                  child: Icon(category.icon, color: category.accentColor, size: 22),
                ),
                SizedBox(width: context.gap(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        category.title,
                        style: TextStyle(
                          fontSize: context.scale(16),
                          fontWeight: FontWeight.w700,
                          color: theme.textTheme.titleMedium?.color,
                        ),
                      ),
                      SizedBox(height: context.gap(4)),
                      Text(
                        category.subtitle,
                        style: TextStyle(
                          fontSize: context.scale(12),
                          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: isEnabled ? () => ReminderDialog.show(context, category: category) : null,
                  icon: Icon(
                    Icons.add_circle_rounded,
                    color: isEnabled ? category.accentColor : theme.disabledColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: context.gap(14)),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: !isEnabled
                  ? _buildStateBox(context, message: 'Reminders are currently turned off.', icon: Icons.notifications_off_rounded)
                  : isLoading
                      ? const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: AppLoadingIndicator(size: 80))
                      : items.isEmpty
                          ? _buildStateBox(context, message: 'No reminders yet for this section.', icon: Icons.inbox_rounded)
                          : Column(
                              key: ValueKey<String>('${category.name}_list'),
                              children: items.map((r) => Padding(
                                padding: EdgeInsets.only(bottom: context.gap(12)),
                                child: ReminderCard(reminder: r),
                              )).toList(),
                            ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStateBox(BuildContext context, {required String message, required IconData icon}) {
    final theme = Theme.of(context);
    return Container(
      key: ValueKey<String>(message),
      width: double.infinity,
      padding: EdgeInsets.all(context.gap(16)),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(context.radius(18)),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: theme.disabledColor),
          SizedBox(width: context.gap(10)),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: context.scale(13),
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
