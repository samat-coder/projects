import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../data/model/plan_model.dart';
import '../../data/model/scenario_model.dart';
import '../../app/routes/app_routes.dart';
import '../../data/service/gemini_service.dart';
import '../../data/service/storage_service.dart';

class GeneratingController extends GetxController {
  GeneratingController({GeminiProvider? provider})
      : _provider = provider ?? GeminiProvider();

  final GeminiProvider _provider;
  final PlanStorageService _storage = PlanStorageService();

  final businessType = 'Business'.obs;
  final budgetLabel = 'Startup budget'.obs;
  final locationLabel = 'India market'.obs;
  final progressPercent = 0.obs;
  final activeTipIndex = 0.obs;
  final isFinished = false.obs;
  final errorMessage = ''.obs;
  final usedFallbackReport = false.obs;
  final report = Rxn<BusinessPlanReport>();

  // Scenario simulator fields
  final scenarioVariables = Rxn<ScenarioVariables>();
  final scenarioResult = Rxn<ScenarioRecalcResult>();
  final isExtractingScenario = false.obs;
  final deltaInsight = ''.obs;

  final steps = <ReportStep>[].obs;
  Map<String, String> answers = const {};

  Timer? _tipTimer;

  final tips = const [
    'Local market positioning matters more than broad pricing discounts in early-stage businesses.',
    'Service-based businesses often grow faster when repeat customers are built into the plan.',
    'A clear niche and realistic launch timeline reduces wasted startup spending.',
    'Competitor mapping helps you price smarter instead of just cheaper.',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      if (args['businessType'] is String) {
        final value = (args['businessType'] as String).trim();
        if (value.isNotEmpty) {
          businessType.value = value;
        }
      }
      if (args['answers'] is Map) {
        answers = Map<String, String>.from(args['answers'] as Map);
      }
      if (args['location'] is String) {
        locationLabel.value = args['location'] as String;
      }
      if (args['budget'] is String) {
        budgetLabel.value = args['budget'] as String;
      }
      if (args['report'] is BusinessPlanReport) {
        final existingReport = args['report'] as BusinessPlanReport;
        report.value = existingReport;
        businessType.value = existingReport.businessName;
        locationLabel.value = existingReport.location;
        budgetLabel.value = existingReport.budget;
        isFinished.value = true;
        progressPercent.value = 100;
        // Mark all steps as done
        steps.assignAll(_initialSteps().map((e) => e.copyWith(state: ReportStepState.done)).toList());
      }
    }

