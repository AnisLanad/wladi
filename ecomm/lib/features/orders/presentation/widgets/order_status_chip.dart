import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/order_entities.dart';

/// Component set Figma « orderStatus » : pastille colorée par les tokens
/// d'alerte (attente → warning, en cours → main, livrée → success,
/// annulée → error).
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  static (Color, Color) colors(OrderStatus status) => switch (status) {
    OrderStatus.received => (
      AppColors.alertWarningBg,
      AppColors.alertWarningText,
    ),
    OrderStatus.delivered => (
      AppColors.alertSuccessBg,
      AppColors.alertSuccessText,
    ),
    OrderStatus.cancelled => (AppColors.alertErrorBg, AppColors.alertErrorText),
    _ => (AppColors.bgMainSubtle, AppColors.textMain),
  };

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = colors(status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          status.label,
          style: AppTypography.body2.copyWith(color: foreground),
        ),
      ),
    );
  }
}
