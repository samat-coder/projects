import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/responsive.dart';
import '../../app/widget/screen_top_bar.dart';
import 'notifications_controller.dart';
import '../reminders/reminders_controller.dart';
import 'widgets/business_alert_card.dart';

enum NotificationsSection {
  businessReminders,
  marketAlerts,
}

class NotificationsView extends StatefulWidget {
  const NotificationsView({
    super.key,
    required this.section,
  });

  final NotificationsSection section;

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  final ReminderController _reminderController = Get.find<ReminderController>();

  final MarketAlertController _marketAlertController =
  Get.find<MarketAlertController>();

  @override
  void initState() {
    super.initState();
  }

  /// Builds a single notifications detail screen for the selected feature.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.inset(),
                context.gap(20),
                context.inset(),
                0,
              ),
              child: ScreenTopBar(
                title: _screenTitle,
                onBack: () => Get.back(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  context.inset(),
                  context.gap(20),
                  context.inset(),
                  context.gap(32),
                ),
                child: ResponsiveWrap(
                  child: Column(
                    children: <Widget>[
                      switch (widget.section) {
                        NotificationsSection.businessReminders =>
                            _buildBusinessReminderSection(),
                        NotificationsSection.marketAlerts => _buildMarketAlertSection(),
                      },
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

  /// Returns the screen title for the current detail section.
  String get _screenTitle {
    return switch (widget.section) {
      NotificationsSection.businessReminders => 'Business Reminders',
      NotificationsSection.marketAlerts => 'Market Alerts',
    };
  }

  /// Builds the business reminders section and its animated content.
  Widget _buildBusinessReminderSection() {
    return _buildSectionShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Obx(
                () =>
                _buildSectionHeader(
                  icon: Icons.access_time,
                  iconColor: const Color(0xFF185FA5),
                  title: 'Smart Business Reminders',
                  value: _reminderController.isEnabled.value,
                  onChanged: (bool value) async {
                    try {
                      await _reminderController.toggleMaster(value);
                      // _showToggleSnackbar(
                      //   feature: 'Business Reminders',
                      //   value: value,
                      // );
                    } catch (_) {}
                  },
                ),
          ),
          const SizedBox(height: 16),
          Obx(
                () =>
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: _reminderController.isEnabled.value
                      ? Column(
                    key: const ValueKey<String>('reminder_center_on'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _buildDisabledBox(
                        key: const ValueKey<String>('smart_reminders_info'),
                        message:
                        'Your new reminder center now manages daily, expense, goal, and AI reminders in one place.',
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Get.toNamed('/reminders'),
                          icon: const Icon(Icons.open_in_new_rounded),
                          label: const Text('Open Smart Reminder Center'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF185FA5),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  )
                      : _buildDisabledBox(
                    key: const ValueKey<String>('reminders_off'),
                    message: '🔕 Business Reminders are OFF',
                  ),
                ),
          ),
        ],
      ),
    );
  }

  /// Builds the market alerts section with individual business cards and inline alerts.
  Widget _buildMarketAlertSection() {
    final theme = Theme.of(context);
    return Column(
      children: [
        _buildSectionShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Obx(
                    () =>
                    _buildSectionHeader(
                      icon: Icons.bar_chart,
                      iconColor: const Color(0xFF3B6D11),
                      title: 'Market Alerts',
                      value: _marketAlertController.isEnabled.value,
                      onChanged: (bool value) async {
                        try {
                          await _marketAlertController.toggle(value);
                        } catch (_) {}
                      },
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Receive business-specific updates and local market trends every 3 hours.',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8) ?? const Color(0xFF7A849A),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Obx(() {
          if (!_marketAlertController.isEnabled.value) {
            return _buildDisabledBox(
              key: const ValueKey<String>('market_off'),
              message: '🔕 Market Alerts are completely OFF',
            );
          }

          if (_marketAlertController.businessToggles.isEmpty) {
            return _buildDisabledBox(
              key: const ValueKey<String>('no_businesses'),
              message: '💡 No businesses found. Create a business plan to start receiving alerts.',
            );
          }

          return Column(
            children: _marketAlertController.businessToggles.entries.map((
                entry) {
              final String businessName = entry.key;
              final bool isBusinessEnabled = entry.value;
              final alerts = _marketAlertController.todaysAlerts[businessName];

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: BusinessAlertCard(
                  businessName: businessName,
                  isEnabled: isBusinessEnabled,
                  alerts: alerts,
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }



  /// Builds the white section shell used by each individual screen.
  Widget _buildSectionShell({
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Get.context!.gap(20)),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Get.context!.radius(24)),
        border: Border.all(color: theme.dividerColor),
      ),
      child: child,
    );
  }

  /// Builds a shared section header with icon, title, and toggle switch.
  Widget _buildSectionHeader({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Icon(icon, color: iconColor, size: 22),
        SizedBox(width: Get.context!.gap(10)),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: Get.context!.scale(17),
              color: theme.textTheme.titleLarge?.color ?? const Color(0xFF1F2D3D),
            ),
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: const Color(0xFF4CAF6E),
          onChanged: onChanged,
        ),
      ],
    );
  }

  /// Builds one business reminder time card.
  Widget _buildReminderTimeCard({
    required String emoji,
    required String time,
    required String label,
    required String message,
    required Color backgroundColor,
  }) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Get.context!.gap(16)),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? theme.cardColor : backgroundColor,
        borderRadius: BorderRadius.circular(Get.context!.radius(18)),
        border: theme.brightness == Brightness.dark ? Border.all(color: theme.dividerColor) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(emoji, style: const TextStyle(fontSize: 22)),
          SizedBox(width: Get.context!.gap(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  time,
                  style: TextStyle(
                    fontSize: Get.context!.scale(15),
                    fontWeight: FontWeight.w700,
                    color: theme.textTheme.titleLarge?.color ?? const Color(0xFF1F2D3D),
                  ),
                ),
                SizedBox(height: Get.context!.gap(4)),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: Get.context!.scale(14),
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.bodyLarge?.color ?? const Color(0xFF1F2D3D),
                  ),
                ),
                SizedBox(height: Get.context!.gap(4)),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: Get.context!.scale(13),
                    color: theme.textTheme.bodyMedium?.color ?? const Color(0xFF667085),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the disabled grey info box used when a feature is off.
  Widget _buildDisabledBox({
    required Key key,
    required String message,
  }) {
    final theme = Theme.of(context);
    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.all(Get.context!.gap(16)),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? const Color(0xFF1E293B) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(Get.context!.radius(18)),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: theme.textTheme.bodyMedium?.color ?? const Color(0xFF616161),
          fontSize: Get.context!.scale(14),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// Builds a static market alert information card.
  Widget _buildMarketInfoCard({
    required String emoji,
    required String title,
    required String subtitle,
    required Color backgroundColor,
    required Color borderColor,
  }) {
    final theme = Theme.of(context);
    return Container(
        width: double.infinity,
        padding: EdgeInsets.all(Get.context!.gap(16)),
        decoration: BoxDecoration(
          color: theme.brightness == Brightness.dark ? theme.cardColor : backgroundColor,
          borderRadius: BorderRadius.circular(Get.context!.radius(18)),
          border: Border.all(color: theme.brightness == Brightness.dark ? theme.dividerColor : borderColor),
        ),
        child: Row(
            children: <Widget>[
              Text(emoji, style: const TextStyle(fontSize: 22)),
              SizedBox(width: Get.context!.gap(12)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: Get.context!.scale(14),
                      color: theme.textTheme.titleLarge?.color ?? const Color(0xFF1F2D3D),
                    ),
                  ),
                  SizedBox(height: Get.context!.gap(4)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: theme.textTheme.bodyMedium?.color ?? const Color(0xFF667085),
                      fontSize: Get.context!.scale(13),
                    ),
                  ),
                ],
              )
            ]));
  }}
