import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'business_competitor_controller.dart';
import '../../data/model/business_comparison_model.dart';
import '../../app/widget/screen_top_bar.dart';
import '../../app/widget/app_loading_indicator.dart';

class BusinessCompetitorView extends GetView<BusinessCompetitorController> {
  const BusinessCompetitorView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: ScreenTopBar(
                title: 'Business Comparison',
                onBack: () => Get.back(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInputSection(context),
                    const SizedBox(height: 24),
                    Obx(() {
                      if (controller.isLoading.value) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: AppLoadingIndicator(size: 100),
                          ),
                        );
                      }
                      if (controller.comparisonResult.value != null) {
                        return _buildComparisonResult(context, controller.comparisonResult.value!);
                      }
                      return const SizedBox.shrink();
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
        boxShadow: theme.brightness == Brightness.light
            ? const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Business 1',
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 16),
              ),
              if (controller.savedPlans.isNotEmpty)
                TextButton(
                  onPressed: () => _showSavedPlansDialog(context, 1),
                  child: Text(
                    'Use Saved Plan',
                    style: TextStyle(
                      color: theme.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          _buildTextField(
            context: context,
            controller: controller.business1Controller,
            label: '',
            hint: 'Enter Business 1',
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Business 2',
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 16),
              ),
              if (controller.savedPlans.isNotEmpty)
                TextButton(
                  onPressed: () => _showSavedPlansDialog(context, 2),
                  child: Text(
                    'Use Saved Plan',
                    style: TextStyle(
                      color: theme.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          _buildTextField(
            context: context,
            controller: controller.business2Controller,
            label: '',
            hint: 'Enter Business 2',
          ),
          const SizedBox(height: 16),
          _buildTextField(
            context: context,
            controller: controller.locationController,
            label: 'Location',
            hint: 'e.g. Mumbai, India',
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: controller.compare,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Compare Businesses',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSavedPlansDialog(BuildContext context, int target) {
    final theme = Theme.of(context);
    Get.dialog(
      AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Select a Saved Plan', style: theme.textTheme.titleLarge),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: controller.savedPlans.length,
            itemBuilder: (context, index) {
              final plan = controller.savedPlans[index];
              return ListTile(
                title: Text(
                  plan.businessName,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Created on ${plan.createdAt.day}/${plan.createdAt.month}/${plan.createdAt.year}',
                  style: theme.textTheme.bodyMedium,
                ),
                onTap: () {
                  if (target == 1) {
                    controller.selectSavedPlan1(plan);
                  } else {
                    controller.selectSavedPlan2(plan);
                  }
                  Get.back();
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Text(
            label,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 14),
          ),
        if (label.isNotEmpty) const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: theme.textTheme.bodyMedium,
            filled: true,
            fillColor: theme.inputDecorationTheme.fillColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonResult(BuildContext context, BusinessComparisonModel result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildWinnerCard(result.comparisonSummary, result),
        const SizedBox(height: 24),
        _buildDetailTable(context, result),
        const SizedBox(height: 24),
        _buildHeadToHeadSection(context, result.headToHead),
        const SizedBox(height: 24),
        _buildProsConsSection(context, result.business1, result.business2),
        const SizedBox(height: 24),
        _buildFinalVerdictCard(context, result.finalVerdict),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildWinnerCard(ComparisonSummary summary, BusinessComparisonModel result) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A72FF), Color(0xFF8B5CFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _resolveWinnerName(summary.winner, result),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            summary.reason,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildScoreIndicator(
                controller.comparisonResult.value?.business1.name ?? 'Business 1',
                summary.overallScoreBusiness1,
              ),
              const SizedBox(width: 20),
              _buildScoreIndicator(
                controller.comparisonResult.value?.business2.name ?? 'Business 2',
                summary.overallScoreBusiness2,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScoreIndicator(String label, int score) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: score / 100,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$score%',
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTable(BuildContext context, BusinessComparisonModel result) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
        boxShadow: theme.brightness == Brightness.light
            ? const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Table(
          border: TableBorder(
            horizontalInside: BorderSide(color: theme.dividerColor, width: 1),
          ),
          children: [
            _buildTableHeader(context, result.business1.name, result.business2.name),
            _buildTableRow(context, 'Investment', result.business1.investment, result.business2.investment),
            _buildTableRow(context, 'Monthly Profit', result.business1.monthlyProfit, result.business2.monthlyProfit),
            _buildTableRow(context, 'Daily Sales', result.business1.dailySales, result.business2.dailySales),
            _buildTableRow(context, 'Market Demand', result.business1.marketDemand, result.business2.marketDemand),
            _buildTableRow(context, 'Competition', result.business1.competitionLevel, result.business2.competitionLevel),
            _buildTableRow(context, 'Risk Level', result.business1.riskLevel, result.business2.riskLevel),
            _buildTableRow(context, 'Scalability', result.business1.scalability, result.business2.scalability),
          ],
        ),
      ),
    );
  }

  TableRow _buildTableHeader(BuildContext context, String name1, String name2) {
    final theme = Theme.of(context);
    return TableRow(
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Metric',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            name1,
            style: TextStyle(fontWeight: FontWeight.w800, color: theme.primaryColor, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            name2,
            style: TextStyle(fontWeight: FontWeight.w800, color: theme.primaryColor, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  TableRow _buildTableRow(BuildContext context, String metric, String val1, String val2) {
    final theme = Theme.of(context);
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            metric,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(val1, style: theme.textTheme.bodyLarge?.copyWith(fontSize: 13)),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(val2, style: theme.textTheme.bodyLarge?.copyWith(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildHeadToHeadSection(BuildContext context, HeadToHead h2h) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            'Head-to-Head Comparison',
            style: theme.textTheme.headlineMedium?.copyWith(fontSize: 18),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.dividerColor),
            boxShadow: theme.brightness == Brightness.light
                ? const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ]
                : [],
          ),
          child: Column(
            children: [
              _buildH2HItem(context, 'Better Investment', h2h.betterInvestment),
              _buildH2HItem(context, 'Higher Profit', h2h.betterProfit),
              _buildH2HItem(context, 'Lower Risk', h2h.lowerRisk),
              _buildH2HItem(context, 'Best for Beginners', h2h.bestForBeginners),
              _buildH2HItem(context, 'Long-term Potential', h2h.betterForLongTerm, isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildH2HItem(BuildContext context, String label, String value, {bool isLast = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.bolt_rounded, color: theme.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProsConsSection(BuildContext context, BusinessDetail b1, BusinessDetail b2) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildBusinessProsCons(context, b1.name, b1.pros, b1.cons)),
        const SizedBox(width: 16),
        Expanded(child: _buildBusinessProsCons(context, b2.name, b2.pros, b2.cons)),
      ],
    );
  }

  Widget _buildBusinessProsCons(BuildContext context, String name, List<String> pros, List<String> cons) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18

              , color: theme.primaryColor),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        ...pros.map((p) => _buildBulletPoint(context, p, Colors.green)),
        const SizedBox(height: 8),
        ...cons.map((c) => _buildBulletPoint(context, c, Colors.red)),
      ],
    );
  }

  Widget _buildBulletPoint(BuildContext context, String text, Color color) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalVerdictCard(BuildContext context, FinalVerdict verdict) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Final Verdict',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 18,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            verdict.why,
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 16),
          _buildVerdictDetail(context, 'Best Scenario', verdict.bestScenario),
          _buildVerdictDetail(context, 'Avoid If', verdict.avoidIf, isLast: true),
        ],
      ),
    );
  }

  Widget _buildVerdictDetail(BuildContext context, String label, String text, {bool isLast = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                color: theme.primaryColor,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            TextSpan(
              text: text,
              style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  String _resolveWinnerName(String winner, BusinessComparisonModel result) {
    final w = winner.toLowerCase();
    if (w.contains('business 1')) return result.business1.name;
    if (w.contains('business 2')) return result.business2.name;
    return winner;
  }
}