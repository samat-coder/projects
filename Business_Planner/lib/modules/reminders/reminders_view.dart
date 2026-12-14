import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/responsive.dart';
import '../../app/widget/screen_top_bar.dart';
import '../../data/model/reminder_category.dart';
import 'widgets/reminder_master_card.dart';
import 'widgets/reminder_category_section.dart';

class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(context.inset(), context.gap(20), context.inset(), 0),
              child: ScreenTopBar(
                title: 'Smart Business Reminders',
                onBack: () => Get.back(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(context.inset(), context.gap(18), context.inset(), context.gap(28)),
                child: ResponsiveWrap(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const ReminderMasterCard(),
                      SizedBox(height: context.gap(18)),
                      ...ReminderCategory.values.map(
                        (ReminderCategory category) => Padding(
                          padding: EdgeInsets.only(bottom: context.gap(16)),
                          child: ReminderCategorySection(category: category),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
