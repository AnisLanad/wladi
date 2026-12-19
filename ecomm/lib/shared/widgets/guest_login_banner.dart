import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Bandeau d'incitation à la connexion pour les invités (maquette panier :
/// « Login to synchronize your shopping cart · Login »).
class GuestLoginBanner extends StatelessWidget {
  const GuestLoginBanner({
    super.key,
    required this.message,
    required this.onLogin,
  });

  final String message;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.bgAccentMuted,
    child: InkWell(
      onTap: onLogin,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: AppTypography.body2.copyWith(
                  color: AppColors.textAccent,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Se connecter',
              style: AppTypography.body2Bold.copyWith(
                color: AppColors.textAccent,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
