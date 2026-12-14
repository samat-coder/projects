import 'package:flutter/cupertino.dart';

class HomeModel {
  final String userName;
  final String userEmail;
  final List<QuickTool> quickTools;
  final List<ActivityItem> activities;
  final List<RecentPlan> recentPlans;

  HomeModel({
    required this.userName,
    required this.userEmail,
    required this.quickTools,
    required this.activities,
    required this.recentPlans,
  });
}

class QuickTool {
  final String title;
  final String iconPath;
  final String? route;

  QuickTool({
    required this.title,
    required this.iconPath,
    this.route,
  });
}

class QuickToolData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;

  const QuickToolData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
  });
}

class ActivityData {
  final String value;
  final String label;
  final Color lineColor;
  final Color tint;
  final IconData icon;

  const ActivityData({
    required this.value,
    required this.label,
    required this.lineColor,
    required this.tint,
    required this.icon,
  });
}

class PlanData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final Color iconColor;

  const PlanData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.iconColor,
  });
}


class ActivityItem {
  final String title;
  final String subtitle;
  final String icon;
  final String colorHex;

  ActivityItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colorHex,
  });
}

class RecentPlan {
  final String title;
  final String category;
  final String date;
  final double progress;

  RecentPlan({
    required this.title,
    required this.category,
    required this.date,
    required this.progress,
  });
}
