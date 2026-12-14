import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/responsive.dart';
import '../../../app/widget/screen_top_bar.dart';
import '../../notifications/notifications_controller.dart';
import '../../../data/model/market_alert_model.dart';

class MarketAlertsScreen extends StatelessWidget {
  MarketAlertsScreen({super.key});

  final MarketAlertController _controller = Get.find<MarketAlertController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? theme.scaffoldBackgroundColor : const Color(0xFFF0F2F8),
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
                title: 'Market Alerts',
                onBack: () => Get.back(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  context.inset(),
                  context.gap(18),
                  context.inset(),
                  context.gap(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _buildMasterCard(context),
                    SizedBox(height: context.gap(24)),
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        'YOUR BUSINESSES',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: Color(0xFF7A849A),
                        ),
                      ),
                    ),
                    Obx(() {
                      if (!_controller.isEnabled.value) {
                        return _buildDisabledBox(
                          context,
                          message: '🔕 Market Alerts are completely OFF',
                        );
                      }

                      if (_controller.businessToggles.isEmpty) {
                        return _buildDisabledBox(
                          context,
                          message: '💡 No businesses found. Create a plan first.',
                        );
                      }

                      return Column(
                        children: _controller.businessToggles.entries.map((entry) {
                          final String businessName = entry.key;
                          final bool isBusinessEnabled = entry.value;
                          final alerts = _controller.todaysAlerts[businessName];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildBusinessAlertCard(
                              context,
                              businessName: businessName,
                              isEnabled: isBusinessEnabled,
                              alerts: alerts,
                            ),
                          );
                        }).toList(),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMasterCard(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(
      () => Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.gap(18)),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(context.radius(24)),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: context.gap(48),
              height: context.gap(48),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3DE),
                borderRadius: BorderRadius.circular(context.radius(16)),
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                color: Color(0xFF3B6D11),
              ),
            ),
            SizedBox(width: context.gap(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Alert System',
                    style: TextStyle(
                      fontSize: context.scale(17),
                      fontWeight: FontWeight.w700,
                      color: theme.textTheme.titleLarge?.color,
                    ),
                  ),
                  SizedBox(height: context.gap(4)),
                  Text(
                    _controller.isEnabled.value
                        ? 'Receiving hourly market intelligence.'
                        : 'Turn on to receive competitor & price alerts.',
                    style: TextStyle(
                      fontSize: context.scale(13),
                      color: const Color(0xFF667085),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: _controller.isEnabled.value,
              activeColor: theme.primaryColor,
              onChanged: (bool value) async {
                await _controller.toggle(value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessAlertCard(
    BuildContext context, {
    required String businessName,
    required bool isEnabled,
    List<MarketAlert>? alerts,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final bool isExpanded = _controller.expandedBusinesses[businessName] ?? false;
      
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.dividerColor),
          boxShadow: isDark ? [] : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: isEnabled ? () => _controller.expandedBusinesses[businessName] = !isExpanded : null,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.business_center_rounded,
                        color: theme.primaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        businessName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Switch(
                      value: isEnabled,
                      activeColor: theme.primaryColor,
                      onChanged: (val) => _controller.toggleBusiness(businessName, val),
                    ),
                    if (isEnabled) ...[
                      const SizedBox(width: 8),
                      Icon(
                        isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: theme.primaryColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            if (isEnabled && isExpanded) ...[
              if (alerts != null && alerts.isNotEmpty) ...[
                const Divider(height: 1),
                ...alerts.map((alert) {
                  final priorityColor = _getAlertColor(alert.priority);
                  final Color bgColor = isDark 
                      ? priorityColor.withValues(alpha: 0.15)
                      : priorityColor.withValues(alpha: 0.08);
                  
                  final Color textColor = isDark ? Colors.white : theme.textTheme.bodyLarge?.color ?? Colors.black87;
                  final Color accentColor = priorityColor;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border(
                        
                        bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.1)),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              alert.title.toLowerCase().contains('competition') 
                                  ? Icons.radar_rounded 
                                  : alert.title.toLowerCase().contains('discount') 
                                      ? Icons.local_offer_rounded 
                                      : Icons.trending_up_rounded,
                              size: 16,
                              color: accentColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              alert.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _stripMarkdown(alert.message),
                          style: TextStyle(
                            fontSize: 13,
                            color: textColor.withValues(alpha: 0.9),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ] else ...[
                const Divider(height: 1),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Fetching latest English market insights...',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      );
    });
  }

  String _stripMarkdown(String text) {
    return text
        .replaceAll(RegExp(r'#+\s*'), '') // Remove headers (#)
        .replaceAll(RegExp(r'\*\*'), '')   // Remove bold (**)
        .replaceAll(RegExp(r'\*'), '')     // Remove italic/bullets (*)
        .replaceAll(RegExp(r'_+'), '')    // Remove underline (_)
        .replaceAll(RegExp(r'`+'), '')    // Remove code blocks (`)
        .trim();
  }

  Widget _buildDisabledBox(BuildContext context, {required String message}) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(
            color: Color(0xFF7A849A),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Color _getAlertColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFEF4444); // Red
      case 'medium':
        return const Color(0xFFF59E0B); // Orange
      case 'low':
        return const Color(0xFF10B981); // Green
      default:
        return const Color(0xFF10B981);
    }
  }
}
