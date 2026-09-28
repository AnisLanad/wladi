import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../domain/product_query.dart';

/// Messages des fonctionnalités livrées par des modules ultérieurs.
abstract final class ComingSoon {
  static const favorites = 'Les favoris arrivent bientôt.';
  static const cart = 'L’ajout au panier arrive bientôt.';
  static const imageSearch = 'Recherche par image bientôt disponible';
}

/// Navigation du catalogue (routes nommées de `core/router`).
extension CatalogNavigation on BuildContext {
  void openProduct(String slug) =>
      pushNamed(AppRoutes.productDetail, pathParameters: {'slug': slug});

  /// Écran Résultats : l'URL porte la recherche, les filtres et le tri.
  /// [title] sert d'indication dans la barre de recherche (« Polos »...).
  void openResults(ProductQuery query, {String? title}) => goNamed(
    AppRoutes.searchResults,
    queryParameters: {
      ...query.toQueryParameters(),
      if (title != null && title.isNotEmpty) 'title': title,
    },
  );

  void showComingSoon(String message) => showAppSnackBar(this, message);
}
