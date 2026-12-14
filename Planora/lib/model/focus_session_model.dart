import 'package:hive/hive.dart';

part 'focus_session_model.g.dart';

@HiveType(typeId: 1)
class FocusSession extends HiveObject {
  @HiveField(0)
  final String taskTitle;

  @HiveField(1)
  final DateTime startTime;

  @HiveField(2)
  final int durationMinutes;

  @HiveField(3)
  final bool isCompleted;

  FocusSession({
    required this.taskTitle,
    required this.startTime,
    required this.durationMinutes,
    this.isCompleted = false,
  });
}
