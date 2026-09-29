import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../domain/review_entities.dart';
import '../providers/reviews_providers.dart';
import 'review_card.dart';

/// Section « Avis clients (n) » du détail produit (Figma 22) : moyenne,
/// « Voir tout », 3 derniers avis ; bouton « Donner mon avis » si le client
/// a reçu le produit, état de son avis s'il en a déjà écrit un.
class ProductReviewsSection extends ConsumerWidget {
  const ProductReviewsSection({
    super.key,
    required this.productId,
    required this.productName,
    this.productImage,
    this.fallbackAverage = 0,
    this.fallbackCount = 0,
  });

  final String productId;
  final String productName;
  final String? productImage;

  /// Note du produit (catalogue), affichée pendant le chargement.
  final double fallbackAverage;
  final int fallbackCount;

  void _viewAll(BuildContext context) => context.pushNamed(
    AppRoutes.productReviews,
    pathParameters: {'id': productId},
    queryParameters: AppRoutes.query({'name': productName}),
  );

  void _write(BuildContext context) => context.pushNamed(
    AppRoutes.writeReview,
    pathParameters: {'productId': productId},
    queryParameters: AppRoutes.query({
      'name': productName,
      'image': productImage,
    }),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(productReviewsPreviewProvider(productId));
    final page = async.valueOrNull;
    final average = page?.summary.average ?? fallbackAverage;
    final count = page?.summary.count ?? fallbackCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'Avis clients ($count)',
                  style: AppTypography.header3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              RatingStars(rating: average, size: 18),
              const SizedBox(width: 4),
              Text(
                '${average.toStringAsFixed(1)}/5',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              if (count > 0)
                TextButton(
                  onPressed: () => _viewAll(context),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMain,
                    textStyle: AppTypography.body1Medium,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Voir tout'),
                ),
            ],
          ),
          ...switch (async) {
            AsyncData(:final value) => _content(context, value),
            AsyncError() => [
              Text(
                'Impossible de charger les avis.',
                style: AppTypography.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            _ => const [SkeletonBox(height: 96)],
          },
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, ReviewPage page) {
    final mine = page.mine;
    return [
      if (mine != null && mine.status != ReviewStatus.approved)
        _MyReviewNotice(review: mine, onEdit: () => _write(context)),
      if (page.items.isEmpty)
        Text(
          'Aucun avis pour le moment.',
          style: AppTypography.body2.copyWith(color: AppColors.textSecondary),
        )
      else
        for (final review in page.items)
          ReviewCard(review: review, maxLines: 2),
      if (page.canReview)
        AppButton.secondary(
          label: 'Donner mon avis',
          icon: Icons.rate_review_outlined,
          onPressed: () => _write(context),
        )
      else if (mine != null && mine.status == ReviewStatus.approved)
        AppButton.tertiary(
          label: 'Modifier mon avis',
          onPressed: () => _write(context),
        ),
    ];
  }
}

/// Avis du client en attente de modération ou refusé.
class _MyReviewNotice extends StatelessWidget {
  const _MyReviewNotice({required this.review, required this.onEdit});

  final Review review;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onEdit,
    child: review.status == ReviewStatus.rejected
        ? AppAlert.error(
            title: 'Votre avis n’a pas été publié',
            message: review.rejectionReason.isEmpty
                ? 'Touchez pour le modifier.'
                : '${review.rejectionReason} · Touchez pour le modifier.',
          )
        : const AppAlert.warning(
            title: 'Votre avis est en cours de validation',
            message: 'Il sera visible dès qu’il aura été approuvé.',
          ),
  );
}
