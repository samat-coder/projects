import 'package:hive/hive.dart';

/// Defines the repeat behavior supported by the reminder scheduler.
enum ReminderRepeatType {
  once,
  daily,
}

/// Adds presentation helpers to the repeat enum.
extension ReminderRepeatTypeX on ReminderRepeatType {
  String get label {
    switch (this) {
      case ReminderRepeatType.once:
        return 'One-time';
      case ReminderRepeatType.daily:
        return 'Repeats daily';
    }
  }
}

/// Persists repeat types inside Hive.
class ReminderRepeatTypeAdapter extends TypeAdapter<ReminderRepeatType> {
  @override
  final int typeId = 32;

  @override
  ReminderRepeatType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 1:
        return ReminderRepeatType.daily;
      case 0:
      default:
        return ReminderRepeatType.once;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderRepeatType obj) {
    switch (obj) {
      case ReminderRepeatType.once:
        writer.writeByte(0);
        break;
      case ReminderRepeatType.daily:
        writer.writeByte(1);
        break;
    }
  }
}
