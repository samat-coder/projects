import 'package:flutter/material.dart';

import '../generating_controller.dart';

class StepProgressList extends StatelessWidget {
  const StepProgressList({
    super.key,
    required this.steps,
  });

  final List<ReportStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: steps
          .map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _StepCard(step: step),
            ),
          )
          .toList(),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step});

  final ReportStep step;

  @override
  Widget build(BuildContext context) {
    final status = _statusFor(step.state);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: status.borderColor, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0810244B),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: status.iconTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              status.icon,
              color: status.iconColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF253156),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  step.subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF8C98AD),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: status.labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepStatus {
  const _StepStatus({
    required this.icon,
    required this.iconTint,
    required this.iconColor,
    required this.label,
    required this.labelColor,
    required this.borderColor,
  });

  final IconData icon;
  final Color iconTint;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final Color borderColor;
}

_StepStatus _statusFor(ReportStepState state) {
  switch (state) {
    case ReportStepState.done:
      return const _StepStatus(
        icon: Icons.check_rounded,
        iconTint: Color(0x144A72FF),
        iconColor: Color(0xFF4A72FF),
        label: 'Done',
        labelColor: Color(0xFF4A72FF),
        borderColor: Color(0x334A72FF),
      );
    case ReportStepState.inProgress:
      return const _StepStatus(
        icon: Icons.blur_on_rounded,
        iconTint: Color(0x144A72FF),
        iconColor: Color(0xFF4A72FF),
        label: 'Working',
        labelColor: Color(0xFF4A72FF),
        borderColor: Color(0x334A72FF),
      );
    case ReportStepState.error:
      return const _StepStatus(
        icon: Icons.priority_high_rounded,
        iconTint: Color(0x144A72FF),
        iconColor: Color(0xFF4A72FF),
        label: 'Error',
        labelColor: Color(0xFF4A72FF),
        borderColor: Color(0x334A72FF),
      );
    case ReportStepState.waiting:
      return const _StepStatus(
        icon: Icons.more_horiz_rounded,
        iconTint: Color(0x144A72FF),
        iconColor: Color(0xFF4A72FF),
        label: 'Waiting',
        labelColor: Color(0xFF4A72FF),
        borderColor: Color(0x334A72FF),
      );
  }
}
