// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReminderAdapter extends TypeAdapter<Reminder> {
  @override
  final int typeId = 0;

  @override
  Reminder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Reminder(
      title: fields[0] as String,
      type: fields[1] as String,
      date: fields[2] as DateTime,
      time: fields[3] as String,
      repeat: fields[4] as String,
      priority: fields[5] as String,
      notes: fields[6] as String,
      createdAt: fields[7] as DateTime,
      customDays: (fields[8] as List).cast<String>(),
      remindMe: fields[9] as String,
      customRemindTime: fields[10] as String,
      isCompleted: fields[11] as bool,
      isImportant: fields[12] as bool,
      notificationId: fields[13] as int?,
      isSnoozed: fields[14] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, Reminder obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.time)
      ..writeByte(4)
      ..write(obj.repeat)
      ..writeByte(5)
      ..write(obj.priority)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.customDays)
      ..writeByte(9)
      ..write(obj.remindMe)
      ..writeByte(10)
      ..write(obj.customRemindTime)
      ..writeByte(11)
      ..write(obj.isCompleted)
      ..writeByte(12)
      ..write(obj.isImportant)
      ..writeByte(13)
      ..write(obj.notificationId)
      ..writeByte(14)
      ..write(obj.isSnoozed);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
