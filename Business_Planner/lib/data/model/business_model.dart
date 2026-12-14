import 'package:flutter/cupertino.dart';

class BusinessType {
  const BusinessType({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.category,
    this.compact = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String category;
  final bool compact;
}
