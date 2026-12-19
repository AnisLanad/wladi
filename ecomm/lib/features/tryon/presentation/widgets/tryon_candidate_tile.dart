import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../domain/tryon_entities.dart';

/// Article du panier à poser sur le mannequin : vignette, nom, type de pièce
/// et case de sélection.
class TryOnCandidateTile extends StatelessWidget {
  const TryOnCandidateTile({
    super.key,
    required this.candidate,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final TryOnCandidate candidate;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    enabled: enabled,
    label: '${candidate.name}, ${candidate.slot.label}',
    excludeSemantics: true,
    child: Material(
      color: selected ? AppColors.bgMainSubtle : AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(
          color: selected ? AppColors.borderMain : AppColors.borderPrimary,
        ),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 72,
                child: AppNetworkImage(
                  url: candidate.imageUrl,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidate.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body1Medium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      candidate.slot.label,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? AppColors.iconMain : AppColors.iconSecondary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
