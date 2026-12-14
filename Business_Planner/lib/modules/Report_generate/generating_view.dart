import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/widget/screen_top_bar.dart';
import 'generating_controller.dart';
import 'widgets/did_you_know_tip.dart';
import 'widgets/step_progress_list.dart';
import '../../app/widget/app_loading_indicator.dart';

class GeneratingView extends GetView<GeneratingController> {
  const GeneratingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Background glows using primary color
            Positioned(
              top: -90,
              left: -70,
              child: _BackgroundGlow(
                size: 240,
                colors: [theme.primaryColor.withValues(alpha: 0.12), theme.primaryColor.withValues(alpha: 0)],
              ),
            ),
            Positioned(
              top: 140,
              right: -55,
              child: _BackgroundGlow(
                size: 180,
                colors: [theme.primaryColor.withValues(alpha: 0.08), theme.primaryColor.withValues(alpha: 0)],
              ),
            ),
            Obx(
              () => Stack(
                children: [
                  SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      18, 10, 18,
                      controller.isFinished.value && controller.report.value != null ? 120 : 24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ScreenTopBar(
                              title: 'Generating Report',
                              onBack: Get.back,
                            ),
                            const SizedBox(height: 16),
                            _TopProgressHero(
                              percent: controller.progressPercent.value,
                              businessType: controller.businessType.value,
                              location: controller.locationLabel.value,
                            ),
                            const SizedBox(height: 22),
                            _CurrentTaskCard(
                              percent: controller.progressPercent.value,
                              steps: controller.steps.toList(),
                            ),
                            const SizedBox(height: 16),
                            StepProgressList(
                              steps: controller.steps.toList(),
                            ),
                            const SizedBox(height: 14),
                            DidYouKnowTip(
                              tip: controller.tips[controller.activeTipIndex.value],
                            ),
                            if (controller.isFinished.value && controller.usedFallbackReport.value) ...[
                              const SizedBox(height: 14),
                              const _FallbackInfoCard(),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (controller.isFinished.value && controller.report.value != null)
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 0,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  theme.scaffoldBackgroundColor.withValues(alpha: 0),
                                  theme.scaffoldBackgroundColor,
                                  theme.scaffoldBackgroundColor,
                                ],
                              ),
                            ),
                            child: SafeArea(
                              top: false,
                              child: SizedBox(
                                height: 56,
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: controller.openFullReport,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    elevation: 0,
                                    shadowColor: theme.primaryColor.withValues(alpha: 0.3),
                                  ),
                                  child: Text(
                                    'View Full Report',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: theme.colorScheme.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopProgressHero extends StatelessWidget {
  const _TopProgressHero({
    required this.percent,
    required this.businessType,
    required this.location,
  });

  final int percent;
  final String businessType;
  final String location;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: percent / 100),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return SizedBox(
              width: 122,
              height: 122,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 108,
                    height: 108,
                    child: AppLoadingIndicator(size: 90),
                  ),
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.cardColor,
                      boxShadow: isDark ? [] : [
                        BoxShadow(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.rocket_launch_rounded,
                      size: 28,
                      color: theme.primaryColor,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        Text(
          'Building your plan...',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(fontSize: 22, height: 1.15),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront_outlined, size: 15, color: theme.primaryColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '$businessType • $location',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CurrentTaskCard extends StatelessWidget {
  const _CurrentTaskCard({
    required this.percent,
    required this.steps,
  });

  final int percent;
  final List<ReportStep> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    ReportStep? activeStep;
    for (final step in steps) {
      if (step.state == ReportStepState.inProgress) {
        activeStep = step;
        break;
      }
    }
    activeStep ??= steps.isNotEmpty ? steps.last : null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
        boxShadow: isDark ? [] : [
          BoxShadow(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.07),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CURRENT TASK',
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  activeStep?.title ?? 'Generating report',
                  style: theme.textTheme.titleLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w800, height: 1.2),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: theme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            activeStep?.subtitle ?? 'Please wait while your report is prepared.',
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 8,
              backgroundColor: theme.primaryColor.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _FallbackInfoCard extends StatelessWidget {
  const _FallbackInfoCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.errorContainer),
      ),
      child: Text(
        'Gemini API key was not available, so this report was generated from the reviewed answers using the built-in planner logic.',
        style: TextStyle(
          fontSize: 12.5,
          height: 1.45,
          color: theme.colorScheme.onErrorContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _BackgroundGlow extends StatelessWidget {
  const _BackgroundGlow({
    required this.size,
    required this.colors,
  });

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}
