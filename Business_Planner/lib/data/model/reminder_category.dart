import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

/// Represents the supported reminder groups shown in the reminder center.
enum ReminderCategory {
  dailyBusiness,
  expense,
  goal,
  aiSmart,
}

/// Provides UI and storage helpers for each reminder category.
extension ReminderCategoryX on ReminderCategory {
  String get title {
    switch (this) {
      case ReminderCategory.dailyBusiness:
        return 'Daily Business Reminders';
      case ReminderCategory.expense:
        return 'Expense Reminders';
      case ReminderCategory.goal:
        return 'Goal Reminders';
      case ReminderCategory.aiSmart:
        return 'AI Smart Reminders';
    }
  }

  String get subtitle {
    switch (this) {
      case ReminderCategory.dailyBusiness:
        return 'Keep your daily business tasks on track.';
      case ReminderCategory.expense:
        return 'Stay ahead of bills, salaries, and restocking.';
      case ReminderCategory.goal:
        return 'Monitor revenue, sales, and customer targets.';
      case ReminderCategory.aiSmart:
        return 'Dynamic reminders generated from your latest report.';
    }
  }

  IconData get icon {
    switch (this) {
      case ReminderCategory.dailyBusiness:
        return Icons.today_rounded;
      case ReminderCategory.expense:
        return Icons.account_balance_wallet_rounded;
      case ReminderCategory.goal:
        return Icons.flag_rounded;
      case ReminderCategory.aiSmart:
        return Icons.auto_awesome_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case ReminderCategory.dailyBusiness:
        return const Color(0xFF185FA5);
      case ReminderCategory.expense:
        return const Color(0xFFD97A00);
      case ReminderCategory.goal:
        return const Color(0xFF2E7D32);
      case ReminderCategory.aiSmart:
        return const Color(0xFF5B4FCF);
    }
  }

  Color get softColor {
    switch (this) {
      case ReminderCategory.dailyBusiness:
        return const Color(0xFFEAF3FF);
      case ReminderCategory.expense:
        return const Color(0xFFFFF3E5);
      case ReminderCategory.goal:
        return const Color(0xFFEAF7EC);
      case ReminderCategory.aiSmart:
        return const Color(0xFFF1EEFF);
    }
  }
}

/// Persists reminder categories inside Hive.
class ReminderCategoryAdapter extends TypeAdapter<ReminderCategory> {
  @override
  final int typeId = 31;

  @override
  ReminderCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReminderCategory.dailyBusiness;
      case 1:
        return ReminderCategory.expense;
      case 2:
        return ReminderCategory.goal;
      case 3:
      default:
        return ReminderCategory.aiSmart;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderCategory obj) {
    switch (obj) {
      case ReminderCategory.dailyBusiness:
        writer.writeByte(0);
        break;
      case ReminderCategory.expense:
        writer.writeByte(1);
        break;
      case ReminderCategory.goal:
        writer.writeByte(2);
        break;
      case ReminderCategory.aiSmart:
        writer.writeByte(3);
        break;
    }
  }
}
