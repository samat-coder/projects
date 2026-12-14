class AiRecommendation {
  final String insight;
  final String action;
  final String priority;

  const AiRecommendation({
    required this.insight,
    required this.action,
    required this.priority,
  });

  /// Creates an [AiRecommendation] from a JSON map.
  factory AiRecommendation.fromJson(Map<String, dynamic> json) {
    return AiRecommendation(
      insight: json['insight']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      priority: json['priority']?.toString().toLowerCase() ?? 'low',
    );
  }

  /// Converts this [AiRecommendation] into a JSON map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'insight': insight,
      'action': action,
      'priority': priority,
    };
  }
}
