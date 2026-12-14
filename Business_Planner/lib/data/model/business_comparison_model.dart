class BusinessComparisonModel {
  final ComparisonSummary comparisonSummary;
  final BusinessDetail business1;
  final BusinessDetail business2;
  final HeadToHead headToHead;
  final FinalVerdict finalVerdict;

  BusinessComparisonModel({
    required this.comparisonSummary,
    required this.business1,
    required this.business2,
    required this.headToHead,
    required this.finalVerdict,
  });

  factory BusinessComparisonModel.fromJson(Map<String, dynamic> json) {
    return BusinessComparisonModel(
      comparisonSummary: ComparisonSummary.fromJson(json['comparison_summary'] ?? {}),
      business1: BusinessDetail.fromJson(json['business_1'] ?? {}),
      business2: BusinessDetail.fromJson(json['business_2'] ?? {}),
      headToHead: HeadToHead.fromJson(json['head_to_head'] ?? {}),
      finalVerdict: FinalVerdict.fromJson(json['final_verdict'] ?? {}),
    );
  }
}

class ComparisonSummary {
  final String winner;
  final String reason;
  final int overallScoreBusiness1;
  final int overallScoreBusiness2;

  ComparisonSummary({
    required this.winner,
    required this.reason,
    required this.overallScoreBusiness1,
    required this.overallScoreBusiness2,
  });

  factory ComparisonSummary.fromJson(Map<String, dynamic> json) {
    return ComparisonSummary(
      winner: json['winner']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      overallScoreBusiness1: json['overall_score_business_1'] is int ? json['overall_score_business_1'] : int.tryParse(json['overall_score_business_1']?.toString() ?? '0') ?? 0,
      overallScoreBusiness2: json['overall_score_business_2'] is int ? json['overall_score_business_2'] : int.tryParse(json['overall_score_business_2']?.toString() ?? '0') ?? 0,
    );
  }
}

class BusinessDetail {
  final String name;
  final String investment;
  final String monthlyProfit;
  final String dailySales;
  final String marketDemand;
  final String competitionLevel;
  final String riskLevel;
  final String scalability;
  final String marketingDifficulty;
  final String customerTraffic;
  final String staffRequirement;
  final String breakEvenTime;
  final int beginnerFriendlyScore;
  final String operationalComplexity;
  final String locationSuitability;
  final String longTermGrowth;
  final int successProbability;
  final List<String> pros;
  final List<String> cons;
  final String aiInsight;

  BusinessDetail({
    required this.name,
    required this.investment,
    required this.monthlyProfit,
    required this.dailySales,
    required this.marketDemand,
    required this.competitionLevel,
    required this.riskLevel,
    required this.scalability,
    required this.marketingDifficulty,
    required this.customerTraffic,
    required this.staffRequirement,
    required this.breakEvenTime,
    required this.beginnerFriendlyScore,
    required this.operationalComplexity,
    required this.locationSuitability,
    required this.longTermGrowth,
    required this.successProbability,
    required this.pros,
    required this.cons,
    required this.aiInsight,
  });

  factory BusinessDetail.fromJson(Map<String, dynamic> json) {
    return BusinessDetail(
      name: json['name']?.toString() ?? '',
      investment: json['investment']?.toString() ?? '',
      monthlyProfit: json['monthly_profit']?.toString() ?? '',
      dailySales: json['daily_sales']?.toString() ?? '',
      marketDemand: json['market_demand']?.toString() ?? '',
      competitionLevel: json['competition_level']?.toString() ?? '',
      riskLevel: json['risk_level']?.toString() ?? '',
      scalability: json['scalability']?.toString() ?? '',
      marketingDifficulty: json['marketing_difficulty']?.toString() ?? '',
      customerTraffic: json['customer_traffic']?.toString() ?? '',
      staffRequirement: json['staff_requirement']?.toString() ?? '',
      breakEvenTime: json['break_even_time']?.toString() ?? '',
      beginnerFriendlyScore: json['beginner_friendly_score'] is int ? json['beginner_friendly_score'] : int.tryParse(json['beginner_friendly_score']?.toString() ?? '0') ?? 0,
      operationalComplexity: json['operational_complexity']?.toString() ?? '',
      locationSuitability: json['location_suitability']?.toString() ?? '',
      longTermGrowth: json['long_term_growth']?.toString() ?? '',
      successProbability: json['success_probability'] is int ? json['success_probability'] : int.tryParse(json['success_probability']?.toString() ?? '0') ?? 0,
      pros: (json['pros'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      cons: (json['cons'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      aiInsight: json['ai_insight']?.toString() ?? '',
    );
  }
}

class HeadToHead {
  final String betterInvestment;
  final String betterProfit;
  final String lowerRisk;
  final String betterScalability;
  final String easierToStart;
  final String betterForLongTerm;
  final String betterForSmallBudget;
  final String bestForBeginners;
  final String bestForFastGrowth;

  HeadToHead({
    required this.betterInvestment,
    required this.betterProfit,
    required this.lowerRisk,
    required this.betterScalability,
    required this.easierToStart,
    required this.betterForLongTerm,
    required this.betterForSmallBudget,
    required this.bestForBeginners,
    required this.bestForFastGrowth,
  });

  factory HeadToHead.fromJson(Map<String, dynamic> json) {
    return HeadToHead(
      betterInvestment: json['better_investment']?.toString() ?? '',
      betterProfit: json['better_profit']?.toString() ?? '',
      lowerRisk: json['lower_risk']?.toString() ?? '',
      betterScalability: json['better_scalability']?.toString() ?? '',
      easierToStart: json['easier_to_start']?.toString() ?? '',
      betterForLongTerm: json['better_for_long_term']?.toString() ?? '',
      betterForSmallBudget: json['better_for_small_budget']?.toString() ?? '',
      bestForBeginners: json['best_for_beginners']?.toString() ?? '',
      bestForFastGrowth: json['best_for_fast_growth']?.toString() ?? '',
    );
  }
}

class FinalVerdict {
  final String recommendedBusiness;
  final String why;
  final String bestScenario;
  final String avoidIf;

  FinalVerdict({
    required this.recommendedBusiness,
    required this.why,
    required this.bestScenario,
    required this.avoidIf,
  });

  factory FinalVerdict.fromJson(Map<String, dynamic> json) {
    return FinalVerdict(
      recommendedBusiness: json['recommended_business']?.toString() ?? '',
      why: json['why']?.toString() ?? '',
      bestScenario: json['best_scenario']?.toString() ?? '',
      avoidIf: json['avoid_if']?.toString() ?? '',
    );
  }
}
