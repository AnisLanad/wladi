import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../domain/review_entities.dart';

/// Carte avis du détail produit (Figma 22) : « Amira K. » + date, étoiles,
/// commentaire ; titre, photos et mention « Achat vérifié » en plus.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review, this.maxLines});

  final Review review;

  /// Lignes du commentaire (2 dans l'aperçu, illimité dans « Tous les avis »).
  final int? maxLines;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      border: Border.all(color: AppColors.borderPrimary),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.isMine
                      ? '${review.authorName} (vous)'
                      : review.authorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body1Medium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                Formatters.date(review.createdAt),
                style: AppTypography.body1.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              RatingStars(rating: review.rating.toDouble(), size: 18),
              if (review.verifiedPurchase)
                Flexible(
                  child: Text(
                    'Achat vérifié',
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSuccess,
                    ),
                  ),
                ),
            ],
          ),
          if (review.title.isNotEmpty)
            Text(
              review.title,
              style: AppTypography.body1Medium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          if (review.comment.isNotEmpty)
            Text(
              review.comment,
              maxLines: maxLines,
              overflow: maxLines == null ? null : TextOverflow.ellipsis,
              style: AppTypography.body1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          if (review.images.isNotEmpty) ReviewPhotoStrip(urls: review.images),
        ],
      ),
    ),
  );
}

/// Vignettes des photos d'un avis ; un tap ouvre la photo en plein écran.
class ReviewPhotoStrip extends StatelessWidget {
  const ReviewPhotoStrip({super.key, required this.urls});

  final List<String> urls;

  void _open(BuildContext context, String url) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(
        child: AppNetworkImage(url: url, fit: BoxFit.contain),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 64,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: urls.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) => GestureDetector(
        onTap: () => _open(context, urls[index]),
        child: SizedBox(
          width: 64,
          child: AppNetworkImage(
            url: urls[index],
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
        ),
      ),
    ),
  );
}
