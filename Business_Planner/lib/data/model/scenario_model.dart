class ScenarioVariables {
  const ScenarioVariables({
    required this.pricePerUnit,
    required this.customersPerDay,
    required this.monthlyRent,
    required this.staffCount,
    required this.marketingBudget,
  });

  final double pricePerUnit;
  final int customersPerDay;
  final double monthlyRent;
  final int staffCount;
  final double marketingBudget;

  factory ScenarioVariables.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) {
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0;
      return 0;
    }

    int toInt(dynamic v) {
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    return ScenarioVariables(
      pricePerUnit: toDouble(json['price_per_unit']),
      customersPerDay: toInt(json['customers_per_day']),
      monthlyRent: toDouble(json['monthly_rent']),
      staffCount: toInt(json['staff_count']),
      marketingBudget: toDouble(json['marketing_budget']),
    );
  }

  Map<String, dynamic> toJson() => {
        'price_per_unit': pricePerUnit,
        'customers_per_day': customersPerDay,
        'monthly_rent': monthlyRent,
        'staff_count': staffCount,
        'marketing_budget': marketingBudget,
      };

  ScenarioVariables copyWith({
    double? pricePerUnit,
    int? customersPerDay,
    double? monthlyRent,
    int? staffCount,
    double? marketingBudget,
  }) {
    return ScenarioVariables(
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      customersPerDay: customersPerDay ?? this.customersPerDay,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      staffCount: staffCount ?? this.staffCount,
      marketingBudget: marketingBudget ?? this.marketingBudget,
    );
  }
}

class ScenarioFinancials {
  const ScenarioFinancials({
    required this.monthlyRevenue,
    required this.monthlyCosts,
    required this.netProfit,
    required this.breakEvenDay,
    required this.profitMarginPercent,
  });

  final double monthlyRevenue;
  final double monthlyCosts;
  final double netProfit;
  final int breakEvenDay;
  final double profitMarginPercent;

  factory ScenarioFinancials.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) {
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0;
      return 0;
    }

    int toInt(dynamic v) {
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    return ScenarioFinancials(
      monthlyRevenue: toDouble(json['monthly_revenue']),
      monthlyCosts: toDouble(json['monthly_costs']),
      netProfit: toDouble(json['net_profit']),
      breakEvenDay: toInt(json['break_even_day']),
      profitMarginPercent: toDouble(json['profit_margin_percent']),
    );
  }

  Map<String, dynamic> toJson() => {
        'monthly_revenue': monthlyRevenue,
        'monthly_costs': monthlyCosts,
        'net_profit': netProfit,
        'break_even_day': breakEvenDay,
        'profit_margin_percent': profitMarginPercent,
      };
}

class ScenarioDelta {
  const ScenarioDelta({
    required this.revenueChangePercent,
    required this.profitChangePercent,
    required this.isViable,
  });

  final double revenueChangePercent;
  final double profitChangePercent;
  final bool isViable;

  factory ScenarioDelta.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) {
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0;
      return 0;
    }

    return ScenarioDelta(
      revenueChangePercent: toDouble(json['revenue_change_percent']),
      profitChangePercent: toDouble(json['profit_change_percent']),
      isViable: json['is_viable'] == true || json['is_viable'].toString().toLowerCase() == 'true',
    );
  }

  Map<String, dynamic> toJson() => {
        'revenue_change_percent': revenueChangePercent,
        'profit_change_percent': profitChangePercent,
        'is_viable': isViable,
      };
}

class ScenarioRecalcResult {
  const ScenarioRecalcResult({
    required this.financials,
    required this.riskScore,
    required this.riskReason,
    required this.aiInsight,
    required this.delta,
    required this.suggestion,
  });

  final ScenarioFinancials financials;
  final String riskScore;
  final String riskReason;
  final String aiInsight;
  final ScenarioDelta delta;
  final String suggestion;

  factory ScenarioRecalcResult.fromJson(Map<String, dynamic> json) {
    return ScenarioRecalcResult(
      financials: ScenarioFinancials.fromJson(json['financials'] as Map<String, dynamic>? ?? {}),
      riskScore: json['risk_score']?.toString() ?? 'medium',
      riskReason: json['risk_reason']?.toString() ?? '',
      aiInsight: json['ai_insight']?.toString() ?? '',
      delta: ScenarioDelta.fromJson(json['delta'] as Map<String, dynamic>? ?? {}),
      suggestion: json['suggestion']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'financials': financials.toJson(),
        'risk_score': riskScore,
        'risk_reason': riskReason,
        'ai_insight': aiInsight,
        'delta': delta.toJson(),
        'suggestion': suggestion,
      };
}
