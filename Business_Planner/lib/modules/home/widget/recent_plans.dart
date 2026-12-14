import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/responsive.dart';
import '../home_controller.dart';
import '../../../data/model/plan_model.dart';

class RecentPlans extends GetView<HomeController> {
  const RecentPlans({super.key, this.items});

  final List<BusinessPlanReport>? items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      // Ensure we always have an observable access to avoid GetX errors
      controller.savedPlans.length; 
      
      final list = items ?? controller.savedPlans;
      
      if (list.isEmpty) {
        return Container(
          padding: EdgeInsets.all(context.gap(24)),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            children: [
              Icon(Icons.description_outlined, color: theme.dividerColor, size: context.scale(48)),
              SizedBox(height: context.gap(12)),
              Text(
                'No plans created yet.',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        );
      }

      return Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.dividerColor),
          boxShadow: isDark ? [] : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: List.generate(
            list.length,
            (index) => Column(
              children: [
                PlanTile(report: list[index]),
                if (index != list.length - 1)
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: context.gap(18)),
                    height: 1,
                    color: theme.dividerColor,
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class PlanTile extends GetView<HomeController> {
  const PlanTile({super.key, required this.report});

  final BusinessPlanReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = report.businessName.toLowerCase();
    IconData icon = Icons.business_center_outlined;
    Color tint = theme.primaryColor.withValues(alpha: 0.1);
    Color iconColor = theme.primaryColor;

    if (t.contains('salon')) {
      icon = Icons.storefront_outlined;
      tint = const Color(0xFF7762FF).withValues(alpha: 0.1);
      iconColor = const Color(0xFF7762FF);
    } else if (t.contains('food')) {
      icon = Icons.lunch_dining_outlined;
      tint = const Color(0xFFD89C34).withValues(alpha: 0.1);
      iconColor = const Color(0xFFD89C34);
    } else if (t.contains('jewelry')) {
      icon = Icons.diamond_outlined;
      tint = const Color(0xFFFF5252).withValues(alpha: 0.1);
      iconColor = const Color(0xFFFF5252);
    }

    return InkWell(
      onTap: () => controller.openPlan(report),
      borderRadius: BorderRadius.circular(24),
        child: Padding(
        padding: EdgeInsets.all(context.gap(14)),
        child: Row(
          children: [
            Container(
              width: context.gap(50),
              height: context.gap(50),
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(context.radius(16)),
              ),
              child: Icon(icon, color: iconColor, size: context.scale(24)),
            ),
            SizedBox(width: context.gap(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.businessName,
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: context.scale(16), fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: context.gap(4)),
                  Row(
                    children: [
                      Icon(
                        _getSubtitleIcon(report),
                        size: context.scale(12),
                        color: theme.textTheme.labelSmall?.color,
                      ),
                      SizedBox(width: context.gap(6)),
                      Expanded(
                        child: Text(
                          _getSubtitleText(report),
                          style: theme.textTheme.labelSmall?.copyWith(fontSize: context.scale(12)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Delete Button
            IconButton(
              onPressed: () => _showDeleteDialog(context),
              icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFFEF4444)),
              style: IconButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(36, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            
            SizedBox(width: context.gap(4)),
            
            Container(
              width: context.gap(36),
              height: context.gap(36),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(context.radius(12)),
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: context.scale(18),
                color: theme.textTheme.labelSmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getSubtitleIcon(BusinessPlanReport report) {
    if (report.sections.keys.any((k) => k.contains('Competitors'))) {
      return Icons.group_outlined;
    }
    return Icons.calendar_today_outlined;
  }

  String _getSubtitleText(BusinessPlanReport report) {
    final compKey = report.sections.keys.firstWhere(
      (k) => k.contains('Competitors'),
      orElse: () => '',
    );

    if (compKey.isNotEmpty) {
      final value = report.sections[compKey] ?? '';
      if (value.isNotEmpty) return value;
    }

    return 'Business Plan';
  }

  void _showDeleteDialog(BuildContext context) {
    final theme = Theme.of(context);
    Get.dialog(
      AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Delete Plan?', style: theme.textTheme.titleLarge),
        content: Text('Are you sure you want to delete "${report.businessName}"?', style: theme.textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: theme.textTheme.bodyMedium),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deletePlan(report.businessName);
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
