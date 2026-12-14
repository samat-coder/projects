import 'package:flutter/material.dart';

import '../model/plan_model.dart';
import '../model/reminder_category.dart';
import '../model/reminder_model.dart';
import '../model/reminder_repeat_type.dart';
import 'reminder_repository.dart';
import 'ai_reminder_generator_service.dart';
import 'notification_service.dart';
import 'reminder_scheduler.dart';

/// Encapsulates reminder creation, editing, scheduling, and report-based sync.
class ReminderService {
  ReminderService._()
      : _repository = ReminderRepository(),
        _scheduler = ReminderScheduler(
          notificationService: NotificationService.instance,
          repository: ReminderRepository(),
        ),
        _aiGenerator = AiReminderGeneratorService();

  static final ReminderService instance = ReminderService._();

  final ReminderRepository _repository;
  final ReminderScheduler _scheduler;
  final AiReminderGeneratorService _aiGenerator;

  /// Returns the persisted master toggle state.
  bool get isMasterEnabled => _repository.isMasterEnabled();

  /// Restores locally stored reminders into the notification queue on startup.
  Future<void> restoreOnStartup() async {
    try {
      await NotificationService.instance.init();
      await _scheduler.restoreAll(masterEnabled: isMasterEnabled);
    } catch (_) {}
  }

  /// Loads all reminders from local storage.
  List<ReminderModel> getAllReminders() {
    return _repository.getAllReminders();
  }

  /// Toggles the full reminder feature on or off.
  Future<void> setMasterEnabled(bool value) async {
    try {
      await _repository.setMasterEnabled(value);
      if (value) {
        await _scheduler.restoreAll(masterEnabled: true);
      } else {
        await _scheduler.cancelAll();
      }
    } catch (_) {}
  }

  /// Creates or updates one reminder and syncs its scheduled notification.
  Future<void> saveReminder(ReminderModel reminder) async {
    try {
      final ReminderModel updated = reminder.copyWith(
        updatedAt: DateTime.now(),
      );
      await _repository.saveReminder(updated);
      await _scheduler.syncReminder(
        reminder: updated,
        masterEnabled: isMasterEnabled,
      );
    } catch (_) {}
  }

  /// Deletes one reminder and removes its scheduled notification.
  Future<void> deleteReminder(ReminderModel reminder) async {
    try {
      await _scheduler.removeReminder(reminder);
      await _repository.deleteReminder(reminder.id);
    } catch (_) {}
  }

  /// Updates only the enabled state of one reminder.
  Future<void> toggleReminder(ReminderModel reminder, bool isEnabled) async {
    try {
      await saveReminder(
        reminder.copyWith(
          isEnabled: isEnabled,
          updatedAt: DateTime.now(),
        ),
      );
    } catch (_) {}
  }

  /// Creates a new manual reminder in the chosen category.
  Future<ReminderModel> createManualReminder({
    required ReminderCategory category,
    required String title,
    required String description,
    required TimeOfDay time,
    DateTime? dueDate,
    String? businessType,
    String? goalLabel,
    double? amount,
  }) async {
    final DateTime now = DateTime.now();
    final String id =
        'manual_${category.name}_${now.microsecondsSinceEpoch}';
    final ReminderModel reminder = ReminderModel(
      id: id,
      title: title,
      description: description,
      category: category,
      hour: time.hour,
      minute: time.minute,
      isEnabled: true,
      repeatType: ReminderRepeatType.once,
      notificationId: _notificationIdFor(id),
      source: 'manual',
      createdAt: now,
      updatedAt: now,
      businessType: businessType,
      goalLabel: goalLabel,
      amount: amount,
      dueDate: dueDate,
    );

    await saveReminder(reminder);
    return reminder;
  }

