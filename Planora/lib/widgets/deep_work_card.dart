import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class DeepWorkCard extends StatelessWidget {
  final HomeViewModel controller;
  final Function(BuildContext) onSelectTask;

  const DeepWorkCard({
    super.key,
    required this.controller,
    required this.onSelectTask,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = AppColors.isDark;
      final isActive = controller.isDeepWorkMode.value;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isActive 
              ? (isDark ? const Color(0xFF1E1B4B) : const Color(0xFFF0F7FF))
              : AppColors.surface,
          gradient: isActive ? LinearGradient(
            colors: isDark 
              ? [const Color(0xFF1E1B4B), const Color(0xFF2E1065)]
              : [const Color(0xFFF0F7FF), const Color(0xFFE0E7FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : null,
          border: Border.all(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.6)
                : AppColors.borderLight,
            width: isActive ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                ]
              : AppColors.softShadow,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isActive 
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : AppColors.background,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isActive ? Icons.auto_awesome : Icons.nights_stay_outlined,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Deep Work',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.redAccent, Color(0xFFEF4444)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.redAccent.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            'LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isActive
                        ? "Focusing on: ${controller.focusTask.value?.title ?? 'Task'}"
                        : 'Block distractions and focus',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.softText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (isActive) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Session in progress...',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Right side: Progress circle if active, or switch
            GestureDetector(
              onTap: () {
                if (!isActive) {
                  _showDeepWorkSetup(context);
                } else {
                  _showStopConfirmation(context);
                }
              },
              child: isActive
                  ? _buildProgressCircle()
                  : Transform.scale(
                      scale: 0.9,
                      child: Switch(
                        value: controller.isDeepWorkMode.value,
                        onChanged: (val) {
                          if (val) _showDeepWorkSetup(context);
                        },
                        activeThumbColor: AppColors.primary,
                      ),
                    ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildProgressCircle() {
    double progress = 0.0;
    if (controller.startSeconds.value > 0) {
      progress =
          controller.remainingSeconds.value / controller.startSeconds.value;
    }

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: 0.05),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.1),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Ring
          SizedBox(
            width: 70,
            height: 70,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 4,
              color: AppColors.primary.withValues(alpha: 0.1),
            ),
          ),
          // Progress Ring
          SizedBox(
            width: 70,
            height: 70,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 6,
              color: AppColors.primary,
              strokeCap: StrokeCap.round,
            ),
          ),
          // Timer Text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.formattedRemainingTime.split(' ')[0], // Get mm:ss
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                'MINS',
                style: TextStyle(
                  color: AppColors.primary.withValues(alpha: 0.6),
                  fontSize: 7,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'STOP',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showStopConfirmation(BuildContext context) {
    HapticFeedback.warningNotification();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.stop_rounded,
                color: Colors.redAccent,
                size: 30,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Stop Focus Session?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to end your deep work session early?',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.softText, fontSize: 14),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Get.back(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Continue Focusing',
                      style: TextStyle(
                        color: AppColors.softText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      controller.toggleDeepWork(false);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Stop Now',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  void _showDeepWorkSetup(BuildContext context) {
    HapticFeedback.mediumImpact();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Deep Work Setup',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select duration and task to focus on',
                style: TextStyle(color: AppColors.softText, fontSize: 14),
              ),
              const SizedBox(height: 30),
  
              // Duration Options
              Text(
                'DURATION',
                style: TextStyle(
                  color: AppColors.softText,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ...controller.durationOptions.map((mins) {
                      final isSelected =
                          controller.deepWorkDuration.value == mins;
                      return GestureDetector(
                        onTap: () => controller.deepWorkDuration.value = mins,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.elevatedSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.borderLight,
                            ),
                          ),
                          child: Text(
                            '${mins}m',
                            style: TextStyle(
                              color:
                                  isSelected ? Colors.white : AppColors.darkText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }),
                    
                    // Custom Option
                    GestureDetector(
                      onTap: () => _showCustomDurationPicker(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: !controller.durationOptions.contains(controller.deepWorkDuration.value)
                              ? AppColors.primary
                              : AppColors.elevatedSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !controller.durationOptions.contains(controller.deepWorkDuration.value)
                                ? AppColors.primary
                                : AppColors.borderLight,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit_calendar_rounded,
                              size: 14,
                              color: !controller.durationOptions.contains(controller.deepWorkDuration.value)
                                  ? Colors.white
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              !controller.durationOptions.contains(controller.deepWorkDuration.value)
                                  ? '${controller.deepWorkDuration.value}m'
                                  : 'Custom',
                              style: TextStyle(
                                color: !controller.durationOptions.contains(controller.deepWorkDuration.value)
                                    ? Colors.white
                                    : AppColors.darkText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
  
              const SizedBox(height: 30),
  
              // Task Selector
              Text(
                'FOCUS TASK',
                style: TextStyle(
                  color: AppColors.softText,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => GestureDetector(
                  onTap: () {
                    onSelectTask(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.elevatedSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.add_task_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            controller.focusTask.value?.title ?? "Choose a task",
                            style: TextStyle(
                              color: controller.focusTask.value != null
                                  ? AppColors.darkText
                                  : AppColors.softText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.softText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
  
              const SizedBox(height: 40),
  
              // Start Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (controller.focusTask.value == null) {
                      Get.snackbar(
                        "Task Required",
                        "Please select a task to focus on.",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: AppColors.surface,
                      );
                    } else {
                      Get.back();
                      controller.toggleDeepWork(true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Start Session',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showCustomDurationPicker(BuildContext context) {
    final textController = TextEditingController();
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Custom Minutes',
          style: TextStyle(
            color: AppColors.darkText,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: textController,
          autofocus: true,
          keyboardType: TextInputType.number,
          style: TextStyle(color: AppColors.darkText),
          decoration: InputDecoration(
            hintText: 'e.g. 15',
            hintStyle: TextStyle(color: AppColors.softText.withValues(alpha: 0.5)),
            suffixText: 'minutes',
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.borderLight),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: TextStyle(color: AppColors.softText)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(textController.text);
              if (val != null && val > 0) {
                controller.deepWorkDuration.value = val;
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Set'),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }
}
