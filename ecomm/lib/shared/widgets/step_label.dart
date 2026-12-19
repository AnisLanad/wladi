import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// « Étape n sur [total] » du parcours d'inscription Wladi (composant Figma
/// `Top bar` 170:6720), affiché à droite de la barre d'application.
class StepLabel extends StatelessWidget {
  const StepLabel({super.key, required this.step, this.total = 4});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 24),
    child: Center(
      child: Text(
        'Étape $step sur $total',
        style: AppTypography.body1Medium.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    ),
  );
}