  /// Rebuilds system and AI reminders whenever a new report is saved.
  Future<void> syncFromReport(BusinessPlanReport report) async {
    try {
      final String businessKey =
          '${report.businessName.trim().toLowerCase()}|${report.location.trim().toLowerCase()}';
      final List<ReminderModel> existingGenerated = _repository
          .getAllReminders()
          .where((ReminderModel reminder) => reminder.source != 'manual')
          .toList();
          
      for (final ReminderModel reminder in existingGenerated) {
        await _scheduler.removeReminder(reminder);
        await _repository.deleteReminder(reminder.id);
      }

      final int targetRevenue = _extractRupeeAmount(
            _findSectionText(
              report,
              <String>['revenue', 'profit', 'sales'],
            ),
          ) ??
          ((_extractRupeeAmount(report.budget) ?? 100000) * 2);
      final int expenseEstimate = _extractRupeeAmount(
            _findSectionText(report, <String>['expense', 'cost', 'salary']),
          ) ??
          (targetRevenue * 55) ~/ 100;
      final String goalsSummary = _findSectionText(
        report,
        <String>['goal', 'growth', 'expansion', 'target'],
      );

      final List<ReminderModel> systemReminders = <ReminderModel>[
        ..._buildDailyReminders(report),
        ..._buildExpenseReminders(report, expenseEstimate),
        ..._buildGoalReminders(report, targetRevenue, goalsSummary),
      ];

      await _repository.saveReminders(systemReminders);
      await _repository.setLastSyncedBusinessKey(businessKey);
      await _scheduler.restoreAll(masterEnabled: isMasterEnabled);
    } catch (_) {}
  }

