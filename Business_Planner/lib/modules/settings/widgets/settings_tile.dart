import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/responsive.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final VoidCallback? onTap;
  final ValueChanged<bool> onChanged;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    this.onTap,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.gap(4)),
        child: Row(
          children: <Widget>[
            Container(
              width: context.gap(48),
              height: context.gap(48),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(context.radius(14)),
              ),
              child: Icon(icon, color: iconColor, size: context.scale(22)),
            ),
            SizedBox(width: context.gap(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: context.scale(16),
                      fontWeight: FontWeight.w700,
                      color: theme.textTheme.titleMedium?.color,
                    ),
                  ),
                  SizedBox(height: context.gap(4)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: context.scale(13),
                      color: theme.textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null) ...<Widget>[
              SizedBox(width: context.gap(8)),
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              SizedBox(width: context.gap(4)),
            ],
            Switch(
              value: value,
              activeColor: theme.primaryColor,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
