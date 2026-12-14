import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:get/get.dart';

import '../../app/theme/responsive.dart';
import '../../app/widget/screen_top_bar.dart';
import '../../data/model/plan_model.dart';
import '../../data/service/ad_frequency_service.dart';
import '../../data/service/ad_manager.dart';
import '../../data/service/pdf_service.dart';
import '../Report_generate/generating_controller.dart';
import '../home/home_controller.dart';
import '../home/widget/home_bottom_nav_bar.dart';
import '../../app/routes/app_routes.dart';
import '../../app/widget/app_loading_indicator.dart';

class ReportResultView extends GetView<GeneratingController> {
  ReportResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      final report = controller.report.value;
      if (report == null) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: const Center(child: AppLoadingIndicator(size: 150)),
        );
      }

      final homeController = Get.find<HomeController>();

      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        bottomNavigationBar: SafeArea(
          child: HomeBottomNavBar(
            currentIndex: homeController.selectedTabIndex.value,
            onSelect: (index) {
              homeController.selectTab(index);
              Get.until((route) => Get.currentRoute == Routes.HOME);
            },
            onCenterTap: homeController.openCreatePlan,
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.inset(),
                  context.gap(20),
                  context.inset(),
                  0,
                ),
                child: ScreenTopBar(
                  title: 'Business Report',
                  onBack: () => Get.back(),
                ),
              ),
              Expanded(
                child: _buildReviewBody(context, report),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildReviewBody(BuildContext context, BusinessPlanReport report) {
    final sections = report.sections;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        context.inset(),
        context.gap(16),
        context.inset(),
        context.gap(28),
      ),
      child: ResponsiveWrap(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeroCard(
              businessType: controller.businessType.value,
              location: controller.locationLabel.value,
              budget: controller.budgetLabel.value,
              summary: sections['market_research'] ?? 'Business Strategy Plan',
            ),
            SizedBox(height: context.gap(24)),

          if (sections.containsKey('market_research'))
            _SectionCard(
              title: '1. 📊 Market Research',
              body: sections['market_research']!,
              icon: Icons.analytics_rounded,
              accentColor: const Color(0xFF10B981), // Green
            ),
          const SizedBox(height: 14),

          if (sections.containsKey('investment_setup'))
            _SectionCard(
              title: '2. 💰 Investment & Setup Cost',
              body: sections['investment_setup']!,
              icon: Icons.account_balance_wallet_rounded,
              accentColor: const Color(0xFFF59E0B), // Orange
            ),
          const SizedBox(height: 14),

          if (sections.containsKey('revenue_profit'))
            _SectionCard(
              title: '3. 💸 Revenue & Profit Analysis',
              body: sections['revenue_profit']!,
              icon: Icons.trending_up_rounded,
              accentColor: const Color(0xFF10B981), // Green
            ),
          const SizedBox(height: 14),

          if (sections.containsKey('expenses'))
            _SectionCard(
              title: '4. 📉 Expenses Breakdown',
              body: sections['expenses']!,
              icon: Icons.receipt_long_rounded,
              accentColor: const Color(0xFFEF4444), // Red
            ),
          const SizedBox(height: 14),

          if (sections.containsKey('marketing'))
            _SectionCard(
              title: '5. 📣 Marketing Strategy',
              body: sections['marketing']!,
              icon: Icons.campaign_rounded,
              accentColor: const Color(0xFFF59E0B), // Orange
            ),
          const SizedBox(height: 14),

          if (sections.containsKey('risk_analysis'))
            _SectionCard(
              title: '6. ⚠️ Risk Analysis',
              body: sections['risk_analysis']!,
              icon: Icons.warning_amber_rounded,
              accentColor: const Color(0xFFEF4444), // Red
            ),
          const SizedBox(height: 14),

          if (sections.containsKey('growth_plan'))
            _SectionCard(
              title: '7. 🚀 Growth & Expansion Plan',
              body: sections['growth_plan']!,
              icon: Icons.auto_awesome_rounded,
              accentColor: const Color(0xFF10B981), // Green
            ),

            SizedBox(height: context.gap(32)),
            _buildActionButtons(context),
            SizedBox(height: context.gap(24)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final theme = Theme.of(context);
    final report = controller.report.value;
    if (report == null) return const SizedBox.shrink();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _sharePdf(context, report),
                icon: Icon(Icons.share, color: theme.colorScheme.onPrimary),
                label: Text('Share Plan',
                    style: TextStyle(color: theme.colorScheme.onPrimary, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _exportPdf(context, report),
                icon: Icon(Icons.download, color: theme.primaryColor),
                label: Text('Export PDF',
                    style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: theme.primaryColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: () => Get.offAllNamed(Routes.HOME),
            icon: Icon(Icons.home_rounded, color: theme.primaryColor),
            label: Text(
              'Go to Home',
              style: TextStyle(
                color: theme.primaryColor,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _exportPdf(BuildContext context, BusinessPlanReport report) async {
    await _runExportPdf(context, report);
  }

  Future<void> _runExportPdf(BuildContext context, BusinessPlanReport report) async {
    final theme = Theme.of(context);

    try {
      final file = await PdfService.generatePdf(report);
      await Get.find<HomeController>().addPdf(report, file.path);
      final shouldShowAd = AdFrequencyService.instance.shouldShowOnInterval(
        'pdf_export_count',
      );

      Get.snackbar(
        '📄 PDF Ready...',
        'Opening your report now',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: theme.cardColor,
        colorText: theme.primaryColor,
        duration: const Duration(seconds: 2),
      );

      Future<void> openPdf() async {
        try {
          await PdfService.openGeneratedFile(file);
        } catch (e) {
          Get.snackbar(
            '❌ Export Failed',
            'Could not generate PDF: $e',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            duration: const Duration(seconds: 10),
          );
        }
      }

      if (shouldShowAd) {
        AdManager.instance.showInterstitialAd(
          onAdClosed: () {
            openPdf();
          },
        );
      } else {
        await openPdf();
      }
    } catch (e) {
      Get.snackbar(
        '❌ Export Failed',
        'Could not generate PDF: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        duration: const Duration(seconds: 10),
      );
    }
  }

  Future<void> _sharePdf(BuildContext context, BusinessPlanReport report) async {
    await _runSharePdf(context, report);
  }

  Future<void> _runSharePdf(BuildContext context, BusinessPlanReport report) async {
    final theme = Theme.of(context);
    Get.snackbar(
      '📤 Preparing Share...',
      'Generating PDF for sharing',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: theme.cardColor,
      colorText: theme.primaryColor,
      duration: const Duration(seconds: 2),
    );

    try {
      final file = await PdfService.generatePdf(report);
      await PdfService.shareGeneratedFile(file, report);
    } catch (e) {
      Get.snackbar(
        '❌ Share Failed',
        'Could not share PDF: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.businessType,
    required this.location,
    required this.budget,
    required this.summary,
  });

  final String businessType;
  final String location;
  final String budget;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient:  LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
            const Color(0xFF0F172A),
            const Color(0xFF1E293B),
            const Color(0xFF111827),
          ]
              : [
            const Color(0xFFEAF3FF),
            const Color(0xFFF8FBFF),
            Colors.white,
          ],
        ),
        border: Border.all(
          color: theme.primaryColor.withValues(alpha: 0.3),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroChip(label: businessType),
              _HeroChip(label: location),
              _HeroChip(label: budget),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            'Strategy Executive Summary',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),

          const SizedBox(height: 10),

          MarkdownBody(
            data: summary,
            styleSheet: MarkdownStyleSheet(
              p: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                height: 1.6,
              ),
              strong: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.15)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: theme.primaryColor,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.body,
    required this.icon,
    this.accentColor,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = accentColor ?? theme.primaryColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? color.withValues(alpha: 0.1) : color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.1)),
        boxShadow: isDark ? [] : [
          BoxShadow(
            color: color.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          MarkdownBody(
            data: body.isEmpty ? 'Generating insight...' : body,
            styleSheet: MarkdownStyleSheet(
              p: theme.textTheme.bodyMedium?.copyWith(fontSize: 16, height: 1.6),
              strong: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
