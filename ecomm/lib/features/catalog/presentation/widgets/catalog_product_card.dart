import 'package:flutter/material.dart';

import '../../../../shared/widgets/product_card.dart';
import '../../domain/catalog_entities.dart';
import '../catalog_navigation.dart';

/// [ProductCard] branchée sur un [Product] du catalogue : ouvre le détail.
/// Favoris (Module 4) et ajout rapide (Module 5) : message « bientôt ».
class CatalogProductCard extends StatelessWidget {
  const CatalogProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => ProductCard(
    name: product.name,
    price: product.price,
    imageUrl: product.thumbnailUrl ?? product.imageUrl,
    categoryName: product.category?.name,
    compareAtPrice: product.compareAtPrice,
    discountPercent: product.discountPercent,
    soldCount: product.soldCount,
    ratingAvg: product.ratingAvg,
    ratingCount: product.ratingCount,
    isFavorite: product.isFavorite,
    isOutOfStock: product.isOutOfStock,
    onTap: () => context.openProduct(product.slug),
    // TODO(Module 4): basculer le favori.
    onFavoriteTap: () => context.showComingSoon(ComingSoon.favorites),
    // TODO(Module 5): ajout rapide au panier.
    onAddTap: () => context.showComingSoon(ComingSoon.cart),
  );
}

/// Carrousel horizontal de cartes (New products, Daily deals, Related...).
class ProductCarousel extends StatelessWidget {
  const ProductCarousel({
    super.key,
    required this.products,
    this.cardWidth = 156,
  });

  final List<Product> products;
  final double cardWidth;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: ProductCard.heightFor(cardWidth),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) => SizedBox(
        width: cardWidth,
        child: CatalogProductCard(product: products[index]),
      ),
    ),
  );
}

/// Grille 2 colonnes dont la hauteur des cases suit celle des cartes.
SliverGridDelegate productGridDelegate(
  double crossAxisExtent, {
  double horizontalPadding = 16,
  double spacing = 12,
}) {
  final cardWidth = (crossAxisExtent - horizontalPadding * 2 - spacing) / 2;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: spacing,
    mainAxisSpacing: 16,
    mainAxisExtent: ProductCard.heightFor(cardWidth),
  );
}
