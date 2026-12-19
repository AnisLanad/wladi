import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/kids_entities.dart';

/// Puce pilule sélectionnable : contour gris, ou fond coloré une fois choisie
/// (tranches d'âge en rose, centres d'intérêt selon leur couleur).
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tone = InterestTone.pink,
    this.minWidth = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final InterestTone tone;
  final double minWidth;

  Color get _background => switch (tone) {
    InterestTone.pink => AppColors.tagPinkBg,
    InterestTone.blue => AppColors.tagBlueBg,
    InterestTone.green => AppColors.tagGreenBg,
    InterestTone.yellow => AppColors.tagYellowBg,
  };

  Color get _foreground => tone == InterestTone.yellow
      ? AppColors.tagTextOnLight
      : AppColors.tagText;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? _background : AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        side: BorderSide(
          color: selected ? Colors.transparent : AppColors.borderPrimary,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth, minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.body1.copyWith(
                color: selected ? _foreground : AppColors.textSecondary,
                fontWeight: selected ? AppTypography.medium : null,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
