import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/product_card.dart';
import '../../../cart/presentation/cart_actions.dart';
import '../../../favorites/presentation/favorite_actions.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../domain/catalog_entities.dart';
import '../catalog_navigation.dart';

/// [ProductCard] branchée sur un [Product] du catalogue : ouvre le détail,
/// bascule le favori (Module 4), ajout rapide au panier par le « + » (Module 5).
class CatalogProductCard extends ConsumerWidget {
  const CatalogProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ProductCard(
    name: product.name,
    price: product.price,
    imageUrl: product.thumbnailUrl ?? product.imageUrl,
    categoryName: product.category?.name,
    compareAtPrice: product.compareAtPrice,
    discountPercent: product.discountPercent,
    soldCount: product.soldCount,
    ratingAvg: product.ratingAvg,
    ratingCount: product.ratingCount,
    // Tant que les favoris ne sont pas chargés, on suit la réponse de l'API.
    isFavorite:
        ref.watch(favoriteIdsProvider)?.contains(product.id) ??
        product.isFavorite,
    isOutOfStock: product.isOutOfStock,
    onTap: () => context.openProduct(product.slug),
    onFavoriteTap: () => toggleFavorite(context, ref, product.id),
    // Ajout rapide : le serveur choisit la variante par défaut.
    onAddTap: product.isOutOfStock
        ? null
        : () => addToCart(context, ref, productId: product.id),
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
