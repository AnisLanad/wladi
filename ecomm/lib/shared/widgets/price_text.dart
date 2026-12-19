import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';

/// Prix des maquettes : montant en gras + suffixe « DZD » réduit ; rose
/// ([AppColors.textAccent]) quand le produit est en promotion.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.amount,
    this.highlighted = false,
    this.style,
  });

  final double amount;
  final bool highlighted;

  /// Style du montant (suffixe : Body 2 pour les grands prix, Caption sinon).
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? AppTypography.body1Bold).copyWith(
      color: highlighted ? AppColors.textAccent : AppColors.textPrimary,
    );
    final suffix = (base.fontSize ?? 14) >= 18
        ? AppTypography.body2
        : AppTypography.caption;
    return Text.rich(
      TextSpan(
        text: Formatters.priceAmount(amount),
        children: [
          TextSpan(
            text: Formatters.currency,
            style: suffix.copyWith(color: base.color),
          ),
        ],
      ),
      style: base,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      semanticsLabel: Formatters.price(amount),
    );
  }
}

/// Ancien prix barré (« 4000.00 DZD »).
class StrikePriceText extends StatelessWidget {
  const StrikePriceText({super.key, required this.amount, this.style});

  final double amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    Formatters.price(amount),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: (style ?? AppTypography.caption).copyWith(
      color: AppColors.textTertiary,
      decoration: TextDecoration.lineThrough,
      decorationColor: AppColors.textTertiary,
    ),
  );
}
