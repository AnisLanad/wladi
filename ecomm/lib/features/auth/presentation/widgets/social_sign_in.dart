import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';

/// Séparateur « ou » entre le formulaire et la connexion sociale
/// (Figma `19:27612`).
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: Divider(height: 1, thickness: 1, color: AppColors.borderStrong),
    );
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'ou',
            style: AppTypography.body1.copyWith(color: AppColors.textTertiary),
          ),
        ),
        line,
      ],
    );
  }
}

/// Bouton « Continuer avec … » de la maquette login (Figma `19:27619`) :
/// contour, pilule de 48 px, logo du fournisseur de 20 px.
class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton({
    super.key,
    required this.label,
    required this.iconAsset,
    required this.onPressed,
    this.isLoading = false,
  });

  const SocialSignInButton.google({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  }) : label = 'Continuer avec Google',
       iconAsset = 'assets/icons/google.svg';

  final String label;

  /// Logo SVG du fournisseur (`assets/icons/`).
  final String iconAsset;
  final VoidCallback? onPressed;
  final bool isLoading;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: _enabled,
    child: TextButton(
      onPressed: _enabled ? onPressed : null,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 48)),
        fixedSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 24),
        ),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          ),
        ),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.borderStrong),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.pressed)
              ? AppColors.buttonSecondaryBgPressed
              : states.contains(WidgetState.hovered)
              ? AppColors.buttonSecondaryBgHover
              : Colors.transparent,
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            const SizedBox.square(
              dimension: 20,
              child: Padding(
                padding: EdgeInsets.all(1),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            SvgPicture.asset(iconAsset, width: 20, height: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
