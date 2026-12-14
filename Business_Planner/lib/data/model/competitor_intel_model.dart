class CompetitorIntel {
  final List<Map<String, String>> topCompetitors;
  final List<String> winningPoints;
  final List<String> mustHaveFeatures;
  final String unfairAdvantage;
  final String biggestRisk;
  final DateTime updatedAt;

  CompetitorIntel({
    required this.topCompetitors,
    required this.winningPoints,
    required this.mustHaveFeatures,
    required this.unfairAdvantage,
    required this.biggestRisk,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory CompetitorIntel.fromJson(Map<String, dynamic> json) {
    return CompetitorIntel(
      topCompetitors: List<Map<String, String>>.from(
        (json['top_competitors'] as List? ?? []).map((e) => Map<String, String>.from(e as Map)),
      ),
      winningPoints: List<String>.from(json['winning_points'] ?? []),
      mustHaveFeatures: List<String>.from(json['must_have_features'] ?? []),
      unfairAdvantage: json['unfair_advantage'] ?? '',
      biggestRisk: json['biggest_risk'] ?? '',
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'top_competitors': topCompetitors,
        'winning_points': winningPoints,
        'must_have_features': mustHaveFeatures,
        'unfair_advantage': unfairAdvantage,
        'biggest_risk': biggestRisk,
        'updated_at': updatedAt.toIso8601String(),
      };
}
