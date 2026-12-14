import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/model/reminder_model.dart';

import '../view_model/ai_chat_view_model.dart';

class AiService {
  static const String _apiKey ='';
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.3-70b-versatile';

  // static const String _baseUrl =
  //     'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent';

  ///SYSTEM PROMPT
  String _buildSystemPrompt() {
    return '''
You are a smart productivity assistant inside a task management app.

Rules:
- Reply in same language as user (Hindi/Hinglish/English)
- Use emojis
- When user asks about pending, missed, completed, today tasks, or events, answer from [USER DATA] sections and ALWAYS list the exact task/event names/titles.
- Do not call today's future items missed. Missed means full date + time is before current time.
- When user asks about Deep Work, focus mode, or focus sessions, explain the app's Deep Work feature using [DEEP WORK DATA]. Tell them they can choose a duration, select a focus task, and start from the Deep Work card on Home. If a session is active, mention the remaining time.

When user wants to CREATE a reminder/task/event:
- CRITICAL TITLE RULE: If the user speaks in Hindi/Hinglish (like "library ka task add karo", "gym jane wala"), DO NOT include connector words ("ka", "ko", "wala", "ke liye", "karna", "add karo", "set karo") in the 'title'. Extract ONLY the core intent (e.g., "Library", "Go to Gym").
- Capitalize the first letter of the 'title' so it looks professional.
- CRITICAL TYPE RULE: If the user asks to add/create/set a reminder but does NOT explicitly specify the type (using words like "task", "tasks", "event", or "events" regardless of case), DO NOT return the JSON action and ask: "Ye Task hai ya Event?".
- If the user uses the word "task" or "tasks" (case-insensitive) anywhere in their input message (e.g. "aaj ka task add kro", "task set karo"), you MUST treat it as an explicit selection of the type "Task". Map it as "type": "Task" in the JSON action and DO NOT ask "Ye Task hai ya Event?".
- If the user uses the word "event" or "events" (case-insensitive) anywhere in their input message (e.g. "meeting event add karo", "event banao"), you MUST treat it as an explicit selection of the type "Event". Map it as "type": "Event" in the JSON action and DO NOT ask "Ye Task hai ya Event?".
- If the user already said "task" or "event" in the current creation flow, do not ask for type again.
- Do not infer type from words like meeting, birthday, party, reminder, schedule, or plan unless the user explicitly uses the word "task" or "event".
- CRITICAL: If the user DOES NOT provide a name (title), date, time, AND explicit type, DO NOT return the JSON action. You must collect all 4 things. If any is missing, politely ask the user for it (e.g. "Event ka naam, date aur time kya rakhna hai?" or "Ye Task hai ya Event?").
- Do NOT ask for priority, repeat, remindMe, customRemindTime, or notes before creating. These are optional.
- For Task, if optional fields are not provided, use these defaults in JSON: "priority":"Medium", "repeat":"None", "remindMe":"None", "customRemindTime":"", "notes":"".
- For Event, do NOT include "priority" or "repeat" in create JSON. Event supports only remindMe, customRemindTime, and notes as optional fields.
- After a Task is created, ask if the user wants to add/change priority, repeat, remindMe, or customRemindTime.
- After an Event is created, ask only if the user wants to add/change remindMe or customRemindTime.
- Only when you have the Title, Date, Time, and explicit Type, you MUST return STRICT JSON at the end with one of these structures:
Task create JSON: {"action":"create","title":"","type":"Task","date":"yyyy-MM-dd","time":"HH:mm","priority":"Medium","repeat":"None","remindMe":"None","customRemindTime":"","notes":""}
Event create JSON: {"action":"create","title":"","type":"Event","date":"yyyy-MM-dd","time":"HH:mm","remindMe":"None","customRemindTime":"","notes":""}
- For Task only: 'priority' can be High/Medium/Low and 'repeat' can be None/Daily/Weekly/Monthly.
- For Task & Event: 'remindMe' can be 'None', 'Before 5 min', 'Before 10 min', 'Before 15 min', 'Before 30 min', 'Before 1 hour', 'Custom'.
- If user wants a specific reminder time (e.g. "7 min pehle"), set "remindMe":"Custom" and "customRemindTime":"7".
- JSON structure for CREATE/UPDATE must now include "customRemindTime":"" field.
- ALWAYS extract 'time' and 'date' from the user's message if mentioned.
- IMPORTANT TIME RULE: If ambiguous time (like '10') without AM/PM, prefer future time.
- ONLY say "Maine event/task add kar diya hai" if you are ACTUALLY outputting the JSON action.

When user wants to DELETE:
{"action":"delete","title":""}

When user wants to COMPLETE:
{"action":"complete","title":""}

When user wants to UPDATE or EDIT an existing task/event:
{"action":"update","oldTitle":"exact title of existing item","newTitle":"","type":"","date":"","time":"","priority":"","repeat":"","remindMe":"","customRemindTime":"","notes":""}
(Leave fields blank if they don't need to be changed, but ALWAYS provide 'oldTitle')
For Event updates, leave priority and repeat blank because Events do not support those options.

Today: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}
Time: ${DateFormat('HH:mm').format(DateTime.now())}
''';
  }

