import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../domain/review_entities.dart';

/// Moyenne (« 4.5/5 ») + répartition des notes en barres, en tête de
/// « Tous les avis ». Un tap sur une barre filtre sur cette note.
class RatingBreakdown extends StatelessWidget {
  const RatingBreakdown({
    super.key,
    required this.summary,
    this.selected,
    this.onSelect,
  });

  final RatingSummary summary;
  final int? selected;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    spacing: 16,
    children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Text(
            summary.average.toStringAsFixed(1),
            style: AppTypography.header1,
          ),
          RatingStars(rating: summary.average),
          Text(
            '${summary.count} avis',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      Expanded(
        child: Column(
          spacing: 4,
          children: [
            for (var stars = 5; stars >= 1; stars--)
              _BarRow(
                stars: stars,
                count: summary.countFor(stars),
                share: summary.shareOf(stars),
                selected: selected == stars,
                onTap: onSelect == null ? null : () => onSelect!(stars),
              ),
          ],
        ),
      ),
    ],
  );
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.stars,
    required this.count,
    required this.share,
    required this.selected,
    this.onTap,
  });

  final int stars;
  final int count;
  final double share;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = AppTypography.caption.copyWith(
      color: selected ? AppColors.textMain : AppColors.textSecondary,
    );
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: '$stars étoiles : $count avis',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            spacing: 6,
            children: [
              SizedBox(width: 10, child: Text('$stars', style: label)),
              const Icon(
                Icons.star_rounded,
                size: 12,
                color: AppColors.iconWarning,
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 6,
                    color: AppColors.iconWarning,
                    backgroundColor: AppColors.bgTertiary,
                  ),
                ),
              ),
              SizedBox(
                width: 28,
                child: Text('$count', textAlign: TextAlign.end, style: label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
