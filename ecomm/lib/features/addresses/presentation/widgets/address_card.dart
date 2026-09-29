import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/address_entities.dart';

/// Carte d'une adresse enregistrée : badge « Par défaut », wilaya non livrée,
/// actions (modifier, supprimer, définir par défaut) ou sélection.
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    this.selected = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onSetDefault,
  });

  final Address address;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onSetDefault;

  @override
  Widget build(BuildContext context) {
    final hasMenu = onEdit != null || onDelete != null || onSetDefault != null;
    return Material(
      color: selected ? AppColors.bgMainSubtle : AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        side: BorderSide(
          color: selected ? AppColors.borderMain : AppColors.borderPrimary,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          address.fullName,
                          style: AppTypography.body1Medium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (address.isDefault)
                          const _Badge(
                            label: 'Par défaut',
                            background: AppColors.bgMainSubtle,
                            foreground: AppColors.textMain,
                          ),
                        if (!address.isDeliverable)
                          const _Badge(
                            label: 'Wilaya non livrée',
                            background: AppColors.alertErrorBg,
                            foreground: AppColors.alertErrorText,
                          ),
                      ],
                    ),
                    Text(
                      address.oneLine,
                      style: AppTypography.body1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      address.displayPhone,
                      style: AppTypography.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasMenu)
                PopupMenuButton<_Action>(
                  tooltip: 'Actions',
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.iconSecondary,
                  ),
                  onSelected: (action) => switch (action) {
                    _Action.edit => onEdit?.call(),
                    _Action.delete => onDelete?.call(),
                    _Action.setDefault => onSetDefault?.call(),
                  },
                  itemBuilder: (context) => [
                    if (onSetDefault != null && !address.isDefault)
                      const PopupMenuItem(
                        value: _Action.setDefault,
                        child: Text('Définir par défaut'),
                      ),
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: _Action.edit,
                        child: Text('Modifier'),
                      ),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: _Action.delete,
                        child: Text('Supprimer'),
                      ),
                  ],
                )
              else if (selected)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.check_circle, color: AppColors.iconMain),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Action { edit, delete, setDefault }

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        label,
        style: AppTypography.body2Medium.copyWith(color: foreground),
      ),
    ),
  );
}
