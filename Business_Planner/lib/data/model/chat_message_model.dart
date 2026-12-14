class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.text,
    this.referencedSection,
  });

  final String role; // 'user' or 'assistant'
  final String text;
  final String? referencedSection;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        role: json['role']?.toString() ?? 'user',
        text: json['text']?.toString() ?? '',
        referencedSection: json['referenced_section']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'role': role,
        'text': text,
        if (referencedSection != null) 'referenced_section': referencedSection,
      };

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}
