import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../domain/product_query.dart';

/// Messages des fonctionnalités livrées par des modules ultérieurs.
abstract final class ComingSoon {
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

  /// Lien administrable d'une bannière ou du bandeau promo : `product:<slug>`,
  /// `category:<slug>`, `offers` ou `promotion:<id>` (écran Offres, Module 12).
  /// Les URLs externes ne sont pas encore ouvertes.
  void openPromoLink(String link, {String? title}) {
    final value = link.trim();
    if (value.startsWith('product:')) {
      openProduct(value.substring('product:'.length));
    } else if (value.startsWith('category:')) {
      openResults(
        ProductQuery(category: value.substring('category:'.length)),
        title: title,
      );
    } else if (value.startsWith('promotion:')) {
      final id = int.tryParse(value.substring('promotion:'.length));
      if (id == null) return;
      openResults(ProductQuery(promotion: id), title: title);
    } else if (value == 'offers') {
      pushNamed(AppRoutes.offers);
    }
  }

  void showComingSoon(String message) => showAppSnackBar(this, message);
}
