import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../domain/cart_entities.dart';

/// Bottom-sheet « Ajouté au panier » : rappel de l'article + « Voir le
/// panier » / « Continuer mes achats ».
class AddedToCartSheet extends StatelessWidget {
  const AddedToCartSheet({
    super.key,
    required this.line,
    required this.onViewCart,
  });

  final CartLine line;
  final VoidCallback onViewCart;

  static Future<void> show(
    BuildContext context, {
    required CartLine line,
    required VoidCallback onViewCart,
  }) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.bgSurface,
    showDragHandle: true,
    builder: (sheetContext) => AddedToCartSheet(
      line: line,
      onViewCart: () {
        Navigator.of(sheetContext).pop();
        onViewCart();
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final options = [
      if (line.size != null) 'Taille : ${line.size}',
      if (line.color != null) 'Couleur : ${line.color}',
    ].join(' · ');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.alertSuccessIcon,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text('Ajouté au panier', style: AppTypography.header3),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  child: SizedBox(
                    width: 64,
                    height: 76,
                    child: AppNetworkImage(url: line.thumbnailUrl),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body1Medium,
                      ),
                      if (options.isNotEmpty)
                        Text(
                          options,
                          style: AppTypography.body2.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'Quantité : ${line.quantity}',
                        style: AppTypography.body2.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PriceText(amount: line.unitPrice),
              ],
            ),
            const SizedBox(height: 20),
            AppButton(label: 'Voir le panier', onPressed: onViewCart),
            const SizedBox(height: 8),
            AppButton.secondary(
              label: 'Continuer mes achats',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
