import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/responsive.dart';
import '../../app/widget/screen_top_bar.dart';
import '../notifications/notifications_controller.dart';
import '../reminders/reminders_controller.dart';
import 'settings_controller.dart';
import 'widgets/settings_tile.dart';
import '../notifications/notifications_view.dart' show NotificationsSection;
import '../home/widget/banner_ad_widget.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SettingsController settingsController = Get.find<SettingsController>();
    final ReminderController reminderController = Get.find<ReminderController>();
    final MarketAlertController marketAlertController = Get.find<MarketAlertController>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(context.inset(), context.gap(16), context.inset(), context.gap(32)),
                child: ResponsiveWrap(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ScreenTopBar(title: 'Settings', onBack: () => _handleBack()),
                      SizedBox(height: context.gap(20)),
                      _buildNotificationCard(
                        reminderController: reminderController,
                        marketAlertController: marketAlertController,
                      ),
                      SizedBox(height: context.gap(20)),
                      _buildAppearanceCard(settingsController),
                    ],
                  ),
                ),
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard({
    required ReminderController reminderController,
    required MarketAlertController marketAlertController,
  }) {
    final ThemeData theme = Theme.of(Get.context!);
    return Container(
      padding: EdgeInsets.all(Get.context!.gap(20)),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Get.context!.radius(28)),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.notifications, size: 18, color: theme.textTheme.bodyMedium?.color),
              const SizedBox(width: 10),
              Text(
                'Notifications',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: theme.textTheme.titleMedium?.color),
              ),
            ],
          ),
          SizedBox(height: Get.context!.gap(18)),
          Obx(
            () => SettingsTile(
              icon: Icons.access_time,
              iconBg: const Color(0xFFE6F1FB),
              iconColor: const Color(0xFF185FA5),
              title: 'Business Reminders',
              subtitle: 'Daily, expense, goal, and AI smart alerts',
              value: reminderController.isEnabled.value,
              onTap: () => Get.toNamed('/reminders'),
              onChanged: (bool value) async {
                await reminderController.toggleMaster(value);
              },
            ),
          ),
          _buildDivider(),
          Obx(
            () => SettingsTile(
              icon: Icons.bar_chart,
              iconBg: const Color(0xFFEAF3DE),
              iconColor: const Color(0xFF3B6D11),
              title: 'Market Alerts',
              subtitle: 'Competitor and demand changes',
              value: marketAlertController.isEnabled.value,
              onTap: () => Get.toNamed('/notifications', arguments: NotificationsSection.marketAlerts),
              onChanged: (bool value) async {
                await marketAlertController.toggle(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceCard(SettingsController controller) {
    final ThemeData theme = Theme.of(Get.context!);
    return Container(
      padding: EdgeInsets.all(Get.context!.gap(20)),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Get.context!.radius(28)),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Appearance',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: theme.textTheme.titleMedium?.color),
            ),
            SizedBox(height: Get.context!.gap(18)),
            SettingsTile(
              icon: controller.isDarkMode.value ? Icons.dark_mode : Icons.light_mode,
              iconBg: const Color(0xFFFFF4E1),
              iconColor: const Color(0xFFF0A202),
              title: 'Dark Mode',
              subtitle: 'Switch your visual theme',
              value: controller.isDarkMode.value,
              onChanged: controller.toggleDarkMode,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    final ThemeData theme = Theme.of(Get.context!);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Divider(height: 1, color: theme.dividerColor),
    );
  }

  void _handleBack() {
    if (Get.key.currentState?.canPop() ?? false) {
      Get.back();
    } else {
      Get.offAllNamed('/home');
    }
  }
}
