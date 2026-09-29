import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../domain/checkout_entities.dart';

/// Article du récapitulatif (component « cart cards » sans case ni stepper).
class CheckoutLineTile extends StatelessWidget {
  const CheckoutLineTile({super.key, required this.line});

  final CheckoutLine line;

  @override
  Widget build(BuildContext context) {
    final details = <(String, String)>[
      if (line.size != null && line.size!.isNotEmpty) ('Taille', line.size!),
      if (line.color != null && line.color!.isNotEmpty)
        ('Couleur', line.color!),
      ('Quantité', '×${line.quantity}'),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          height: 106,
          child: AppNetworkImage(
            url: line.thumbnail,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              if (line.categoryName.isNotEmpty)
                Text(
                  line.categoryName,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              Text(
                line.productName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body1Medium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              for (final (label, value) in details)
                Text.rich(
                  TextSpan(
                    text: '$label : ',
                    children: [
                      TextSpan(
                        text: value,
                        style: const TextStyle(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                  style: AppTypography.body1.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              const SizedBox(height: 4),
              PriceText(amount: line.lineTotal, style: AppTypography.header3),
            ],
          ),
        ),
      ],
    );
  }
}
