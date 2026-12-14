import 'package:hive/hive.dart';

import 'reminder_category.dart';
import 'reminder_repeat_type.dart';

/// Stores one scheduled reminder and the metadata needed to restore it later.
class ReminderModel {
  ReminderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.hour,
    required this.minute,
    required this.isEnabled,
    required this.repeatType,
    required this.notificationId,
    required this.source,
    required this.createdAt,
    required this.updatedAt,
    this.businessType,
    this.goalLabel,
    this.amount,
    this.dueDate,
  });

  final String id;
  final String title;
  final String description;
  final ReminderCategory category;
  final int hour;
  final int minute;
  final bool isEnabled;
  final ReminderRepeatType repeatType;
  final int notificationId;
  final String source;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? businessType;
  final String? goalLabel;
  final double? amount;
  final DateTime? dueDate;

  ReminderModel copyWith({
    String? id,
    String? title,
    String? description,
    ReminderCategory? category,
    int? hour,
    int? minute,
    bool? isEnabled,
    ReminderRepeatType? repeatType,
    int? notificationId,
    String? source,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? businessType,
    String? goalLabel,
    double? amount,
    DateTime? dueDate,
    bool clearBusinessType = false,
    bool clearGoalLabel = false,
    bool clearAmount = false,
    bool clearDueDate = false,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatType: repeatType ?? this.repeatType,
      notificationId: notificationId ?? this.notificationId,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      businessType: clearBusinessType ? null : businessType ?? this.businessType,
      goalLabel: clearGoalLabel ? null : goalLabel ?? this.goalLabel,
      amount: clearAmount ? null : amount ?? this.amount,
      dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'hour': hour,
      'minute': minute,
      'isEnabled': isEnabled,
      'repeatType': repeatType.name,
      'notificationId': notificationId,
      'source': source,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'businessType': businessType,
      'goalLabel': goalLabel,
      'amount': amount,
      'dueDate': dueDate?.toIso8601String(),
    };
  }
}

/// Persists reminders in Hive without code generation.
class ReminderModelAdapter extends TypeAdapter<ReminderModel> {
  @override
  final int typeId = 33;

  @override
  ReminderModel read(BinaryReader reader) {
    final int fieldCount = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{};
    for (int i = 0; i < fieldCount; i++) {
      fields[reader.readByte()] = reader.read();
    }

    return ReminderModel(
      id: fields[0] as String? ?? '',
      title: fields[1] as String? ?? '',
      description: fields[2] as String? ?? '',
      category: fields[3] as ReminderCategory? ?? ReminderCategory.dailyBusiness,
      hour: fields[4] as int? ?? 9,
      minute: fields[5] as int? ?? 0,
      isEnabled: fields[6] as bool? ?? true,
      repeatType:
          fields[7] as ReminderRepeatType? ?? ReminderRepeatType.daily,
      notificationId: fields[8] as int? ?? 0,
      source: fields[9] as String? ?? 'manual',
      createdAt: fields[10] as DateTime? ?? DateTime.now(),
      updatedAt: fields[11] as DateTime? ?? DateTime.now(),
      businessType: fields[12] as String?,
      goalLabel: fields[13] as String?,
      amount: (fields[14] as num?)?.toDouble(),
      dueDate: fields[15] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ReminderModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.hour)
      ..writeByte(5)
      ..write(obj.minute)
      ..writeByte(6)
      ..write(obj.isEnabled)
      ..writeByte(7)
      ..write(obj.repeatType)
      ..writeByte(8)
      ..write(obj.notificationId)
      ..writeByte(9)
      ..write(obj.source)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.updatedAt)
      ..writeByte(12)
      ..write(obj.businessType)
      ..writeByte(13)
      ..write(obj.goalLabel)
      ..writeByte(14)
      ..write(obj.amount)
      ..writeByte(15)
      ..write(obj.dueDate);
  }
}
