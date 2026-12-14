import 'package:businessplanner/modules/quetion_answer%20review/que_ans_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/widget/app_loading_indicator.dart';
import '../../home/home_controller.dart';
import '../../home/widget/home_bottom_nav_bar.dart';


class ScreenTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onBack;
  const ScreenTopBar({required this.title, required this.onBack, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
        boxShadow: Get.isDarkMode
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: theme.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 34),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}

class WizardView extends GetView<WizardController> {
  const WizardView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<WizardController>()) Get.put(WizardController());
    final theme = Theme.of(context);

    return Obx(() {
      final step = controller.currentStep.value;
      final isChat = step >= 3;

      return WillPopScope(
        onWillPop: controller.handleBackNavigation,
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                      child: _buildTopHeader(
                        title: isChat ? 'AI Advisor' : 'Setup Plan',
                      ),
                    ),
                    Expanded(
                      child: isChat ? _buildChatFlow(context) : _buildQuestionFlow(context, step),
                    ),
                  ],
                ),
                if (isChat) _buildFixedBottomButton(context),
                _buildGeneratingOverlay(context),
              ],
            ),
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isChat) _buildFormBottomNav(context, step),
              SafeArea(
                child: HomeBottomNavBar(
                  currentIndex: Get.find<HomeController>().selectedTabIndex.value,
                  onSelect: (index) {
                    Get.find<HomeController>().selectTab(index);
                    Get.until((route) => Get.currentRoute == Routes.HOME);
                  },
                  onCenterTap: Get.find<HomeController>().openCreatePlan,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFixedBottomButton(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned(
      bottom: 24,
      left: 16,
      right: 16,
      child: Obx(() {
        if (controller.isGeneratingPlan.value || controller.planAnswers.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: theme.primaryColor,
            boxShadow: [
              BoxShadow(
                color: theme.primaryColor.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: controller.isGeneratingReport.value ? null : controller.generateReport,
              borderRadius: BorderRadius.circular(20),
              child: const Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                    SizedBox(width: 12),
                    Text(
                      'Generate Report',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildGeneratingOverlay(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      if (!controller.isGeneratingReport.value) return const SizedBox.shrink();

      return Container(
        color: Colors.black.withValues(alpha: 0.8),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               const AppLoadingIndicator(size: 100),
              const SizedBox(height: 24),
              const Text(
                'Generating Professional Report',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Analyzing market data...',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTopHeader({required String title}) {
    return ScreenTopBar(title: title, onBack: controller.onBackPressed);
  }

  Widget _buildQuestionFlow(BuildContext context, int step) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _buildStepper(context, step),
        const SizedBox(height: 14),
        Text(
          'Answer these 3 questions to set up your plan.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _buildStepCard(context, step),
        ),
      ],
    );
  }

  Widget _buildChatFlow(BuildContext context) {
    if (controller.isGeneratingPlan.value) {
      return const Center(child: AppLoadingIndicator(size: 120));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: _buildStepper(context, 3),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _buildPlanList(context),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanList(BuildContext context) {
    final theme = Theme.of(context);
    final answers = controller.planAnswers;
    if (answers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Text('No plan generated yet. Please go back and submit your details.', style: theme.textTheme.bodyLarge),
      );
    }

    final entries = answers.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📋 Your Business Plan',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...List.generate(entries.length, (index) {
          final entry = entries[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.dividerColor),
              boxShadow: Get.isDarkMode ? [] : [
                BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Q${index + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: theme.primaryColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, height: 1.3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 80),
      ],
    );
  }


  Widget _buildStepper(BuildContext context, int current) {
    final theme = Theme.of(context);
    const steps = ['1', '2', '3', '4'];
    return Row(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          final lineIndex = index ~/ 2;
          final isActive = lineIndex < current;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 3,
              color: isActive ? theme.primaryColor : theme.dividerColor,
            ),
          );
        }
        final stepIndex = index ~/ 2;
        final isCurrent = stepIndex == current;
        final isDone = stepIndex < current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCurrent || isDone ? theme.primaryColor : theme.cardColor,
            border: Border.all(
              color: isCurrent || isDone ? theme.primaryColor : theme.dividerColor,
              width: 2,
            ),
            boxShadow: isCurrent
                ? [BoxShadow(color: theme.primaryColor.withValues(alpha: 0.2), blurRadius: 14, offset: const Offset(0, 6))]
                : null,
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : Text(
              steps[stepIndex],
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isCurrent ? Colors.white : theme.textTheme.bodyMedium?.color,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStepCard(BuildContext context, int step) {
    final theme = Theme.of(context);
    switch (step) {
      case 0:
        return _buildQuestionCard(
          context: context,
          key: const ValueKey('business'),
          stepLabel: 'Q1',
          icon: Icons.edit_outlined,
          question: 'What business do you want to start?',
          hint: 'Enter a business name or short description.',
          child: TextField(
            controller: controller.businessController,
            textInputAction: TextInputAction.done,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w800, color: theme.primaryColor),
            onSubmitted: (_) => controller.submitCurrentStep(),
            decoration: _inputDecoration(context, 'e.g., Salon, Kirana Store, Bakery'),
          ),
        );
      case 1:
        return _buildQuestionCard(
          context: context,
          key: const ValueKey('budget'),
          stepLabel: 'Q2',
          icon: Icons.account_balance_wallet_outlined,
          question: 'What is your estimated budget?',
          hint: 'Select a range or type a custom amount.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() =>
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: WizardController.budgetOptions.map((option) {
                      final selected = controller.selectedBudget.value == option;
                      return ChoiceChip(
                        label: Text(option),
                        selected: selected,
                        onSelected: (_) => controller.selectBudget(option),
                        selectedColor: theme.primaryColor,
                        backgroundColor: theme.scaffoldBackgroundColor,
                        labelStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : theme.textTheme.bodyLarge?.color,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: BorderSide.none,
                      );
                    }).toList(),
                  )),
              const SizedBox(height: 18),
              Text('Custom Budget (₹)', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: controller.budgetController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w800, color: theme.primaryColor),
                onChanged: controller.onBudgetChanged,
                onSubmitted: (_) => controller.submitCurrentStep(),
                decoration: _inputDecoration(context, 'e.g., 50000, 100000'),
              ),
            ],
          ),
        );
      default: // step == 2 (location)
        return _buildQuestionCard(
          context: context,
          key: const ValueKey('location'),
          stepLabel: 'Q3',
          icon: Icons.location_on_outlined,
          question: 'Which city or area are you targeting?',
          hint: 'Select from the dropdown or type manually.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                hint: const Text('Select a common city'),
                isExpanded: true,
                dropdownColor: theme.cardColor,
                decoration: _inputDecoration(context, 'Select city (optional)'),
                items: [
                  'Ahmedabad', 'Rajkot', 'Surat', 'Baroda', 'Pune', 'Hyderabad',
                  'Chennai', 'Bengaluru', 'Rajasthan', 'Delhi', 'Kolkata', 'Punjab'
                ].map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.locationController.text = value;
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.locationController,
                textInputAction: TextInputAction.done,
                style: theme.textTheme.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w600, color: theme.primaryColor),
                onSubmitted: (_) => controller.submitCurrentStep(),
                decoration: _inputDecoration(context, 'Or enter exact city / area'),
              ),
            ],
          ),
        );
    }}

  Widget _buildQuestionCard({
    required BuildContext context,
    required Key key,
    required String stepLabel,
    required IconData icon,
    required String question,
    required String hint,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Container(
      key: key,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
        boxShadow: Get.isDarkMode ? [] : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Text(stepLabel, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: theme.primaryColor)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(question, style: theme.textTheme.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.bold, height: 1.3)),
                    const SizedBox(height: 8),
                    Text(hint, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(BuildContext context, String hint) {
    final theme = Theme.of(context);
    return InputDecoration(
      hintText: hint,
      hintStyle: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)),
      filled: true,
      fillColor: theme.scaffoldBackgroundColor,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: theme.dividerColor)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: theme.primaryColor, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    );
  }

  Widget _chatBubble(BuildContext context, {required ChatMessage message}) {
    final theme = Theme.of(context);
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: Get.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isUser ? theme.primaryColor : theme.cardColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 20),
          ),
          border: isUser ? null : Border.all(color: theme.dividerColor),
          boxShadow: isUser ? [BoxShadow(color: theme.primaryColor.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))] : (Get.isDarkMode ? [] : [const BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4))]),
        ),
        child: Text(
          message.text,
          style: TextStyle(fontSize: 14.5, height: 1.5, color: isUser ? Colors.white : theme.textTheme.bodyLarge?.color),
        ),
      ),
    );
  }

  Widget _buildFormBottomNav(BuildContext context, int step) {
    final theme = Theme.of(context);
    final isLast = step == 2;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: theme.dividerColor)),
        boxShadow: Get.isDarkMode ? [] : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: controller.submitCurrentStep,
            label: Text(isLast ? 'Show Review' : 'Continue', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChatbotInput(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        child: Obx(() => Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: TextField(
                  controller: controller.queryController,
                  style: theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'Ask any business doubt...',
                    border: InputBorder.none,
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)),
                  ),
                  onSubmitted: (_) => controller.submitQuery(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _buildSendButton(context, controller.submitQuery, loading: controller.isQueryingAI.value),
          ],
        )),
      ),
    );
  }

  Widget _buildSendButton(BuildContext context, VoidCallback onTap, {bool loading = false}) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(color: theme.primaryColor, shape: BoxShape.circle),
        child: loading
            ? const Padding(padding: EdgeInsets.all(12.0), child: AppLoadingIndicator(size: 24))
            : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
      ),
    );
  }
}
