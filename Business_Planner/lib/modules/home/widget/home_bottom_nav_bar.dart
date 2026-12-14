import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/responsive.dart';

class HomeBottomNavBar extends StatelessWidget {
  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.onCenterTap,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onCenterTap;

  void _onItemTap(int index) {
    switch (index) {
      case 0:
        Get.offAllNamed('/home');
        break;

      case 1:
        Get.toNamed('/my-plan');
        break;

      case 2:
        Get.toNamed('/business-analytics');
        break;

      case 3:
        Get.toNamed('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isTabletLayout = MediaQuery.sizeOf(context).width >= 600;
    final inset = context.inset(8, 12, 16);
    final centerGap = isTabletLayout ? context.gap(96) : context.gap(74);
    final buttonSize = isTabletLayout ? context.gap(58) : context.gap(50);

    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.pie_chart_outline_rounded, 'My Plan'),
      (Icons.bar_chart_rounded, 'Analytics'),
      (Icons.settings_rounded, 'Settings'),
    ];

    return Container(
      margin: EdgeInsets.all(inset * 0.4),
      padding: EdgeInsets.all(context.gap(10)),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
        boxShadow: isDark
            ? []
            : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    2,
                        (index) => _NavItem(
                      icon: items[index].$1,
                      label: items[index].$2,
                      selected: currentIndex == index,
                      onTap: () => onSelect(index)
                    ),
                  ),
                ),
              ),

              SizedBox(width: centerGap),

              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    2,
                        (offset) {
                      final index = offset + 2;

                      return _NavItem(
                        icon: items[index].$1,
                        label: items[index].$2,
                        selected: currentIndex == index,
                        onTap: () => onSelect(index),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),

          /// CENTER CREATE PLAN BUTTON
          GestureDetector(
            onTap: () {
              Get.toNamed('/create-plan');
            },
            child: Container(
              width: buttonSize,
              height: buttonSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.primaryColor,
                boxShadow: [
                  BoxShadow(
                    color: theme.primaryColor.withValues(alpha: 0.35),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: context.scale(24),
              color: selected
                  ? theme.primaryColor
                  : theme.textTheme.labelMedium?.color,
            ),

            SizedBox(height: context.gap(4)),

            Text(
              label,
              style: TextStyle(
                fontSize: context.scale(11),
                fontWeight:
                selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? theme.primaryColor
                    : theme.textTheme.labelMedium?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
