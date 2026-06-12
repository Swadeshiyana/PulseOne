import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../theme/pulse_theme.dart';

class TrackingStepper extends StatelessWidget {
  const TrackingStepper({super.key, required this.stage});

  final TrackingStage stage;

  @override
  Widget build(BuildContext context) {
    final steps = const [
      TrackingStage.booked,
      TrackingStage.dispatched,
      TrackingStage.enRoute,
      TrackingStage.arrived,
    ];

    final activeIndex = steps.indexWhere((s) => s == stage);
    final idx = stage == TrackingStage.cancelled ? 0 : (activeIndex < 0 ? 0 : activeIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < steps.length; i++)
          _StepRow(
            label: trackingStageLabel(steps[i]),
            isActive: i == idx && stage != TrackingStage.cancelled,
            isDone: i < idx && stage != TrackingStage.cancelled,
            isLast: i == steps.length - 1,
          ),
        if (stage == TrackingStage.cancelled)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'This booking was cancelled.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.emergencyRed),
            ),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.isActive,
    required this.isDone,
    required this.isLast,
  });

  final String label;
  final bool isActive;
  final bool isDone;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = isDone
        ? AppColors.healthGreen
        : isActive
            ? AppColors.ambulanceBlue
            : AppColors.textMuted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: color.withOpacity(isDone || isActive ? 0.18 : 0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color.withOpacity(0.5)),
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 14, color: AppColors.healthGreen)
                  : isActive
                      ? const Icon(Icons.circle, size: 8, color: AppColors.ambulanceBlue)
                      : const SizedBox.shrink(),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 22,
                color: AppColors.cardBorder,
              ),
          ],
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: isActive ? FontWeight.w900 : FontWeight.w600,
                  color: isActive ? Colors.black : AppColors.textMuted,
                ),
          ),
        ),
      ],
    );
  }
}

