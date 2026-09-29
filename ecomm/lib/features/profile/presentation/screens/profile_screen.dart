import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';

/// Onglet « Profil » — contenu complet livré par le module profile
/// (Module 8). Affiche pour l'instant l'utilisateur et la déconnexion.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.displayName,
    this.email,
    this.onSignOut,
    this.onOpenAddresses,
  });

  final String? displayName;
  final String? email;
  final Future<void> Function()? onSignOut;

  /// « Mes adresses » (Module 6), fourni par le routeur.
  final VoidCallback? onOpenAddresses;

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Vous pourrez vous reconnecter à tout moment avec votre email.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (confirmed == true) await onSignOut?.call();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profil')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: AppColors.bgMainSubtle,
          child: Text(
            (displayName?.isNotEmpty ?? false)
                ? displayName!.characters.first.toUpperCase()
                : '?',
            style: AppTypography.header1.copyWith(color: AppColors.textMain),
          ),
        ),
        const SizedBox(height: 16),
        if (displayName != null && displayName!.isNotEmpty)
          Text(
            displayName!,
            textAlign: TextAlign.center,
            style: AppTypography.header3.copyWith(color: AppColors.textPrimary),
          ),
        if (email != null)
          Text(
            email!,
            textAlign: TextAlign.center,
            style: AppTypography.body1.copyWith(color: AppColors.textSecondary),
          ),
        const SizedBox(height: 32),
        if (onOpenAddresses != null) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.location_on_outlined,
              color: AppColors.iconPrimary,
            ),
            title: Text(
              'Mes adresses',
              style: AppTypography.body1Medium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppColors.iconSecondary,
            ),
            onTap: onOpenAddresses,
          ),
          const Divider(height: 1),
          const SizedBox(height: 24),
        ],
        if (onSignOut != null)
          AppButton.secondary(
            label: 'Se déconnecter',
            icon: Icons.logout,
            onPressed: () => _confirmSignOut(context),
          ),
      ],
    ),
  );
}
