import 'package:flutter/material.dart';

import '../../core/errors/failure.dart';
import '../../core/errors/failure_mapper.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'app_button.dart';

/// État d'erreur avec bouton « Réessayer ».
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.title = 'Oups, un problème est survenu',
    this.icon = Icons.error_outline,
    this.onRetry,
  });

  /// Construit l'état depuis n'importe quelle erreur (mappée en `Failure`).
  factory ErrorState.fromError(
    Object error, {
    Key? key,
    VoidCallback? onRetry,
  }) {
    final failure = mapToFailure(error);
    return ErrorState(
      key: key,
      message: failure.message,
      icon: failure is NetworkFailure || failure is TimeoutFailure
          ? Icons.wifi_off_rounded
          : Icons.error_outline,
      title: failure is NetworkFailure
          ? 'Vous êtes hors ligne'
          : 'Oups, un problème est survenu',
      onRetry: onRetry,
    );
  }

  final String title;
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppColors.alertErrorIcon),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTypography.header3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTypography.body1.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            AppButton.secondary(
              label: 'Réessayer',
              icon: Icons.refresh,
              onPressed: onRetry,
              expand: false,
            ),
          ],
        ],
      ),
    ),
  );
}
