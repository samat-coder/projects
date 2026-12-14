import 'package:flutter/material.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/theme/responsive_layout.dart';

class BottomNavbarView extends StatelessWidget {
  const BottomNavbarView({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final maxWidth = ResponsiveLayout.maxContentWidth(width);

    return SizedBox(
      height: 78 + bottomPadding,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: maxWidth,
          child: Container(
            height: 78 + bottomPadding,
            padding: EdgeInsets.fromLTRB(10, 8, 10, bottomPadding),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.borderLight)),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: AppColors.softShadow,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _navItem(Icons.calendar_today_rounded, 'Today', 0),
                ),
                Expanded(
                  child: _navItem(Icons.event_note_rounded, 'Planner', 1),
                ),
                Expanded(child: _navItem(Icons.insights_rounded, 'Insight', 2)),
                Expanded(
                  child: _navItem(Icons.auto_awesome_rounded, 'AI Chat', 3),
                ),
                Expanded(
                  child: _navItem(Icons.person_outline_rounded, 'Profile', 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final active = selectedIndex == index;
    final color = active ? AppColors.primary : AppColors.softText;

    return InkWell(
      onTap: () => onItemSelected(index),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: active ? color : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
