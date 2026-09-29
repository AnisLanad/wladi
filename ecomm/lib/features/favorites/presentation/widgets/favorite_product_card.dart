import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../favorite_actions.dart';
import '../providers/favorites_provider.dart';

/// [ProductCard] de l'écran Favoris : cœur plein, retrait au clic.
class FavoriteProductCard extends ConsumerWidget {
  const FavoriteProductCard({super.key, required this.product});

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
    isFavorite: ref.watch(favoriteIdsProvider)?.contains(product.id) ?? true,
    isOutOfStock: product.isOutOfStock,
    onTap: () => context.pushNamed(
      AppRoutes.productDetail,
      pathParameters: {'slug': product.slug},
    ),
    onFavoriteTap: () => toggleFavorite(context, ref, product.id),
    // TODO(Module 5): ajout rapide au panier.
    onAddTap: () =>
        showAppSnackBar(context, 'L’ajout au panier arrive bientôt.'),
  );
}

/// Grille 2 colonnes des favoris (mêmes proportions que le catalogue).
SliverGridDelegate favoriteGridDelegate(
  double crossAxisExtent, {
  double spacing = 12,
}) {
  final cardWidth = (crossAxisExtent - spacing) / 2;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: spacing,
    mainAxisSpacing: 16,
    mainAxisExtent: ProductCard.heightFor(cardWidth),
  );
}
