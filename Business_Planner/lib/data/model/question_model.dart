class QuestionModel {
  const QuestionModel({
    required this.id,
    required this.questionNumber,
    required this.prompt,
    this.quickReplies = const [],
  });

  final String id;
  final int questionNumber;
  final String prompt;
  final List<String> quickReplies;

  QuestionModel copyWith({
    String? id,
    int? questionNumber,
    String? prompt,
    List<String>? quickReplies,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      questionNumber: questionNumber ?? this.questionNumber,
      prompt: prompt ?? this.prompt,
      quickReplies: quickReplies ?? this.quickReplies,
    );
  }

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    final rawNum = json['num'];
    final rawPrompt = json['question'];
    final rawQuickReplies = json['quickReplies'];

    return QuestionModel(
      id: 'q${rawNum ?? 0}',
      questionNumber: rawNum is num ? rawNum.toInt() : 0,
      prompt: rawPrompt?.toString() ?? '',
      quickReplies: rawQuickReplies is List
          ? rawQuickReplies.map((item) => item.toString()).toList()
          : const [],
    );
  }
}
