import 'scenario_model.dart';

class BusinessPlanReport {
  BusinessPlanReport({
    required this.businessName,
    required this.location,
    required this.budget,
    required this.sections,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String businessName;
  final String location;
  final String budget;
  final Map<String, String> sections;
  final DateTime createdAt;

  factory BusinessPlanReport.fromJson(Map<String, dynamic> json) {
    return BusinessPlanReport(
      businessName: json['business_name']?.toString() ?? '',
      location: json['location']?.toString() ?? 'India',
      budget: json['budget']?.toString() ?? 'Standard',
      sections: Map<String, String>.from(json['sections'] ?? {}),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'business_name': businessName,
        'location': location,
        'budget': budget,
        'sections': sections,
        'created_at': createdAt.toIso8601String(),
      };
}
