import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

/// Sélecteur de quantité « − 1 + » (détail produit, panier).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    this.onIncrement,
    this.onDecrement,
  });

  final int value;

  /// null → bouton désactivé.
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.borderSecondary),
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Diminuer la quantité',
          onPressed: onDecrement,
          icon: const Icon(Icons.remove, size: 18),
          color: AppColors.iconPrimary,
          disabledColor: AppColors.iconDisabled,
        ),
        SizedBox(
          width: 24,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTypography.body1Medium,
          ),
        ),
        IconButton(
          tooltip: 'Augmenter la quantité',
          onPressed: onIncrement,
          icon: const Icon(Icons.add, size: 18),
          color: AppColors.iconPrimary,
          disabledColor: AppColors.iconDisabled,
        ),
      ],
    ),
  );
}
