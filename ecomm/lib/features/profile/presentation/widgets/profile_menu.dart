import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';

/// Entrée de menu (composant Figma « meu-items ») : icône, libellé,
/// chevron — ou [trailing] (switch, valeur...).
class ProfileMenuItem {
  const ProfileMenuItem({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.subtitle,
    this.destructive = false,
    this.key,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// Libellé et icône en `text/error` (supprimer le compte).
  final bool destructive;
  final Key? key;
}

/// Carte bordée regroupant des [ProfileMenuItem] séparés par un filet.
class ProfileMenuCard extends StatelessWidget {
  const ProfileMenuCard({super.key, required this.items, this.title});

  final List<ProfileMenuItem> items;

  /// Titre de section affiché au-dessus de la carte (écran Paramètres).
  final String? title;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radiusSm);
    final card = Material(
      color: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.borderPrimary),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            _MenuRow(item: items[i]),
          ],
        ],
      ),
    );
    if (title == null) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title!,
            style: AppTypography.body2Medium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        card,
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item});

  final ProfileMenuItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.destructive
        ? AppColors.textError
        : AppColors.textPrimary;
    return InkWell(
      key: item.key,
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Icon(
              item.icon,
              size: 24,
              color: item.destructive
                  ? AppColors.iconError
                  : AppColors.iconPrimary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: AppTypography.body1.copyWith(color: color),
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle!,
                      style: AppTypography.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            item.trailing ??
                (item.onTap == null
                    ? const SizedBox.shrink()
                    : const Icon(
                        Icons.chevron_right,
                        size: 24,
                        color: AppColors.iconPrimary,
                      )),
          ],
        ),
      ),
    );
  }
}
