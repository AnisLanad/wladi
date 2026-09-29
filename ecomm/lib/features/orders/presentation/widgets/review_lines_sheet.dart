import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../domain/order_entities.dart';

/// Libellé de l'état de l'avis d'un article (`review_status` de l'API).
String reviewStatusLabel(String? status) => switch (status) {
  'pending' => 'Avis en validation',
  'approved' => 'Avis publié',
  'rejected' => 'Avis refusé',
  _ => 'À noter',
};

/// Choix de l'article à noter (commande livrée à plusieurs produits).
Future<OrderLine?> showReviewLinesSheet(
  BuildContext context,
  List<OrderLine> lines,
) => showModalBottomSheet<OrderLine>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            'Quel produit souhaitez-vous noter ?',
            style: AppTypography.header3,
          ),
          const SizedBox(height: 12),
          for (final line in lines)
            ListTile(
              key: ValueKey('review-line-${line.productId}'),
              contentPadding: EdgeInsets.zero,
              leading: SizedBox.square(
                dimension: 48,
                child: AppNetworkImage(
                  url: line.image,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
              title: Text(
                line.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body1Medium,
              ),
              subtitle: Text(
                reviewStatusLabel(line.reviewStatus),
                style: AppTypography.body2.copyWith(
                  color: switch (line.reviewStatus) {
                    'approved' => AppColors.textSuccess,
                    'rejected' => AppColors.textError,
                    'pending' => AppColors.alertWarningText,
                    _ => AppColors.textMain,
                  },
                ),
              ),
              trailing: Icon(
                line.canReview ? Icons.star_outline : Icons.edit_outlined,
                color: AppColors.iconSecondary,
              ),
              onTap: () => Navigator.of(context).pop(line),
            ),
        ],
      ),
    ),
  ),
);
