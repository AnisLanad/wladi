import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../../../shared/widgets/quantity_stepper.dart';
import '../../domain/cart_entities.dart';

/// Ligne du panier (Figma 27, component set `cart cards`) : case à cocher,
/// image, catégorie, nom, taille / couleur, prix, corbeille et quantité.
class CartLineCard extends StatelessWidget {
  const CartLineCard({
    super.key,
    required this.line,
    required this.onToggle,
    required this.onQuantityChanged,
    required this.onRemove,
    this.onTap,
  });

  final CartLine line;
  final VoidCallback onToggle;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;
  final VoidCallback? onTap;

  static const imageWidth = 120.0;
  static const imageHeight = 142.0;

  @override
  Widget build(BuildContext context) {
    final issue = cartLineIssue(line);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          CartCheckbox(
            checked: line.selected,
            onTap: onToggle,
            semanticLabel: 'Sélectionner ${line.name}',
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              child: Opacity(
                opacity: line.isOrderable ? 1 : 0.5,
                child: SizedBox(
                  width: imageWidth,
                  height: imageHeight,
                  child: AppNetworkImage(url: line.thumbnailUrl),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: imageHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Details(line: line, issue: issue),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Retirer du panier',
                        onPressed: onRemove,
                        icon: const Icon(Icons.delete_outline, size: 24),
                        color: AppColors.iconError,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                      QuantityStepper.compact(
                        value: line.quantity,
                        onDecrement: line.quantity > 1
                            ? () => onQuantityChanged(line.quantity - 1)
                            : null,
                        onIncrement: line.canIncrement
                            ? () => onQuantityChanged(line.quantity + 1)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.line, required this.issue});

  final CartLine line;
  final String? issue;

  @override
  Widget build(BuildContext context) {
    final light = AppTypography.body1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (line.categoryName != null)
              Text(
                line.categoryName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            Text(
              line.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body1Medium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            if (line.size != null) _option('Taille :', line.size!, light),
            if (line.color != null) _option('Couleur :', line.color!, light),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (issue != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  issue!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body2Medium.copyWith(
                    color: AppColors.textError,
                  ),
                ),
              )
            else if (line.priceChanged && line.previousPrice != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Prix mis à jour (${Formatters.price(line.previousPrice!)})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else if (line.isBackorder)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  line.backorderLeadTime != null
                      ? 'Précommande, délai ${line.backorderLeadTime} j'
                      : 'Précommande',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMain,
                  ),
                ),
              ),
            PriceText(
              amount: line.unitPrice,
              style: AppTypography.header3.copyWith(
                fontWeight: AppTypography.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _option(String label, String value, TextStyle style) => Text.rich(
    TextSpan(
      text: '$label ',
      style: style.copyWith(color: AppColors.textSecondary),
      children: [
        TextSpan(
          text: value,
          style: style.copyWith(color: AppColors.textTertiary),
        ),
      ],
    ),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}

/// Message expliquant pourquoi une ligne bloque le checkout.
String? cartLineIssue(CartLine line) => switch (line.status) {
  CartLineStatus.available => null,
  CartLineStatus.unavailable => 'Plus disponible',
  CartLineStatus.outOfStock => 'Rupture de stock',
  CartLineStatus.insufficientStock =>
    line.availableStock != null && line.availableStock! <= line.maxQuantity
        ? 'Stock insuffisant : ${line.availableStock} disponible(s)'
        : 'Maximum ${line.maxQuantity} par article',
};

/// Case ronde de la maquette : cochée = fond `text/main` + coche blanche,
/// sinon bordure `text/secondary`.
class CartCheckbox extends StatelessWidget {
  const CartCheckbox({
    super.key,
    required this.checked,
    required this.onTap,
    this.semanticLabel,
  });

  final bool checked;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: checked,
    label: semanticLabel,
    button: true,
    child: InkResponse(
      onTap: onTap,
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: checked ? AppColors.textMain : AppColors.bgSurface,
            border: Border.all(
              color: checked ? AppColors.textMain : AppColors.textSecondary,
            ),
          ),
          child: checked
              ? const Icon(Icons.check, size: 16, color: AppColors.iconInverse)
              : null,
        ),
      ),
    ),
  );
}