    budgetLabel.value = _deriveBudgetLabel();
    locationLabel.value = _deriveLocationLabel();
    steps.assignAll(_initialSteps());
    _startTipRotation();
    if (report.value == null) {
     // generateReport();
    }
  }
  //
  // Future<void> generateReport() async {
  //  // final hadApiKey = _provider.hasApiKey;
  //   steps.assignAll(_initialSteps());
  //   errorMessage.value = '';
  //   usedFallbackReport.value = false;
  //   report.value = null;
  //   isFinished.value = false;
  //   progressPercent.value = 8;
  //   _markStep(0, ReportStepState.inProgress);
  //
  //   try {
  //     await Future<void>.delayed(const Duration(milliseconds: 500));
  //     _markStep(0, ReportStepState.done);
  //     progressPercent.value = 22;
  //
  //     _markStep(1, ReportStepState.inProgress);
  //     await Future<void>.delayed(const Duration(milliseconds: 450));
  //     _markStep(1, ReportStepState.done);
  //     progressPercent.value = 38;
  //
  //     _markStep(2, ReportStepState.inProgress);
  //     await Future<void>.delayed(const Duration(milliseconds: 400));
  //     _markStep(2, ReportStepState.done);
  //     progressPercent.value = 52;
  //
  //     _markStep(3, ReportStepState.inProgress);
  //     await Future<void>.delayed(const Duration(milliseconds: 350));
  //     _markStep(3, ReportStepState.done);
  //     progressPercent.value = 64;
  //
  //     _markStep(4, ReportStepState.inProgress);
  //     await Future<void>.delayed(const Duration(milliseconds: 300));
  //     _markStep(4, ReportStepState.done);
  //     progressPercent.value = 76;
  //
  //     _markStep(5, ReportStepState.inProgress);
  //     //final generatedReport = await _provider.generateBusinessPlanReport(
  //       businessType: businessType.value,
  //       budget: budgetLabel.value,
  //       location: locationLabel.value.replaceAll(' market', ''),
  //       answers: answers,
  //     );
  //     report.value = generatedReport;
  //     scenarioVariables.value = generatedReport.scenarioVariables;
  //     usedFallbackReport.value = !hadApiKey;
  //
  //     // Save to storage
  //     await _storage.savePlan(generatedReport);
  //
  //     _markStep(5, ReportStepState.done);
  //     progressPercent.value = 100;
  //     isFinished.value = true;
  //   } catch (error) {
  //     errorMessage.value = error.toString();
  //     _markFirstIncompleteAsError();
  //     progressPercent.value = progressPercent.value.clamp(0, 96).toInt();
  //   }
  // }

  // Future<void> _extractScenarioVariables() async {
  //   isExtractingScenario.value = true;
  //   try {
  //     final vars = await _provider.extractScenarioVariables(
  //       businessType: businessType.value,
  //       budget: budgetLabel.value,
  //       location: locationLabel.value.replaceAll(' market', ''),
  //       answers: answers,
  //     );
  //     scenarioVariables.value = vars;
  //   } catch (e) {
  //     debugPrint('Scenario extraction failed: $e');
  //   } finally {
  //     isExtractingScenario.value = false;
  //   }
  // }

  // Future<void> recalculateScenario(ScenarioVariables changed) async {
  //   final original = scenarioVariables.value;
  //   final currentReport = report.value;
  //   if (original == null || currentReport == null) return;
  //
  //   isExtractingScenario.value = true;
  //   try {
  //     final result = await _provider.recalculateScenario(
  //       original: original,
  //       changed: changed,
  //       businessType: businessType.value,
  //       location: locationLabel.value.replaceAll(' market', ''),
  //     );
  //     scenarioResult.value = result;
  //
  //     // Generate human-readable delta insight
  //     final insight = await _provider.generateDeltaInsight(
  //       businessName: currentReport.businessName,
  //       oldProfit: original.pricePerUnit * original.customersPerDay * 30 -
  //           (original.monthlyRent + (original.staffCount * 15000) + original.marketingBudget + 20000),
  //       newProfit: result.financials.netProfit,
  //       deltaPercent: result.delta.profitChangePercent,
  //       isViable: result.delta.isViable,
  //     );
  //     deltaInsight.value = insight;
  //   } catch (e) {
  //     debugPrint('Scenario recalc failed: $e');
  //   } finally {
  //     isExtractingScenario.value = false;
  //   }
  // }

  void openSimulator() {
    if (scenarioVariables.value == null) return;
    Get.toNamed(Routes.SIMULATOR);
  }

  void _markStep(int index, ReportStepState state) {
    if (index < 0 || index >= steps.length) return;
    final current = steps[index];
    steps[index] = current.copyWith(state: state);
    steps.refresh();
  }

  void _markFirstIncompleteAsError() {
    final index = steps.indexWhere((step) => step.state != ReportStepState.done);
    if (index != -1) {
      steps[index] = steps[index].copyWith(state: ReportStepState.error);
      steps.refresh();
    }
  }

  List<ReportStep> _initialSteps() {
    final answerCount = answers.length;
    return [
      ReportStep(
        title: 'Understanding your answers',
        subtitle: '$answerCount responses processed',
      ),
      ReportStep(
        title: 'Industry analysis',
        subtitle: '${businessType.value} in ${locationLabel.value}',
      ),
      ReportStep(
        title: 'Market research',
        subtitle: 'Demand, competition, pricing in ${locationLabel.value}',
      ),
      ReportStep(
        title: 'Financial projections',
        subtitle: 'Revenue, costs, breakeven for ${budgetLabel.value}',
      ),
      const ReportStep(
        title: 'Marketing strategy',
        subtitle: 'Channels, pricing, promotions',
      ),
      const ReportStep(
        title: 'Generating final report',
        subtitle: 'Sections, summary, action plan',
      ),
    ];
  }

  String _deriveLocationLabel() {
    final locationAnswer = answers['q3']?.trim();
    if (locationAnswer != null && locationAnswer.isNotEmpty) {
      return '$locationAnswer market';
    }
    return 'India market';
  }

  String _deriveBudgetLabel() {
    final budgetAnswer = answers['q2']?.trim();
    if (budgetAnswer != null && budgetAnswer.isNotEmpty) {
      return budgetAnswer;
    }
    return 'Startup budget';
  }

  void _startTipRotation() {
    _tipTimer?.cancel();
    _tipTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      activeTipIndex.value = (activeTipIndex.value + 1) % tips.length;
    });
  }

  void openFullReport() {
    if (report.value == null) return;
    Get.toNamed(Routes.REPORT_RESULT);
  }

  @override
  void onClose() {
    _tipTimer?.cancel();
    super.onClose();
  }
}

enum ReportStepState { waiting, inProgress, done, error }

class ReportStep {
  const ReportStep({
    required this.title,
    required this.subtitle,
    this.state = ReportStepState.waiting,
  });

  final String title;
  final String subtitle;
  final ReportStepState state;

  ReportStep copyWith({
    String? title,
    String? subtitle,
    ReportStepState? state,
  }) {
    return ReportStep(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      state: state ?? this.state,
    );
  }
}
