import 'dart:convert';

import '../model/plan_model.dart';
import '../model/reminder_repeat_type.dart';
import 'gemini_service.dart';
import '../model/reminder_category.dart';
import '../model/reminder_model.dart';

/// Builds AI reminder prompts and converts model output into reminder records.
class AiReminderGeneratorService {
  AiReminderGeneratorService({GeminiProvider? provider})
      : _provider = provider ?? GeminiProvider();

  final GeminiProvider _provider;

  /// Generates ten smart reminders using the saved report context.
  Future<List<ReminderModel>> generate({
    required BusinessPlanReport report,
    required String goalsSummary,
    required int targetRevenue,
    required int expenseEstimate,
  }) async {
    try {
      final String raw = await _provider.generateStructuredResponse(
        _buildPrompt(
          report: report,
          goalsSummary: goalsSummary,
          targetRevenue: targetRevenue,
          expenseEstimate: expenseEstimate,
        ),
      );
      final List<dynamic> decoded =
          jsonDecode(_extractJsonArray(raw)) as List<dynamic>;

      return decoded
          .whereType<Map<String, dynamic>>()
          .toList()
          .asMap()
          .entries
          .map(
            (MapEntry<int, Map<String, dynamic>> entry) => _toReminder(
              report: report,
              index: entry.key,
              json: entry.value,
            ),
          )
          .toList();
    } catch (_) {
      return _fallback(report);
    }
  }

  /// Builds the reusable AI prompt for smart reminder generation.
  String _buildPrompt({
    required BusinessPlanReport report,
    required String goalsSummary,
    required int targetRevenue,
    required int expenseEstimate,
  }) {
    return '''
You are an expert business reminder assistant for Indian small businesses.

Business Type: ${report.businessName}
Location: ${report.location}
Budget: ${report.budget}
Goals: $goalsSummary
Target Revenue: ₹$targetRevenue
Estimated Expenses: ₹$expenseEstimate

Report Summary:
${report.sections.entries.map((MapEntry<String, String> entry) => '${entry.key}: ${entry.value}').join('\n')}

Generate exactly 10 actionable smart reminders for this business.
Each reminder must be specific, practical, and easy to understand.
Mix marketing, operations, customer follow-up, and revenue improvement tasks.

Return JSON only:
[
  {
    "title": "Weekend discount campaign",
    "description": "Launch a local WhatsApp offer before the weekend rush.",
    "hour": 10,
    "minute": 0
  }
]

Rules:
- Exactly 10 objects
- hour must be 7 to 21
- minute must be 0, 15, 30, or 45
- Keep titles under 50 characters
- Keep descriptions under 100 characters
''';
  }

  /// Converts one parsed JSON object into a reminder model.
  ReminderModel _toReminder({
    required BusinessPlanReport report,
    required int index,
    required Map<String, dynamic> json,
  }) {
    final int hour = ((json['hour'] as num?)?.toInt() ?? 10).clamp(7, 21) as int;
    final int minute = _normalizeMinute((json['minute'] as num?)?.toInt() ?? 0);
    final DateTime now = DateTime.now();
    final String id =
        'ai_${report.businessName.toLowerCase().replaceAll(' ', '_')}_$index';

    return ReminderModel(
      id: id,
      title: json['title']?.toString().trim().isNotEmpty == true
          ? json['title'].toString().trim()
          : 'Smart business task',
      description: json['description']?.toString().trim().isNotEmpty == true
          ? json['description'].toString().trim()
          : 'Review one important action for growth today.',
      category: ReminderCategory.aiSmart,
      hour: hour,
      minute: minute,
      isEnabled: true,
      repeatType: ReminderRepeatType.daily,
      notificationId: _notificationIdFor(id),
      source: 'ai_generated',
      createdAt: now,
      updatedAt: now,
      businessType: report.businessName,
    );
  }

  /// Falls back to safe, static smart reminders if AI parsing fails.
  List<ReminderModel> _fallback(BusinessPlanReport report) {
    final List<Map<String, dynamic>> seeds = <Map<String, dynamic>>[
      <String, dynamic>{
        'title': 'Message repeat customers',
        'description': 'Send a WhatsApp follow-up to returning customers.',
        'hour': 10,
        'minute': 0,
      },
      <String, dynamic>{
        'title': 'Refresh local offer',
        'description': 'Update one promotional offer for this week.',
        'hour': 11,
        'minute': 30,
      },
      <String, dynamic>{
        'title': 'Check online photos',
        'description': 'Improve profile photos or menu visuals today.',
        'hour': 12,
        'minute': 15,
      },
      <String, dynamic>{
        'title': 'Track top-selling item',
        'description': 'Review what sold best and push it again.',
        'hour': 13,
        'minute': 0,
      },
      <String, dynamic>{
        'title': 'Review local pricing',
        'description': 'Compare your price with two nearby competitors.',
        'hour': 14,
        'minute': 30,
      },
      <String, dynamic>{
        'title': 'Ask for feedback',
        'description': 'Collect quick customer feedback before closing.',
        'hour': 16,
        'minute': 0,
      },
      <String, dynamic>{
        'title': 'Promote on WhatsApp',
        'description': 'Share one story or status promoting today’s offer.',
        'hour': 17,
        'minute': 30,
      },
      <String, dynamic>{
        'title': 'Check low stock items',
        'description': 'Review low-stock items before tomorrow’s rush.',
        'hour': 18,
        'minute': 0,
      },
      <String, dynamic>{
        'title': 'Review cash summary',
        'description': 'Check today’s sales against the target.',
        'hour': 20,
        'minute': 0,
      },
      <String, dynamic>{
        'title': 'Plan tomorrow’s focus',
        'description': 'Set one growth task for the next business day.',
        'hour': 20,
        'minute': 45,
      },
    ];

    return seeds
        .asMap()
        .entries
        .map(
          (MapEntry<int, Map<String, dynamic>> entry) => _toReminder(
            report: report,
            index: entry.key,
            json: entry.value,
          ),
        )
        .toList();
  }

  /// Extracts the first JSON array from the model response text.
  String _extractJsonArray(String input) {
    final String cleaned = input.replaceAll('```json', '').replaceAll('```', '');
    final int start = cleaned.indexOf('[');
    final int end = cleaned.lastIndexOf(']');

    if (start == -1 || end == -1 || end < start) {
      throw const FormatException('No JSON array found.');
    }

    return cleaned.substring(start, end + 1);
  }

  /// Clamps reminder minutes to safe quarter-hour values.
  int _normalizeMinute(int minute) {
    const List<int> allowed = <int>[0, 15, 30, 45];
    return allowed.reduce(
      (int best, int current) =>
          (minute - current).abs() < (minute - best).abs() ? current : best,
    );
  }

  /// Generates a stable local notification id for a reminder key.
  int _notificationIdFor(String id) {
    return id.codeUnits.fold<int>(0, (int sum, int unit) => sum + unit) + 9000;
  }
}
