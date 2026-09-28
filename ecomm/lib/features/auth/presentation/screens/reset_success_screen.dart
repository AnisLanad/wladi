import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';

/// Étape 4 : confirmation, retour à la connexion.
class ResetSuccessScreen extends StatelessWidget {
  const ResetSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgSurface,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.alertSuccessBg,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Icon(
                  Icons.check_rounded,
                  size: 48,
                  color: AppColors.alertSuccessIcon,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Mot de passe modifié',
              textAlign: TextAlign.center,
              style: AppTypography.header2.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vous pouvez vous connecter avec votre nouveau mot de passe. '
              'Vos autres appareils ont été déconnectés.',
              textAlign: TextAlign.center,
              style: AppTypography.body1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            AppButton(
              label: 'Se connecter',
              onPressed: () => context.goNamed(AppRoutes.login),
            ),
          ],
        ),
      ),
    ),
  );
}