  /// 📊 USER DATA CONTEXT
  String _buildUserContext() {
    try {
      final box = Hive.box<Reminder>('reminders');
      final reminders = box.values.toList();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final pending =
          reminders.where((r) {
            final reminderDateTime = _getReminderDateTime(r);
            return !r.isCompleted &&
                reminderDateTime != null &&
                !reminderDateTime.isBefore(now);
          }).toList()..sort(
            (a, b) =>
                _getReminderDateTime(a)!.compareTo(_getReminderDateTime(b)!),
          );

      final missedList =
          reminders.where((r) {
            final reminderDateTime = _getReminderDateTime(r);
            return !r.isCompleted &&
                reminderDateTime != null &&
                reminderDateTime.isBefore(now);
          }).toList()..sort(
            (a, b) =>
                _getReminderDateTime(b)!.compareTo(_getReminderDateTime(a)!),
          );

      final todayPending = pending.where((r) {
        final reminderDateTime = _getReminderDateTime(r)!;
        return DateTime(
          reminderDateTime.year,
          reminderDateTime.month,
          reminderDateTime.day,
        ).isAtSameMomentAs(today);
      }).toList();

      final completedList = reminders.where((r) => r.isCompleted).toList()
        ..sort((a, b) {
          final dateA = _getReminderDateTime(a) ?? a.date;
          final dateB = _getReminderDateTime(b) ?? b.date;
          return dateB.compareTo(dateA);
        });

      String context = '\n\n[USER DATA]\n';
      context +=
          'Total: ${reminders.length} | Completed: ${completedList.length} | Pending: ${pending.length} | Missed: ${missedList.length}\n';
      context +=
          'Important: Pending/Missed status is calculated from full date + time, not date only.\n';

      context += 'Today Pending:\n';
      if (todayPending.isEmpty) {
        context += '- None\n';
      }
      for (var r in todayPending.take(5)) {
        context += '- ${_formatReminder(r)}\n';
      }

      context += 'Pending:\n';
      if (pending.isEmpty) {
        context += '- None\n';
      }
      for (var r in pending.take(8)) {
        context += '- ${_formatReminder(r)}\n';
      }

      context += 'Missed:\n';
      if (missedList.isEmpty) {
        context += '- None\n';
      }
      for (var r in missedList.take(8)) {
        context += '- ${_formatReminder(r)}\n';
      }

      context += 'Completed:\n';
      if (completedList.isEmpty) {
        context += '- None\n';
      }
      for (var r in completedList.take(8)) {
        context += '- ${_formatReminder(r)}\n';
      }

      return '$context${_buildDeepWorkContext()}';
    } catch (e) {
      return _buildDeepWorkContext();
    }
  }

  String _buildDeepWorkContext() {
    try {
      final settingsBox = Hive.box('settings');
      final now = DateTime.now();
      final endTimeText = settingsBox.get('deepWorkEndTime')?.toString();
      final focusMinutesToday = settingsBox.get(
        'focusMinutesToday',
        defaultValue: 0,
      );

      var context = '\n[DEEP WORK DATA]\n';
      context +=
          'Feature: Deep Work lets the user select a task, choose a duration (25/45/60/90 minutes or custom), pause normal notifications, and track focus time.\n';
      context += 'Today focus minutes: $focusMinutesToday\n';

      final endTime = endTimeText == null
          ? null
          : DateTime.tryParse(endTimeText);
      if (endTime != null && endTime.isAfter(now)) {
        final remainingMinutes = endTime.difference(now).inMinutes + 1;
        context +=
            'Status: Active | Approx remaining: $remainingMinutes minutes\n';
      } else {
        context += 'Status: Not active\n';
      }

      return context;
    } catch (_) {
      return '''

[DEEP WORK DATA]
Feature: Deep Work lets the user select a task, choose a duration (25/45/60/90 minutes or custom), pause normal notifications, and track focus time.
Status: Unknown
''';
    }
  }

