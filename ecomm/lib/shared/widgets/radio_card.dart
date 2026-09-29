import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

/// Composant Figma « RadioCard » (écran 29) : titre, sous-titre, pastille de
/// prix facultative et bouton radio ; fond et bordure de marque si choisie.
class RadioCard extends StatelessWidget {
  const RadioCard({
    super.key,
    required this.title,
    required this.selected,
    this.subtitle,
    this.badge,
    this.onTap,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;

  /// Pastille verte (« 600 DA », « Offerte »).
  final String? badge;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = selected && enabled;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: active,
      enabled: enabled,
      child: Material(
        color: active ? AppColors.bgMainSubtle : AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          side: BorderSide(
            color: active ? AppColors.borderMain : AppColors.borderPrimary,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.body1Medium.copyWith(
                          color: !enabled
                              ? AppColors.textDisabled
                              : active
                              ? AppColors.textMain
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppTypography.body1.copyWith(
                            color: enabled
                                ? AppColors.textSecondary
                                : AppColors.textDisabled,
                          ),
                        ),
                    ],
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.alertSuccessBg,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: Text(
                        badge!,
                        style: AppTypography.body2Medium.copyWith(
                          color: AppColors.textSuccess,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 12),
                _RadioDot(selected: active),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? AppColors.borderMain : AppColors.borderPrimary,
      ),
    ),
    alignment: Alignment.center,
    child: selected
        ? Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgMain,
            ),
          )
        : null,
  );
}