  /// Builds the default daily reminders for the saved business report.
  List<ReminderModel> _buildDailyReminders(BusinessPlanReport report) {
    final DateTime now = DateTime.now();
    final List<Map<String, dynamic>> seeds = <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'system_daily_sales',
        'title': 'Update today sales',
        'description': 'Record today’s sales for ${report.businessName}.',
        'hour': 20,
        'minute': 0,
      },
      <String, dynamic>{
        'id': 'system_daily_feedback',
        'title': 'Check customer feedback',
        'description': 'Review customer feedback and pending responses.',
        'hour': 11,
        'minute': 0,
      },
      <String, dynamic>{
        'id': 'system_daily_marketing',
        'title': 'Complete marketing task',
        'description': 'Finish one growth or marketing activity today.',
        'hour': 15,
        'minute': 0,
      },

    ];

    return seeds
        .map(
          (Map<String, dynamic> seed) {
            final String reminderId =
                '${seed['id']}_${report.businessName.toLowerCase().replaceAll(' ', '_')}';
            return ReminderModel(
            id: reminderId,
            title: seed['title'] as String,
            description: seed['description'] as String,
            category: ReminderCategory.dailyBusiness,
            hour: seed['hour'] as int,
            minute: seed['minute'] as int,
            isEnabled: true,
            repeatType: ReminderRepeatType.daily,
            notificationId: _notificationIdFor(reminderId),
            source: 'system',
            createdAt: now,
            updatedAt: now,
            businessType: report.businessName,
          );
          },
        )
        .toList();
  }

  /// Builds default expense reminders based on likely recurring payments.
  List<ReminderModel> _buildExpenseReminders(
    BusinessPlanReport report,
    int expenseEstimate,
  ) {
    final DateTime now = DateTime.now();
    final List<Map<String, dynamic>> seeds = <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'system_expense_rent',
        'title': 'Shop rent due',
        'description': 'Review rent readiness from your monthly cash flow.',
        'hour': 9,
        'minute': 30,
      },
      <String, dynamic>{
        'id': 'system_expense_bill',
        'title': 'Electricity bill reminder',
        'description': 'Set aside utility money from daily collections.',
        'hour': 10,
        'minute': 30,
      },
      <String, dynamic>{
        'id': 'system_expense_salary',
        'title': 'Staff salary payment',
        'description': 'Check salary payout planning against expenses.',
        'hour': 12,
        'minute': 0,
      },

    ];

    return seeds
        .map(
          (Map<String, dynamic> seed) {
            final String reminderId =
                '${seed['id']}_${report.businessName.toLowerCase().replaceAll(' ', '_')}';
            return ReminderModel(
            id: reminderId,
            title: seed['title'] as String,
            description: '${seed['description']} Estimated monthly outflow: ₹$expenseEstimate.',
            category: ReminderCategory.expense,
            hour: seed['hour'] as int,
            minute: seed['minute'] as int,
            isEnabled: true,
            repeatType: ReminderRepeatType.daily,
            notificationId: _notificationIdFor(reminderId),
            source: 'system',
            createdAt: now,
            updatedAt: now,
            businessType: report.businessName,
            amount: expenseEstimate.toDouble(),
          );
          },
        )
        .toList();
  }

  /// Builds reminders focused on business goals and growth tracking.
  List<ReminderModel> _buildGoalReminders(
    BusinessPlanReport report,
    int targetRevenue,
    String goalsSummary,
  ) {
    final DateTime now = DateTime.now();
    final List<Map<String, dynamic>> seeds = <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'system_goal_revenue',
        'title': 'Monthly revenue target progress',
        'description': 'Track progress toward ₹$targetRevenue revenue.',
        'hour': 19,
        'minute': 0,
      },
      <String, dynamic>{
        'id': 'system_goal_product',
        'title': 'Product sales goal',
        'description': 'Review which product or service drives the most sales.',
        'hour': 16,
        'minute': 30,
      },
      <String, dynamic>{
        'id': 'system_goal_customer',
        'title': 'Customer growth target',
        'description': goalsSummary.isNotEmpty
            ? goalsSummary
            : 'Measure how many new customers you added this week.',
        'hour': 18,
        'minute': 30,
      },
    ];

    return seeds
        .map(
          (Map<String, dynamic> seed) {
            final String reminderId =
                '${seed['id']}_${report.businessName.toLowerCase().replaceAll(' ', '_')}';
            return ReminderModel(
            id: reminderId,
            title: seed['title'] as String,
            description: seed['description'] as String,
            category: ReminderCategory.goal,
            hour: seed['hour'] as int,
            minute: seed['minute'] as int,
            isEnabled: true,
            repeatType: ReminderRepeatType.daily,
            notificationId: _notificationIdFor(reminderId),
            source: 'system',
            createdAt: now,
            updatedAt: now,
            businessType: report.businessName,
            goalLabel: seed['title'] as String,
            amount: targetRevenue.toDouble(),
          );
          },
        )
        .toList();
  }

  /// Extracts the most relevant section body for a list of matching keys.
  String _findSectionText(BusinessPlanReport report, List<String> candidates) {
    for (final MapEntry<String, String> entry in report.sections.entries) {
      final String normalized = entry.key.toLowerCase();
      if (candidates.any(normalized.contains)) {
        return entry.value;
      }
    }
    return report.sections.values.join(' ');
  }

  /// Extracts the first rupee amount from a text block when available.
  int? _extractRupeeAmount(String input) {
    final RegExp regExp =
        RegExp(r'₹\s*([\d,]+)|Rs\.?\s*([\d,]+)', caseSensitive: false);
    final RegExpMatch? match = regExp.firstMatch(input);
    final String? value = match?.group(1) ?? match?.group(2);
    if (value == null) {
      return null;
    }
    return int.tryParse(value.replaceAll(',', ''));
  }

  /// Cleans up duplicate system reminders that were generated for multiple business plans.
  Future<void> cleanUpDuplicates() async {
    try {
      final List<ReminderModel> allReminders = _repository.getAllReminders();
      final Map<String, ReminderModel> uniqueReminders = {};
      
      for (final ReminderModel reminder in allReminders) {
        // 1. Delete "Add today expenses" from Daily Business
        if (reminder.category == ReminderCategory.dailyBusiness && 
            (reminder.id.startsWith('system_daily_expenses') || 
             reminder.title.toLowerCase().contains('expenses') || 
             reminder.description.toLowerCase().contains('operating expenses'))) {
          await deleteReminder(reminder);
          continue;
        }

        // 2. Delete all automatically generated AI reminders
        if (reminder.category == ReminderCategory.aiSmart && reminder.source != 'manual') {
          await deleteReminder(reminder);
          continue;
        }

        if (reminder.source == 'manual') continue; // Don't deduplicate manual reminders
        
        final String key = '${reminder.category.name}_${reminder.title}';
        if (uniqueReminders.containsKey(key)) {
          // This is a duplicate system reminder, delete it
          await deleteReminder(reminder);
        } else {
          uniqueReminders[key] = reminder;
        }
      }
    } catch (_) {}
  }

  /// Generates a stable positive notification id for a reminder key.
  int _notificationIdFor(String id) {
    final int raw = id.codeUnits.fold<int>(0, (int sum, int unit) => sum + unit);
    return raw + 4000;
  }
}