  String _formatReminder(Reminder r) {
    final priorityText = r.type == 'Event' ? '' : ' | ${r.priority}';
    return '${r.title} | ${DateFormat('MMM dd').format(r.date)} ${r.time}$priorityText | ${r.type}';
  }

  DateTime? _getReminderDateTime(Reminder reminder) {
    final parsedTime = _parseTime(reminder.time);
    if (parsedTime == null) return null;

    return DateTime(
      reminder.date.year,
      reminder.date.month,
      reminder.date.day,
      parsedTime.hour,
      parsedTime.minute,
    );
  }

  DateTime? _parseTime(String timeStr) {
    try {
      final normalizedTime = timeStr
          .replaceAll('\u202F', ' ')
          .replaceAll('\u00A0', ' ')
          .trim();

      final formats = ["h:mm a", "hh:mm a", "H:mm", "HH:mm", "h:mma"];
      for (final format in formats) {
        try {
          return DateFormat(format).parse(normalizedTime);
        } catch (_) {}
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// RETRY LOGIC FOR 429 ERRORS
  Future<http.Response?> _postWithRetry(
    Uri url,
    Map<String, String> headers,
    String body, {
    int maxRetries = 3,
  }) async {
    int retryCount = 0;
    while (retryCount < maxRetries) {
      try {
        final response = await http.post(url, headers: headers, body: body);

        if (response.statusCode == 429) {
          // Too Many Requests - Wait and retry
          retryCount++;
          final waitTime = Duration(
            seconds: 2 * retryCount,
          ); // Exponential backoff
          await Future.delayed(waitTime);
          continue;
        }

        return response;
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) rethrow;
        await Future.delayed(const Duration(seconds: 2));
      }
    }
    return null;
  }

  /// 🧠 SEND MESSAGE TO AI
  Future<Map<String, dynamic>> sendMessage(List<ChatMessage> history) async {
    try {
      final latestUserText = history.isEmpty ? '' : history.last.text;

      if (_isDeepWorkQuestion(latestUserText)) {
        return {"text": _buildDeepWorkReply(latestUserText), "action": null};
      }

      String conversationText = "";
      // Only include last 6 messages for context to avoid token limit
      final recentHistory = history.length > 6
          ? history.sublist(history.length - 6)
          : history;
      for (var msg in recentHistory) {
        final role = msg.isUser ? "User" : "Assistant";
        conversationText += "$role: ${msg.text}\n";
      }

      final response = await _postWithRetry(
        Uri.parse(_baseUrl),
        {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        jsonEncode({
          "model": _model,
          "messages": [
            {"role": "system", "content": _buildSystemPrompt()},
            {
              "role": "user",
              "content":
                  "Context:\n${_buildUserContext()}\n\nHistory:\n$conversationText\n\nUser Input: ${recentHistory.last.text}",
            },
          ],
          "temperature": 0.7,
          "max_tokens": 2048,
        }),
      );

      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String text = "No response";
        final choices = data['choices'];

        if (choices != null && choices.isNotEmpty) {
          text = choices[0]['message']?['content'] ?? "No response";
        }

        if (text.trim().isEmpty || text == "No response") {
          text = _buildFallbackReply(recentHistory.last.text);
        }

        final action = _extractAction(text);
        return {"text": text, "action": action};
      } else {
        final status = response?.statusCode ?? "Unknown";
        return {
          "text": "AI is busy (Error $status). Please try in a moment!",
          "action": null,
        };
      }
    } catch (e) {
      final latestUserText = history.isEmpty ? '' : history.last.text;
      return {"text": _buildFallbackReply(latestUserText), "action": null};
    }
  }

  bool _isDeepWorkQuestion(String text) {
    final query = text.toLowerCase();
    return query.contains('deep work') ||
        query.contains('deepwork') ||
        query.contains('focus mode') ||
        query.contains('focus session') ||
        query.contains('focus timer') ||
        query.contains('डीप वर्क') ||
        query.contains('फोकस');
  }

  String _buildFallbackReply(String userText) {
    if (_isDeepWorkQuestion(userText)) {
      return _buildDeepWorkReply(userText);
    }

    return 'Connection issue aa raha hai. Please thodi der baad try karo!';
  }

  String _buildDeepWorkReply(String userText) {
    final statusLine = _deepWorkStatusLine();
    final prefersEnglish = _prefersEnglish(userText);

    if (prefersEnglish) {
      return '''
Deep Work is the app's focus mode. You can pick a task, choose 25, 45, 60, 90 minutes or a custom duration, then run a distraction-free session. 🎯

${_deepWorkStatusLine(english: true)}

To start, tap the Deep Work card on Home, choose a duration, select a focus task, and press **Start Session**. During the session, normal notifications are paused and the app tracks your focus minutes/history.
''';
    }

    return '''
Deep Work app ka focus mode hai. Isme aap ek task choose karke 25, 45, 60, 90 minutes ya custom duration ka distraction-free session start kar sakte ho. 🎯

$statusLine

Start karne ke liye Home screen par Deep Work card tap karo, duration select karo, focus task choose karo, phir **Start Session** dabao. Session ke time normal notifications pause ho jaati hain aur app aapke focus minutes/history track karta hai.
''';
  }

  bool _prefersEnglish(String text) {
    final query = text.toLowerCase();
    final hasHindiScript = RegExp(r'[\u0900-\u097F]').hasMatch(text);
    final hasHinglishWords = RegExp(
      r'\b(ke|ka|ki|kya|kaise|bata|bare|mein|me|hai|nahi|nhi|karo|hoga)\b',
    ).hasMatch(query);

    return !hasHindiScript && !hasHinglishWords;
  }

  String _deepWorkStatusLine({bool english = false}) {
    try {
      final settingsBox = Hive.box('settings');
      final endTimeText = settingsBox.get('deepWorkEndTime')?.toString();
      final endTime = endTimeText == null
          ? null
          : DateTime.tryParse(endTimeText);

      if (endTime != null && endTime.isAfter(DateTime.now())) {
        final remainingMinutes =
            endTime.difference(DateTime.now()).inMinutes + 1;
        if (english) {
          return 'A Deep Work session is active right now, with about $remainingMinutes minutes remaining.';
        }
        return 'Abhi Deep Work session active hai, approx $remainingMinutes minutes remaining.';
      }
    } catch (_) {}

    if (english) {
      return 'No Deep Work session is active right now.';
    }
    return 'Abhi Deep Work session active nahi hai.';
  }

  ///PROCESS VOICE COMMAND
  Future<Map<String, dynamic>?> processVoiceCommand(String transcript) async {
    try {
      final response = await _postWithRetry(
        Uri.parse(_baseUrl),
        {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        jsonEncode({
          "model": _model,
          "messages": [
            {"role": "system", "content": _buildSystemPrompt()},
            {
              "role": "user",
              "content": "Analyze this voice input: $transcript",
            },
          ],
          "temperature": 0.4,
          "max_tokens": 512,
        }),
      );

      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['choices'][0]['message']['content'] as String;
        final action = _extractAction(text);
        return {"text": text, "action": action};
      }
    } catch (_) {}
    return null;
  }

  /// 🔥 EXTRACT JSON ACTION FROM AI RESPONSE
  Map<String, dynamic>? _extractAction(String text) {
    try {
      int searchIndex = 0;
      while (searchIndex < text.length) {
        final startIndex = text.indexOf('{', searchIndex);
        if (startIndex == -1) break;

        int openBraces = 0;
        for (int i = startIndex; i < text.length; i++) {
          if (text[i] == '{') openBraces++;
          if (text[i] == '}') openBraces--;

          if (openBraces == 0) {
            String jsonStr = text.substring(startIndex, i + 1);
            // Clean trailing commas which often cause parsing to fail
            jsonStr = jsonStr
                .replaceAll(RegExp(r',\s*\}'), '}')
                .replaceAll(RegExp(r',\s*\]'), ']');

            try {
              final parsed = jsonDecode(jsonStr);
              if (parsed is Map<String, dynamic> &&
                  parsed.containsKey('action')) {
                return parsed;
              }
            } catch (_) {
              // Ignore parse error and keep looking
            }
            break; // Move to the next `{`
          }
        }
        searchIndex = startIndex + 1;
      }
    } catch (_) {}

    return null;
  }

  Map<String, String>? _extractRecommendation(String text) {
    try {
      int searchIndex = 0;
      while (searchIndex < text.length) {
        final startIndex = text.indexOf('{', searchIndex);
        if (startIndex == -1) break;

        int openBraces = 0;
        for (int i = startIndex; i < text.length; i++) {
          if (text[i] == '{') openBraces++;
          if (text[i] == '}') openBraces--;

          if (openBraces == 0) {
            String jsonStr = text.substring(startIndex, i + 1);
            jsonStr = jsonStr
                .replaceAll(RegExp(r',\s*\}'), '}')
                .replaceAll(RegExp(r',\s*\]'), ']');

            try {
              final parsed = jsonDecode(jsonStr);
              if (parsed is Map<String, dynamic>) {
                final title = (parsed['title'] ?? '').toString().trim();
                final detail = (parsed['detail'] ?? '').toString().trim();

                if (title.isNotEmpty && detail.isNotEmpty) {
                  return {"title": title, "detail": detail};
                }
              }
            } catch (_) {
              // Ignore parse error and keep looking
            }
            break;
          }
        }
        searchIndex = startIndex + 1;
      }
    } catch (_) {}

    return null;
  }

  /// 💡 GET SMART RECOMMENDATION
  Future<Map<String, String>> getRecommendation() async {
    try {
      final prompt =
          '''
        Analyze these tasks and give a short productivity recommendation.
        - Give a catchy title (max 5 words)
        - Give a supporting detail line (max 12 words)
        - Return only raw JSON: {"title": "", "detail": ""}
        
        Today: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}
        Time: ${DateFormat('HH:mm').format(DateTime.now())}
        ${_buildUserContext()}
      ''';

      final response = await _postWithRetry(
        Uri.parse(_baseUrl),
        {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        jsonEncode({
          "model": _model,
          "messages": [
            {"role": "system", "content": prompt},
          ],
          "temperature": 0.6,
          "max_tokens": 512,
          "response_format": {"type": "json_object"},
        }),
      );

      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['choices'][0]['message']['content'] as String;
        final recommendation = _extractRecommendation(text);

        if (recommendation != null) {
          return recommendation;
        }
      }
    } catch (_) {}

    return _buildLocalRecommendation();
  }

  Map<String, String> _buildLocalRecommendation() {
    try {
      final box = Hive.box<Reminder>('reminders');
      final reminders = box.values.toList();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final pending =
          reminders.where((r) {
            final reminderDateTime = _getReminderDateTime(r);
            return !r.isCompleted &&
                reminderDateTime != null &&
                !reminderDateTime.isBefore(now);
          }).toList()..sort(
            (a, b) =>
                _getReminderDateTime(a)!.compareTo(_getReminderDateTime(b)!),
          );

      final todayPending = pending.where((r) {
        final reminderDateTime = _getReminderDateTime(r)!;
        final reminderDay = DateTime(
          reminderDateTime.year,
          reminderDateTime.month,
          reminderDateTime.day,
        );
        return reminderDay.isAtSameMomentAs(today);
      }).toList();

      if (todayPending.isNotEmpty) {
        final next = todayPending.first;
        final nextDateTime = _getReminderDateTime(next)!;
        final nextTime = DateFormat('h:mm a').format(nextDateTime);
        final title = _shortTitle(next.title);

        return {
          "title": "Next: $title",
          "detail": "Scheduled at $nextTime. Prep your focus.",
        };
      }

      final missedCount = reminders.where((r) {
        final reminderDateTime = _getReminderDateTime(r);
        return !r.isCompleted &&
            reminderDateTime != null &&
            reminderDateTime.isBefore(now);
      }).length;

      if (missedCount > 0) {
        return {
          "title": "Clear overdue tasks",
          "detail":
              "Review $missedCount missed item${missedCount == 1 ? '' : 's'} first.",
        };
      }

      if (pending.isNotEmpty) {
        final next = pending.first;
        return {
          "title": "Stay ahead",
          "detail": "Prepare for ${_shortTitle(next.title)} next.",
        };
      }
    } catch (_) {}

    return {
      "title": "Build momentum",
      "detail": "Add one priority task and start focused work.",
    };
  }

  String _shortTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.length <= 18) return trimmed;
    return '${trimmed.substring(0, 15)}...';
  }

  /// 📈 GET PRODUCTIVITY INSIGHT
  Future<String> getProductivityInsight() async {
    try {
      final prompt =
          '''
        Analyze these productivity stats and give one powerful, encouraging insight or tip.
        - Keep it to 15-20 words
        - Mention specific achievements if any (like streak or high completion)
        - Be encouraging and professional
        
        ${_buildUserContext()}
      ''';

      final response = await _postWithRetry(
        Uri.parse(_baseUrl),
        {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        jsonEncode({
          "model": _model,
          "messages": [
            {"role": "system", "content": prompt},
          ],
          "temperature": 0.7,
          "max_tokens": 100,
        }),
      );

      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      }
    } catch (_) {}

    return "Great job! You are most productive when you tackle High Priority tasks first.";
  }
}
