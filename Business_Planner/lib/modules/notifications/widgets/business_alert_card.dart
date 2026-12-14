import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/model/market_alert_model.dart';
import '../notifications_controller.dart';

class BusinessAlertCard extends StatelessWidget {
  final String businessName;
  final bool isEnabled;
  final List<MarketAlert>? alerts;

  const BusinessAlertCard({
    super.key,
    required this.businessName,
    required this.isEnabled,
    this.alerts,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final marketAlertController = Get.find<MarketAlertController>();

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.business_center_rounded, color: theme.primaryColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    businessName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.textTheme.titleLarge?.color,
                    ),
                  ),
                ),
                Switch(
                  value: isEnabled,
                  activeThumbColor: const Color(0xFF4CAF6E),
                  onChanged: (val) => marketAlertController.toggleBusiness(businessName, val),
                ),
                if (isEnabled) ...[
                  const SizedBox(width: 4),
                  Obx(() {
                    final isExpanded = marketAlertController.expandedBusinesses[businessName] ?? false;
                    return IconButton(
                      icon: AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: theme.primaryColor,
                          size: 24,
                        ),
                      ),
                      onPressed: () {
                        final currentVal = marketAlertController.expandedBusinesses[businessName] ?? false;
                        marketAlertController.expandedBusinesses[businessName] = !currentVal;
                      },
                    );
                  }),
                ],
              ],
            ),
          ),
          Obx(() {
            final isExpanded = marketAlertController.expandedBusinesses[businessName] ?? false;
            if (!isEnabled || !isExpanded) {
              return const SizedBox.shrink();
            }

            if (alerts == null || alerts!.isEmpty) {
              return Column(
                children: [
                  Divider(height: 1, color: theme.dividerColor),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.hourglass_empty_rounded,
                          size: 16,
                          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Checking for new alerts every 3 hours...',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: [
                Divider(height: 1, color: theme.dividerColor),
                ...alerts!.map((alert) {
                  final bool isHighPriority = alert.priority == 'high';
                  
                  final Color priorityBgColor = isDark
                      ? (isHighPriority
                          ? const Color(0xFF7C2D12).withValues(alpha: 0.25)
                          : const Color(0xFF064E3B).withValues(alpha: 0.25))
                      : (isHighPriority
                          ? const Color(0xFFFFF3E0).withValues(alpha: 0.4)
                          : const Color(0xFFE8F5E9).withValues(alpha: 0.4));

                  final Color priorityTextColor = isDark
                      ? (isHighPriority ? const Color(0xFFFFB74D) : const Color(0xFF81C784))
                      : (isHighPriority ? const Color(0xFFE65100) : const Color(0xFF2E7D32));

                  final IconData alertIcon = alert.title.toLowerCase().contains('competition')
                      ? Icons.radar_rounded
                      : alert.title.toLowerCase().contains('discount')
                          ? Icons.local_offer_rounded
                          : Icons.trending_up_rounded;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: priorityBgColor,
                      border: Border(
                        bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5)),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              alertIcon,
                              size: 18,
                              color: priorityTextColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                alert.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: priorityTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          alert.message,
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.9),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }
}
