import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/services/ai_service.dart';
import 'package:smart_assistent/services/notification_service.dart';
import 'package:smart_assistent/services/voice_service.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

extension _IterableLookup<T> on Iterable<T> {
  T? get lastOrNull => isEmpty ? null : last;
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;

  ChatMessage({required this.text, required this.isUser, required this.time});

  Map<String, dynamic> toJson() {
    return {'text': text, 'isUser': isUser, 'time': time.toIso8601String()};
  }

  factory ChatMessage.fromJson(Map<dynamic, dynamic> json) {
    return ChatMessage(
      text: (json['text'] ?? '').toString(),
      isUser: json['isUser'] == true,
      time:
          DateTime.tryParse((json['time'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

class ChatSession {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  String get preview {
    final userMessage = messages.where((message) => message.isUser).lastOrNull;
    if (userMessage != null) return userMessage.text;

    final assistantMessage = messages.lastOrNull;
    return assistantMessage?.text ?? 'No messages yet';
  }

  int get userMessageCount =>
      messages.where((message) => message.isUser).length;

  ChatSession copyWith({
    String? title,
    DateTime? updatedAt,
    List<ChatMessage>? messages,
  }) {
    return ChatSession(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'messages': messages.map((message) => message.toJson()).toList(),
    };
  }

  factory ChatSession.fromJson(Map<dynamic, dynamic> json) {
    final createdAt =
        DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
        DateTime.now();
    final updatedAt =
        DateTime.tryParse((json['updatedAt'] ?? '').toString()) ?? createdAt;
    final savedMessages = json['messages'];

    return ChatSession(
      id: (json['id'] ?? createdAt.microsecondsSinceEpoch).toString(),
      title: (json['title'] ?? 'New chat').toString(),
      createdAt: createdAt,
      updatedAt: updatedAt,
      messages: savedMessages is List
          ? savedMessages
                .whereType<Map>()
                .map(ChatMessage.fromJson)
                .where((message) => message.text.trim().isNotEmpty)
                .toList()
          : <ChatMessage>[],
    );
  }
}

class AiChatViewModel extends GetxController {
  // Helper to provide bilingual messages (Hindi + English)
  String _bilingual(String hindi, String english) => '$hindi\n$english';
  static const String _historyBoxName = 'ai_chat_history';
  static const String _sessionsKey = 'sessions';
  static const String _currentSessionKey = 'current_session_id';
  static const String _messagesKey = 'messages';
  static const String _welcomeText =
      'Namaste! 👋 Main aapka Smart Assistant hoon.\n\nYou can ask me:\n• "Show today\'s tasks or events"\n• "Add a meeting event tomorrow at 9 AM"\n• "What is my productivity score?"\n• "Complete the gym task"';
  static const String _missingTypeText =
      'Ye reminder Task hai ya Event? Please type batao, phir main add kar dunga.\nIs it a Task or an Event? Please specify.';
  static const String _taskOptionalFieldsPrompt =
      'Priority, repeat, remind me ya custom remind time me kuch add/change karna chahte ho?';
  static const String _eventOptionalFieldsPrompt =
      'Remind me ya custom remind time me kuch add/change karna chahte ho?';

  final AiService _aiService = AiService();
  final _notificationService = NotificationService();
  late final Box _historyBox;

  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxList<ChatSession> sessions = <ChatSession>[].obs;
  final RxString currentSessionId = ''.obs;
  final RxBool isLoading = false.obs;
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final _voiceService = Get.find<VoiceService>();
  final RxBool isListening = false.obs;
  final RxString speechText = "".obs;
  final List<Worker> _voiceWorkers = <Worker>[];
  bool _startedByMe = false;
  String? _pendingCreateType;
  Reminder? _pendingMissedReminder;

  ChatSession? get currentSession => sessions.firstWhereOrNull(
    (session) => session.id == currentSessionId.value,
  );

  String get currentSessionTitle => 'AI Assistant';

  @override
  void onInit() {
    super.onInit();
    _historyBox = Hive.box(_historyBoxName);
    _loadHistory();

    // Bind VoiceService status
    _voiceWorkers.add(
      ever(_voiceService.isListening, (v) {
        isListening.value = v;
        if (!v) {
          _startedByMe = false;
        }
      }),
    );
    _voiceWorkers.add(
      ever(_voiceService.lastWords, (v) {
        if (v.isNotEmpty && _startedByMe) {
          textController.text = v;
          speechText.value = v;
        }
      }),
    );
  }

  void _loadHistory() {
    final savedSessions = _historyBox.get(_sessionsKey, defaultValue: []);

    if (savedSessions is List && savedSessions.isNotEmpty) {
      sessions.assignAll(
        savedSessions
            .whereType<Map>()
            .map(ChatSession.fromJson)
            .where((session) => session.messages.isNotEmpty)
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
      );
    } else {
      _migrateLegacyHistory();
    }

    if (sessions.isEmpty) {
      _createSession(makeCurrent: true);
    } else {
      final savedCurrentId = _historyBox.get(
        _currentSessionKey,
        defaultValue: '',
      );
      final fallbackSession = sessions.first;
      final currentSession = sessions.firstWhereOrNull(
        (session) => session.id == savedCurrentId,
      );

      _selectSession(currentSession ?? fallbackSession, persist: false);
      _saveHistory();
    }

    _scrollToBottom();
  }

  void _migrateLegacyHistory() {
    final savedMessages = _historyBox.get(_messagesKey, defaultValue: []);
    if (savedMessages is! List || savedMessages.isEmpty) return;

    final legacyMessages = savedMessages
        .whereType<Map>()
        .map(ChatMessage.fromJson)
        .where((message) => message.text.trim().isNotEmpty)
        .toList();

    if (legacyMessages.isEmpty) return;

    final updatedAt = legacyMessages.last.time;
    sessions.add(
      ChatSession(
        id: _newSessionId(),
        title: _titleFromMessages(legacyMessages),
        createdAt: legacyMessages.first.time,
        updatedAt: updatedAt,
        messages: legacyMessages,
      ),
    );
    _historyBox.delete(_messagesKey);
  }

  Future<void> _saveHistory() async {
    _syncCurrentSession();
    await _historyBox.put(
      _sessionsKey,
      sessions.map((session) => session.toJson()).toList(),
    );
    await _historyBox.put(_currentSessionKey, currentSessionId.value);
  }

  String _newSessionId() => DateTime.now().microsecondsSinceEpoch.toString();

  ChatMessage _welcomeMessage() {
    return ChatMessage(text: _welcomeText, isUser: false, time: DateTime.now());
  }

  String _titleFromText(String text) {
    final cleanText = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanText.isEmpty) return 'New chat';
    if (cleanText.length <= 34) return cleanText;
    return '${cleanText.substring(0, 34).trim()}...';
  }

  String _titleFromMessages(List<ChatMessage> chatMessages) {
    final firstUserMessage = chatMessages.firstWhereOrNull(
      (message) => message.isUser,
    );
    return _titleFromText(firstUserMessage?.text ?? 'New chat');
  }

  void _createSession({required bool makeCurrent}) {
    final now = DateTime.now();
    final session = ChatSession(
      id: _newSessionId(),
      title: 'New chat',
      createdAt: now,
      updatedAt: now,
      messages: [_welcomeMessage()],
    );

    sessions.insert(0, session);
    if (makeCurrent) {
      _selectSession(session, persist: false);
    }
  }

  void _selectSession(ChatSession session, {required bool persist}) {
    currentSessionId.value = session.id;
    messages.assignAll(session.messages);
    if (persist) {
      _saveHistory();
    }
  }

  void _syncCurrentSession() {
    final index = sessions.indexWhere(
      (session) => session.id == currentSessionId.value,
    );
    if (index == -1) return;

    final existingSession = sessions[index];
    sessions[index] = existingSession.copyWith(
      title: 'AI Assistant',
      updatedAt: messages.lastOrNull?.time ?? DateTime.now(),
      messages: messages.toList(),
    );

    sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> startNewChat() async {
    if (isLoading.value) return;
    _syncCurrentSession();
    _createSession(makeCurrent: true);
    await _saveHistory();
    _scrollToBottom();
  }

  Future<void> switchSession(String sessionId) async {
    if (sessionId == currentSessionId.value || isLoading.value) return;

    _syncCurrentSession();
    final session = sessions.firstWhereOrNull(
      (session) => session.id == sessionId,
    );
    if (session == null) return;

    _selectSession(session, persist: true);
    _scrollToBottom();
  }

  Future<void> clearHistory() async {
    messages.clear();
    messages.add(_welcomeMessage());
    await _saveHistory();
    _scrollToBottom();
  }

  Future<void> deleteSession(String sessionId) async {
    if (sessions.length == 1) {
      await clearHistory();
      return;
    }

    final deletedCurrentSession = sessionId == currentSessionId.value;
    sessions.removeWhere((session) => session.id == sessionId);

    if (deletedCurrentSession && sessions.isNotEmpty) {
      _selectSession(sessions.first, persist: false);
    }

    await _saveHistory();
    _scrollToBottom();
  }

  Future<void> toggleListening() async {
    if (isLoading.value) return;

    if (isListening.value) {
      _startedByMe = false;
      await _voiceService.stopListening();
    } else {
      _startedByMe = true;
      await _voiceService.startListening(
        onResult: (text) {
          if (text.trim().isNotEmpty && !isLoading.value) {
            sendMessage(text);
          }
        },
      );
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    if (_pendingMissedReminder != null) {
      final input = text.trim().toLowerCase();
      final reminder = _pendingMissedReminder!;

      final isCompleteIntent = RegExp(
        r'\b(complete|yes|ha|haan|kardo|done|do it|marker|mark|finish|complete it|complete task|yes please|ha kardo)\b',
        caseSensitive: false,
      ).hasMatch(input);

      final isRescheduleIntent = RegExp(
        r'\b(reschedule|change|time|date|kal|parso|shift|postpone|later|reschedule it)\b',
        caseSensitive: false,
      ).hasMatch(input);

      final isCancelIntent = RegExp(
        r'\b(no|cancel|reject|nahi|nhi|stop|leave|dont|don\x27t|na)\b',
        caseSensitive: false,
      ).hasMatch(input);

      if (isCompleteIntent) {
        _pendingMissedReminder = null;
        textController.clear();
        messages.add(ChatMessage(text: text, isUser: true, time: DateTime.now()));
        await _saveHistory();
        isLoading.value = true;
        _scrollToBottom();

        try {
          try {
            if (Get.isRegistered<HomeViewModel>()) {
              await Get.find<HomeViewModel>().markAsDone(reminder);
            } else {
              reminder.isCompleted = true;
              await reminder.save();
            }
          } catch (_) {
            reminder.isCompleted = true;
            await reminder.save();
          }

          final msg = _bilingual(
            '✅ Missed task ko complete mark kar diya hai: **${reminder.title}**',
            '✅ Missed task has been marked as completed: **${reminder.title}**',
          );
          messages.add(ChatMessage(text: msg, isUser: false, time: DateTime.now()));
          await _saveHistory();
        } catch (e) {
          messages.add(
            ChatMessage(
              text: '❌ Task complete karne me problem aayi: $e',
              isUser: false,
              time: DateTime.now(),
            ),
          );
          await _saveHistory();
        } finally {
          isLoading.value = false;
          _scrollToBottom();
        }
        return;
      } else if (isCancelIntent) {
        _pendingMissedReminder = null;
        textController.clear();
        messages.add(ChatMessage(text: text, isUser: true, time: DateTime.now()));
        final msg = _bilingual(
          '👍 Okay, cancel kar diya hai.',
          '👍 Okay, action has been cancelled.',
        );
        messages.add(ChatMessage(text: msg, isUser: false, time: DateTime.now()));
        await _saveHistory();
        _scrollToBottom();
        return;
      } else if (isRescheduleIntent) {
        // Let it proceed to the AI.
        // We do NOT clear _pendingMissedReminder yet.
        // The LLM will see the conversation history and understand it needs to reschedule.
      } else {
        // The user entered something completely unrelated. Clear the pending reminder state.
        _pendingMissedReminder = null;
      }
    }

    final createType = _typeToRememberForCreate(text);
    if (createType != null) {
      _pendingCreateType = createType;
    }

    textController.clear();

    // Add user message
    messages.add(ChatMessage(text: text, isUser: true, time: DateTime.now()));
    await _saveHistory();
    isLoading.value = true;
    _scrollToBottom();

    try {
      final res = await _aiService.sendMessage(messages.toList());

      String responseText = '';

      final rawText = res['text'];

      if (rawText is String) {
        responseText = rawText;
      } else if (rawText != null) {
        responseText = rawText.toString();
      }

      String finalText = responseText;

      final action = res['action'];

      if (action is Map<String, dynamic>) {
        final actionResult = await _handleAction(action, text);
        if (actionResult != null) {
          finalText = actionResult;
        }
      }

      messages.add(
        ChatMessage(text: finalText, isUser: false, time: DateTime.now()),
      );
      await _saveHistory();
    } catch (e) {
      messages.add(
        ChatMessage(
          text: 'Kuch problem aayi: $e',
          isUser: false,
          time: DateTime.now(),
        ),
      );
      await _saveHistory();
    } finally {
      isLoading.value = false;
      _scrollToBottom();
    }
  }

  Future<String?> _handleAction(
    Map<String, dynamic> data,
    String userText,
  ) async {
    final action = data['action'];

    switch (action) {
      case 'create':
        return await _createTask(data, userText);
      case 'delete':
        return await _deleteTask(data['title'] ?? '');
      case 'update':
        return await _updateTask(data);
      case 'complete':
        return await _completeTask(data['title'] ?? '');
      default:
        return null;
    }
  }

  String _actionString(
    Map<String, dynamic> data,
    List<String> keys, {
    String defaultValue = '',
  }) {
    for (final key in keys) {
      if (data.containsKey(key)) {
        final value = (data[key] ?? '').toString().trim();
        if (value.isNotEmpty) return value;
      }
    }
    return defaultValue;
  }

  bool _hasActionKey(Map<String, dynamic> data, List<String> keys) {
    return keys.any(data.containsKey);
  }

  String _optionalFieldsPromptFor(String type) {
    return type == 'Event'
        ? _eventOptionalFieldsPrompt
        : _taskOptionalFieldsPrompt;
  }

  String? _typeToRememberForCreate(String userText) {
    final type = _explicitTypeFromUserText(userText);
    if (type == null) return null;

    final user = userText.toLowerCase().trim();
    if (user == 'task' || user == 'event') {
      return type;
    }

    if (_looksLikeCreateTypeContext(userText)) {
      return type;
    }

    final lastAssistant = messages
        .where((message) => !message.isUser)
        .lastOrNull
        ?.text
        .toLowerCase();
    if (lastAssistant != null &&
        (lastAssistant.contains('task hai ya event') ||
            lastAssistant.contains('type batao') ||
            lastAssistant.contains('type nahi'))) {
      return type;
    }

    return null;
  }

  bool _looksLikeCreateTypeContext(String text) {
    return RegExp(
      r'\b(add|create|set|make|remind|reminder|karo|kro|kar|daal|dalo|banao)\b',
      caseSensitive: false,
    ).hasMatch(text);
  }

  String? _typeFromRecentCreateContext() {
    var checkedUserMessages = 0;

    for (var i = messages.length - 1; i >= 0 && checkedUserMessages < 4; i--) {
      final message = messages[i];
      if (!message.isUser) continue;

      checkedUserMessages++;
      final type = _explicitTypeFromUserText(message.text);
      if (type == null) continue;

      final user = message.text.toLowerCase().trim();
      if (user == 'task' ||
          user == 'event' ||
          _looksLikeCreateTypeContext(message.text) ||
          _assistantBeforeIndexAskedType(i)) {
        return type;
      }
    }

    return null;
  }

  bool _assistantBeforeIndexAskedType(int index) {
    if (index <= 0) return false;

    final message = messages[index - 1];
    if (message.isUser) return false;

    final assistantText = message.text.toLowerCase();
    return assistantText.contains('task hai ya event') ||
        assistantText.contains('type batao') ||
        assistantText.contains('type nahi');
  }

  String? _explicitTypeFromUserText(String userText) {
    final user = userText.toLowerCase();
    final hasTask = RegExp(
      r'(^|[^a-z])tasks?([^a-z]|$)|(^|[^a-z])to[- ]?dos?([^a-z]|$)',
    ).hasMatch(user);
    final hasEvent = RegExp(r'(^|[^a-z])events?([^a-z]|$)').hasMatch(user);

    if (hasTask && !hasEvent) return 'Task';
    if (hasEvent && !hasTask) return 'Event';
    return null;
  }

  Future<String> _createTask(Map<String, dynamic> data, String userText) async {
    try {
      final box = Hive.box<Reminder>('reminders');

      final title = (data['title'] ?? '').toString().trim();
      if (title.isEmpty) {
        return 'Title missing hai. Please title batao.';
      }

      final type =
          _explicitTypeFromUserText(userText) ??
          _pendingCreateType ??
          _typeFromRecentCreateContext();
      if (type == null) {
        return _missingTypeText;
      }

      // date
      DateTime date;
      final rawDate = (data['date'] ?? '').toString().trim();
      if (rawDate.isEmpty) {
        return '$type ki date kya rakhni hai?';
      }
      try {
        date = DateTime.parse(rawDate);
      } catch (_) {
        return '$type ki date samajh nahi aayi. Please date dobara batao.';
      }

      final time = (data['time'] ?? '').toString().trim();
      if (time.isEmpty) {
        return '$type ka time kya rakhna hai?';
      }

      final repeat = type == 'Event'
          ? 'None'
          : _actionString(data, ['repeat'], defaultValue: 'None');
      final priority = type == 'Event'
          ? 'None'
          : _actionString(data, ['priority'], defaultValue: 'Medium');
      final customRemindTime = _actionString(data, [
        'customRemindTime',
        'customTime',
        'customtime',
      ]);

      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      String remindMe = _actionString(data, ['remindMe'], defaultValue: 'None');
      final validRemindOptions = [
        'None',
        'Before 5 min',
        'Before 10 min',
        'Before 15 min',
        'Before 30 min',
        'Before 1 hour',
        'Custom',
      ];
      if (!validRemindOptions.contains(remindMe)) {
        remindMe = 'None';
      }

      final reminder = Reminder(
        title: title,
        type: type,
        date: date,
        time: time,
        repeat: repeat,
        priority: priority,
        notes: data['notes'] as String? ?? '',
        remindMe: remindMe,
        customRemindTime: customRemindTime,
        createdAt: DateTime.now(),
        isCompleted: false,
        isImportant: type != 'Event' && priority == 'High',
        notificationId: notificationId,
      );

      await box.add(reminder);
      await _notificationService.scheduleNotification(reminder);
      _pendingCreateType = null;

      try {
        if (Get.isRegistered<HomeViewModel>()) {
          Get.find<HomeViewModel>().refreshHomeData();
        }
      } catch (_) {}

      return '✅ $type create ho gaya: **${reminder.title}**\n📅 ${DateFormat('MMM dd, yyyy').format(date)} ${reminder.time}\n\n${_optionalFieldsPromptFor(type)}';
    } catch (e) {
      return '❌ Create nahi ho saka: $e';
    }
  }

  Future<String> _updateTask(Map<String, dynamic> data) async {
    try {
      final box = Hive.box<Reminder>('reminders');
      final oldTitle = (data['oldTitle'] ?? '').toString().trim();

      if (oldTitle.isEmpty) {
        return 'Konsa task update karna hai, uska naam nahi mila.';
      }

      final matches = box.values
          .where((r) => r.title.toLowerCase().contains(oldTitle.toLowerCase()))
          .toList();

      if (matches.isEmpty) {
        return '❌ Koi matching task nahi mila: "$oldTitle"';
      }

      final r = matches.first;

      // Update fields if provided
      if (data['newTitle'] != null && data['newTitle'].toString().isNotEmpty) {
        r.title = data['newTitle'].toString().trim();
      }
      if (data['type'] != null && data['type'].toString().isNotEmpty) {
        r.type = data['type'].toString();
      }
      if (data['date'] != null && data['date'].toString().isNotEmpty) {
        r.date = DateTime.parse(data['date'] as String);
      }
      if (data['time'] != null && data['time'].toString().isNotEmpty) {
        r.time = data['time'] as String;
      }

      final isEvent = r.type == 'Event';
      if (!isEvent &&
          data['priority'] != null &&
          data['priority'].toString().isNotEmpty) {
        r.priority = data['priority'] as String;
        r.isImportant = r.priority == 'High';
      }
      if (!isEvent &&
          data['repeat'] != null &&
          data['repeat'].toString().isNotEmpty) {
        r.repeat = data['repeat'] as String;
      }
      if (data['remindMe'] != null && data['remindMe'].toString().isNotEmpty) {
        r.remindMe = data['remindMe'] as String;
      }
      final customRemindKeys = ['customRemindTime', 'customTime', 'customtime'];
      if (_hasActionKey(data, customRemindKeys)) {
        r.customRemindTime = _actionString(data, customRemindKeys);
      }
      if (data['notes'] != null && data['notes'].toString().isNotEmpty) {
        r.notes = data['notes'] as String;
      }

      if (isEvent) {
        r.repeat = 'None';
        r.priority = 'None';
        r.isImportant = false;
      }

      await r.save();

      // Cancel old notification and schedule new one
      final notifId =
          r.notificationId ?? r.createdAt.millisecondsSinceEpoch ~/ 1000;
      await _notificationService.cancelNotification(notifId);
      await _notificationService.scheduleNotification(r);

      try {
        if (Get.isRegistered<HomeViewModel>()) {
          Get.find<HomeViewModel>().refreshHomeData();
        }
      } catch (_) {}

      if (_pendingMissedReminder != null && _pendingMissedReminder!.key == r.key) {
        _pendingMissedReminder = null;
      }

      return '✅ Update kar diya: **${r.title}**\n📅 ${DateFormat('MMM dd, yyyy').format(r.date)} ${r.time}';
    } catch (e) {
      return '❌ Update nahi ho saka: $e';
    }
  }

  Future<String> _deleteTask(String titleQuery) async {
    try {
      final box = Hive.box<Reminder>('reminders');
      final matches = box.values
          .where(
            (r) => r.title.toLowerCase().contains(titleQuery.toLowerCase()),
          )
          .toList();

      if (matches.isEmpty) {
        return '❌ Koi matching task nahi mila: "$titleQuery"';
      }

      final r = matches.first;
      final notifId =
          r.notificationId ?? r.createdAt.millisecondsSinceEpoch ~/ 1000;
      await _notificationService.cancelNotification(notifId);
      await r.delete();

      if (_pendingMissedReminder != null && _pendingMissedReminder!.key == r.key) {
        _pendingMissedReminder = null;
      }

      return '🗑️ Task delete kar diya: **${r.title}**';
    } catch (e) {
      return '❌ Delete nahi ho saka: $e';
    }
  }

  Future<String> _completeTask(String titleQuery) async {
    try {
      final box = Hive.box<Reminder>('reminders');
      final matches = box.values
          .where(
            (r) =>
                !r.isCompleted &&
                r.title.toLowerCase().contains(titleQuery.toLowerCase()),
          )
          .toList();

      if (matches.isEmpty) {
        return '❌ Koi matching pending task nahi mila: "$titleQuery"';
      }

      final r = matches.first;
      // Check if the task is missed
      bool isMissedTask = false;
      try {
        if (Get.isRegistered<HomeViewModel>()) {
          final hv = Get.find<HomeViewModel>();
          isMissedTask = hv.isMissed(r);
        }
      } catch (_) {}

      if (isMissedTask) {
        _pendingMissedReminder = r;
        // Prompt user for confirmation instead of completing automatically
        return _bilingual('🔔 Ye ${r.type} missed hai: "${r.title}". Kya aap ise complete karna chahte hain ya reschedule?', '🔔 This ${r.type} is missed: "${r.title}". Would you like to complete it or reschedule?');
      }

      try {
        await Get.find<HomeViewModel>().markAsDone(r);
      } catch (e) {
        r.isCompleted = true;
        await r.save();
      }

      if (_pendingMissedReminder != null && _pendingMissedReminder!.key == r.key) {
        _pendingMissedReminder = null;
      }

      return '✅ Complete kar diya: **${r.title}**';
    } catch (e) {
      return '❌ Complete nahi ho saka: $e';
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void onClose() {
    _saveHistory();
    for (final worker in _voiceWorkers) {
      worker.dispose();
    }
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
