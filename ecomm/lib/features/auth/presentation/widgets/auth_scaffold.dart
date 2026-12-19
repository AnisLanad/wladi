import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/step_label.dart';

/// Mise en page commune des écrans d'authentification : titre, sous-titre,
/// alerte d'erreur éventuelle et contenu défilant.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.errorMessage,
    required this.children,
    this.showBack = true,
    this.leading,
    this.step,
  });

  final String title;
  final String? subtitle;
  final String? errorMessage;
  final List<Widget> children;
  final bool showBack;
  final Widget? leading;

  /// Étape du parcours d'inscription Wladi (« Étape n sur 4 »), si fournie.
  final int? step;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgSurface,
    appBar: AppBar(
      automaticallyImplyLeading: showBack,
      leading: leading,
      actions: [if (step != null) StepLabel(step: step!)],
      backgroundColor: AppColors.bgSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: AppTypography.header2.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 24),
            if (errorMessage != null) ...[
              AppAlert.error(message: errorMessage!),
              const SizedBox(height: 16),
            ],
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// Ligne « Texte + lien » (ex. « Pas de compte ? S'inscrire »).
class AuthLinkRow extends StatelessWidget {
  const AuthLinkRow({
    super.key,
    required this.text,
    required this.linkLabel,
    required this.onTap,
  });

  final String text;
  final String linkLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        text,
        style: AppTypography.body2.copyWith(color: AppColors.textSecondary),
      ),
      TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          minimumSize: const Size(0, 32),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          linkLabel,
          style: AppTypography.body2Medium.copyWith(color: AppColors.textMain),
        ),
      ),
    ],
  );
}
