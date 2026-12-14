/// Holds 12-month time-series data for a financial metric
class MonthlyDataPoint {
  final String month; // "Jan", "Feb", etc.
  final double revenue;
  final double expenses;
  final double profit;

  MonthlyDataPoint({
    required this.month,
    required this.revenue,
    required this.expenses,
    required this.profit,
  });

  factory MonthlyDataPoint.fromJson(Map<String, dynamic> json) {
    return MonthlyDataPoint(
      month: json['month']?.toString() ?? '',
      revenue: (json['revenue'] ?? 0).toDouble(),
      expenses: (json['expenses'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
    );
  }
}

class BusinessAnalytics {
  // Summary KPIs
  final double estimatedRevenue;
  final double estimatedExpenses;
  final double estimatedProfit;
  final double marketDemand; // 0.0 to 1.0
  final double competitionLevel; // 0.0 to 1.0
  final double growthRate;
  final int healthScore;

  // 12-month chart data — 3 real lines
  final List<MonthlyDataPoint> monthlyData;

  // Expense breakdown category → amount (₹)
  final Map<String, double> expenseBreakdown;

  // Competitor comparison metric → [myScore, competitorScore] 0.0–1.0
  final Map<String, List<double>> comparison;

  // AI market insights
  final List<String> insights;

  // Customer stats
  final String peakHours;
  final String returningPercent;
  final String ageGroup;
  final String peakTime;

  // Goals label → progress 0.0–1.0
  final Map<String, double> goals;

  // Goal labels → current/target amounts
  final Map<String, String> goalAmounts;

  // Health indicators
  final String profitabilityLabel;
  final String marketingLabel;
  final String competitionLabel;
  final String growthLabel;

  // Competitor name
  final String competitorName;
  final String competitorInsight;

  BusinessAnalytics({
    required this.estimatedRevenue,
    required this.estimatedExpenses,
    required this.estimatedProfit,
    required this.marketDemand,
    required this.competitionLevel,
    required this.growthRate,
    required this.healthScore,
    required this.monthlyData,
    required this.expenseBreakdown,
    required this.comparison,
    required this.insights,
    required this.peakHours,
    required this.returningPercent,
    required this.ageGroup,
    required this.peakTime,
    required this.goals,
    required this.goalAmounts,
    required this.profitabilityLabel,
    required this.marketingLabel,
    required this.competitionLabel,
    required this.growthLabel,
    required this.competitorName,
    required this.competitorInsight,
  });

  factory BusinessAnalytics.fromJson(Map<String, dynamic> json) {
    final monthly = (json['monthly_data'] as List? ?? [])
        .map((e) => MonthlyDataPoint.fromJson(e))
        .toList();

    return BusinessAnalytics(
      estimatedRevenue: (json['estimated_revenue'] ?? 0).toDouble(),
      estimatedExpenses: (json['estimated_expenses'] ?? 0).toDouble(),
      estimatedProfit: (json['estimated_profit'] ?? 0).toDouble(),
      marketDemand: (json['market_demand'] ?? 0.5).toDouble(),
      competitionLevel: (json['competition_level'] ?? 0.5).toDouble(),
      growthRate: (json['growth_rate'] ?? 0).toDouble(),
      healthScore: (json['health_score'] ?? 60).toInt(),
      monthlyData: monthly,
      expenseBreakdown: Map<String, double>.from(
          (json['expense_breakdown'] ?? {}).map((k, v) => MapEntry(k, (v ?? 0).toDouble()))),
      comparison: Map<String, List<double>>.from(
          (json['comparison'] ?? {}).map((k, v) => MapEntry(k, List<double>.from((v as List).map((e) => (e ?? 0).toDouble()))))),
      insights: List<String>.from(json['insights'] ?? []),
      peakHours: json['peak_hours']?.toString() ?? 'N/A',
      returningPercent: json['returning_customers']?.toString() ?? 'N/A',
      ageGroup: json['age_group']?.toString() ?? 'N/A',
      peakTime: json['peak_time']?.toString() ?? 'N/A',
      goals: Map<String, double>.from(
          (json['goals'] ?? {}).map((k, v) => MapEntry(k, (v ?? 0).toDouble()))),
      goalAmounts: Map<String, String>.from(
          (json['goal_amounts'] ?? {}).map((k, v) => MapEntry(k, v.toString()))),
      profitabilityLabel: json['profitability_label']?.toString() ?? 'N/A',
      marketingLabel: json['marketing_label']?.toString() ?? 'N/A',
      competitionLabel: json['competition_label']?.toString() ?? 'N/A',
      growthLabel: json['growth_label']?.toString() ?? 'N/A',
      competitorName: json['competitor_name']?.toString() ?? 'Competitor',
      competitorInsight: json['competitor_insight']?.toString() ?? '',
    );
  }
}
