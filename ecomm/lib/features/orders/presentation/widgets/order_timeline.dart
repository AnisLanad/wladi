import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/order_entities.dart';

/// Bloc « Progression » (Figma 32) : étapes horodatées, futures grisées
/// « En attente ».
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  static const _dotSize = 32.0;

  IconData _icon(TimelineStep step) {
    if (step.status == OrderStatus.cancelled) return Icons.close;
    if (step.done) return Icons.check_circle_outline;
    return switch (step.status) {
      OrderStatus.outForDelivery ||
      OrderStatus.shipped => Icons.local_shipping_outlined,
      OrderStatus.delivered => Icons.circle,
      _ => Icons.radio_button_unchecked,
    };
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < steps.length; i++)
        _Step(
          step: steps[i],
          icon: _icon(steps[i]),
          isLast: i == steps.length - 1,
          // Le trait est plein si l'étape suivante est franchie.
          lineDone: i < steps.length - 1 && steps[i + 1].done,
        ),
    ],
  );
}

class _Step extends StatelessWidget {
  const _Step({
    required this.step,
    required this.icon,
    required this.isLast,
    required this.lineDone,
  });

  final TimelineStep step;
  final IconData icon;
  final bool isLast;
  final bool lineDone;

  @override
  Widget build(BuildContext context) {
    final cancelled = step.status == OrderStatus.cancelled;
    final accent = cancelled ? AppColors.alertErrorText : AppColors.textAccent;
    final done = step.done;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Column(
            children: [
              Container(
                width: OrderTimeline._dotSize,
                height: OrderTimeline._dotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? (cancelled
                            ? AppColors.alertErrorBg
                            : AppColors.bgAccentSubtle)
                      : AppColors.bgSurface,
                  border: Border.all(
                    color: done ? accent : AppColors.borderPrimary,
                  ),
                ),
                child: Icon(
                  icon,
                  size: done || icon != Icons.circle ? 16 : 8,
                  color: done ? accent : AppColors.borderPrimary,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: lineDone
                        ? AppColors.textAccent
                        : AppColors.borderPrimary,
                  ),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.label,
                    style: AppTypography.body1.copyWith(
                      color: done
                          ? AppColors.textPrimary
                          : AppColors.textTertiary,
                    ),
                  ),
                  Text(
                    step.at != null
                        ? Formatters.dateTime(step.at!)
                        : 'En attente',
                    style: AppTypography.body1.copyWith(
                      color: done
                          ? AppColors.textSecondary
                          : AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
