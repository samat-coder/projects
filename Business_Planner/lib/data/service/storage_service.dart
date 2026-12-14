import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/plan_model.dart';

class PlanStorageService {
  static const String _storageKey = 'saved_plans';
  final _storage = GetStorage();

  /// Saves a business plan report and persists its business context for AI features.
  Future<void> savePlan(BusinessPlanReport report) async {
    try {
      final plans = getAllPlans();
      final index =
          plans.indexWhere((p) => p.businessName == report.businessName);
      if (index != -1) {
        plans[index] = report;
      } else {
        plans.insert(0, report);
      }

      await _storage.write(
        _storageKey,
        plans.map((e) => e.toJson()).toList(),
      );
      await _saveLatestBusinessContext(report);
    } catch (_) {}
  }

  /// Returns every saved business plan report from local storage.
  List<BusinessPlanReport> getAllPlans() {
    final raw = _storage.read<List>(_storageKey);
    if (raw == null) return [];
    return raw
        .map((e) => BusinessPlanReport.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Deletes a plan by business name.
  Future<void> deletePlan(String businessName) async {
    try {
      final plans = getAllPlans();
      plans.removeWhere((p) => p.businessName == businessName);
      await _storage.write(_storageKey, plans.map((e) => e.toJson()).toList());
    } catch (_) {}
  }

  /// Clears all saved plans from local storage.
  Future<void> clearAll() async {
    try {
      await _storage.remove(_storageKey);
    } catch (_) {}
  }

  /// Saves the latest report context so AI recommendations can auto-fetch later.
  Future<void> _saveLatestBusinessContext(BusinessPlanReport report) async {
    try {
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final String combinedSections = report.sections.entries
          .map((entry) => '${entry.key}\n${entry.value}')
          .join('\n');
      final String revenueSource = _sectionText(
        report: report,
        candidates: <String>['revenue_profit', 'revenue', 'profit'],
        fallback: combinedSections,
      );
      final String expensesSource = _sectionText(
        report: report,
        candidates: <String>['expenses', 'expense'],
        fallback: combinedSections,
      );
      final String growthSource = _sectionText(
        report: report,
        candidates: <String>['growth_plan', 'market_research', 'revenue_profit'],
        fallback: combinedSections,
      );
      final int budgetValue = _extractRupeeAmount(report.budget) ?? 100000;
      final int revenueValue =
          _extractRupeeAmount(revenueSource) ?? (budgetValue * 3) ~/ 2;
      final int expensesValue =
          _extractRupeeAmount(expensesSource) ?? (revenueValue * 60) ~/ 100;
      final int growthRate = _extractPercent(growthSource) ?? 10;

      await preferences.setString('last_business_type', report.businessName);
      await preferences.setString('last_location', report.location);
      await preferences.setString('last_revenue', revenueValue.toString());
      await preferences.setString('last_expenses', expensesValue.toString());
      await preferences.setString('last_growth_rate', growthRate.toString());
      await preferences.setString(
        'market_alert_business_type',
        report.businessName,
      );
      await preferences.setString('market_alert_location', report.location);
    } catch (_) {}
  }

  /// Finds the most relevant report section text for extracting saved metrics.
  String _sectionText({
    required BusinessPlanReport report,
    required List<String> candidates,
    required String fallback,
  }) {
    for (final entry in report.sections.entries) {
      final key = entry.key.toLowerCase();
      if (candidates.any(key.contains)) {
        return entry.value;
      }
    }
    return fallback;
  }

  /// Extracts the first rupee amount from report text and normalizes commas.
  int? _extractRupeeAmount(String input) {
    try {
      final RegExp regExp = RegExp(r'₹\s*([\d,]+)|Rs\.?\s*([\d,]+)', caseSensitive: false);
      final RegExpMatch? match = regExp.firstMatch(input);
      final String? rawValue = match?.group(1) ?? match?.group(2);
      if (rawValue == null) {
        return null;
      }
      return int.tryParse(rawValue.replaceAll(',', ''));
    } catch (_) {
      return null;
    }
  }

  /// Extracts the first percentage value from report text.
  int? _extractPercent(String input) {
    try {
      final RegExp regExp = RegExp(r'(\d{1,3})\s*%');
      final RegExpMatch? match = regExp.firstMatch(input);
      if (match == null) {
        return null;
      }
      return int.tryParse(match.group(1) ?? '');
    } catch (_) {
      return null;
    }
  }
}
