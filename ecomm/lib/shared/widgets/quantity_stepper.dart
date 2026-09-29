import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

/// Sélecteur de quantité « − 1 + » : pilule (détail produit) ou
/// [QuantityStepper.compact] (`NumberButton` des cartes panier : coins 8,
/// bordure `text/secondary`).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    this.onIncrement,
    this.onDecrement,
  }) : compact = false;

  const QuantityStepper.compact({
    super.key,
    required this.value,
    this.onIncrement,
    this.onDecrement,
  }) : compact = true;

  final int value;
  final bool compact;

  /// null → bouton désactivé.
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) => Container(
    height: compact ? 40 : 48,
    decoration: BoxDecoration(
      color: compact ? AppColors.bgSurface : null,
      border: Border.all(
        color: compact ? AppColors.textSecondary : AppColors.borderSecondary,
      ),
      borderRadius: BorderRadius.circular(
        compact ? AppTheme.radiusSm : AppTheme.radiusPill,
      ),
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
          visualDensity: compact ? VisualDensity.compact : null,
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
          visualDensity: compact ? VisualDensity.compact : null,
        ),
      ],
    ),
  );
}
