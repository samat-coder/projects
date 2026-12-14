import 'package:hive/hive.dart';

part 'reminder_model.g.dart';

@HiveType(typeId: 0)
class Reminder extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String type; // Task or Event

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  String time;

  @HiveField(4)
  String repeat; // None, Daily, Weekly, Monthly, Custom

  @HiveField(5)
  String priority; // Low, Medium, High, or None for Event

  @HiveField(6)
  String notes;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  List<String> customDays;

  @HiveField(9)
  String remindMe; // None, 10 min, 30 min, Custom

  @HiveField(10)
  String customRemindTime; // Stores the custom time string

  @HiveField(11)
  bool isCompleted;

  @HiveField(12)
  bool isImportant;

  @HiveField(13)
  int? notificationId;

  @HiveField(14)
  bool? isSnoozed;

  Reminder({
    required this.title,
    required this.type,
    required this.date,
    required this.time,
    required this.repeat,
    required this.priority,
    required this.notes,
    required this.createdAt,
    this.customDays = const [],
    this.remindMe = 'None',
    this.customRemindTime = '',
    this.isCompleted = false,
    this.isImportant = false,
    this.notificationId,
    this.isSnoozed = false,
  });
}
