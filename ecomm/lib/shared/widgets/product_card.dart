import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import 'app_network_image.dart';
import 'price_text.dart';

/// Carte produit (component set Figma `Product Card`).
///
/// Paramètres simples pour être réutilisée par les features favoris /
/// panier sans dépendre du catalogue. Hauteur totale :
/// `largeur / imageAspectRatio + ProductCard.infoHeight`.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    this.imageUrl,
    this.categoryName,
    this.compareAtPrice,
    this.discountPercent = 0,
    this.soldCount = 0,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.isFavorite = false,
    this.isOutOfStock = false,
    this.onTap,
    this.onFavoriteTap,
    this.onAddTap,
  });

  static const imageAspectRatio = 0.86;
  static const infoHeight = 86.0;

  /// Hauteur d'une carte pour une largeur donnée (grilles, carrousels).
  static double heightFor(double width) =>
      width / imageAspectRatio + infoHeight;

  final String name;
  final double price;
  final String? imageUrl;
  final String? categoryName;
  final double? compareAtPrice;
  final int discountPercent;
  final int soldCount;
  final double ratingAvg;
  final int ratingCount;
  final bool isFavorite;
  final bool isOutOfStock;
  final VoidCallback? onTap;

  /// Favoris : Module 4. Masqué si null.
  final VoidCallback? onFavoriteTap;

  /// Ajout rapide au panier : Module 5. Masqué si null.
  final VoidCallback? onAddTap;

  bool get _onSale =>
      compareAtPrice != null && compareAtPrice! > price && discountPercent > 0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: name,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: imageAspectRatio, child: _image()),
          SizedBox(height: infoHeight, child: _info()),
        ],
      ),
    ),
  );

  Widget _image() => Stack(
    fit: StackFit.expand,
    children: [
      AppNetworkImage(
        url: imageUrl,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      if (isOutOfStock)
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: const BoxDecoration(
              color: AppColors.bgOverlay,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppTheme.radiusSm),
              ),
            ),
            child: Text(
              'Rupture de stock',
              textAlign: TextAlign.center,
              style: AppTypography.captionMedium.copyWith(
                color: AppColors.textInverse,
              ),
            ),
          ),
        ),
      if (_onSale)
        Positioned(
          top: 8,
          left: 8,
          child: DiscountBadge(percent: discountPercent),
        ),
      if (onFavoriteTap != null)
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            onPressed: onFavoriteTap,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? AppColors.iconError : AppColors.iconPrimary,
            ),
          ),
        ),
      if (onAddTap != null && !isOutOfStock)
        Positioned(
          right: 0,
          bottom: 0,
          child: IconButton(
            tooltip: 'Ajouter au panier',
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            onPressed: onAddTap,
            icon: const Icon(Icons.add, color: AppColors.iconPrimary),
          ),
        ),
    ],
  );

  Widget _info() => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          categoryName ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
        ),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body1Medium,
        ),
        const SizedBox(height: 2),
        _stats(),
        const Spacer(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: PriceText(
                amount: price,
                highlighted: _onSale,
                style: AppTypography.header3.copyWith(
                  fontWeight: AppTypography.bold,
                ),
              ),
            ),
            if (_onSale) ...[
              const SizedBox(width: 4),
              Flexible(child: StrikePriceText(amount: compareAtPrice!)),
            ],
          ],
        ),
      ],
    ),
  );

  Widget _stats() {
    final style = AppTypography.caption.copyWith(
      color: AppColors.textSecondary,
    );
    return Row(
      children: [
        Flexible(
          child: Text(
            '+$soldCount vendus | ${ratingAvg.toStringAsFixed(1)} ',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        const Icon(Icons.star_rounded, size: 12, color: AppColors.iconWarning),
        Text(' ($ratingCount)', style: style),
      ],
    );
  }
}

/// Pastille « -10% ».
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.percent, this.suffix = ''});

  final int percent;

  /// Texte ajouté (« off » sur le détail produit).
  final String suffix;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.bgMain,
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
    ),
    child: Text(
      '-$percent%$suffix',
      style: AppTypography.captionBold.copyWith(color: AppColors.textInverse),
    ),
  );
}
