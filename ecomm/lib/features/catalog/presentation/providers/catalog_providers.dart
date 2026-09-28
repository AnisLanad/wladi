import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_repository_impl.dart';
import '../../domain/catalog_entities.dart';

/// Onglet sélectionné sur l'accueil (`all` ou slug de catégorie racine).
class HomeTabNotifier extends Notifier<String> {
  static const all = 'all';

  @override
  String build() => all;

  void select(String slug) => state = slug;
}

final homeTabProvider = NotifierProvider<HomeTabNotifier, String>(
  HomeTabNotifier.new,
);

/// Contenu de l'accueil pour un onglet.
class HomeFeedNotifier extends FamilyAsyncNotifier<HomeFeed, String> {
  @override
  Future<HomeFeed> build(String tab) =>
      ref.watch(catalogRepositoryProvider).getHome(tab: tab);

  /// Pull-to-refresh : ignore le cache et garde l'affichage courant en cas
  /// d'échec.
  Future<void> refresh() async {
    final result = await AsyncValue.guard(
      () => ref
          .read(catalogRepositoryProvider)
          .getHome(tab: arg, forceRefresh: true),
    );
    if (result.hasValue || !state.hasValue) state = result;
  }
}

final homeFeedProvider =
    AsyncNotifierProvider.family<HomeFeedNotifier, HomeFeed, String>(
      HomeFeedNotifier.new,
    );

final categoriesProvider = FutureProvider<CategoryCatalog>(
  (ref) => ref.watch(catalogRepositoryProvider).getCategories(),
);

final brandsProvider = FutureProvider<List<Brand>>(
  (ref) => ref.watch(catalogRepositoryProvider).getBrands(),
);

final productDetailProvider = FutureProvider.autoDispose
    .family<ProductDetail, String>(
      (ref, slug) => ref.watch(catalogRepositoryProvider).getProduct(slug),
    );

/// Facettes du tiroir Filtres pour la catégorie / recherche courantes.
final productFacetsProvider = FutureProvider.autoDispose
    .family<ProductFacets, ({String? category, String? q})>(
      (ref, key) => ref
          .watch(catalogRepositoryProvider)
          .getFilters(category: key.category, q: key.q),
    );
