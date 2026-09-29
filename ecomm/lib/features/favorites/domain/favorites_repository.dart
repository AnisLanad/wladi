import '../../catalog/domain/catalog_entities.dart';

/// Contrat des favoris. Toutes les méthodes lèvent une `Failure`.
///
/// Deux implémentations existent : compte connecté (API) et mode invité
/// (`shared_preferences`), choisies par `favoritesRepositoryProvider`.
abstract interface class FavoritesRepository {
  /// Identifiants des produits favoris (cœurs des cartes produit).
  Future<Set<String>> favoriteIds();

  /// Page de produits favoris, du plus récemment ajouté au plus ancien.
  Future<PageResult<Product>> favorites({int page = 1, int limit = 20});

  Future<void> add(String productId);

  Future<void> remove(String productId);

  /// Reprend les favoris accumulés en invité dans le compte qui vient de se
  /// connecter, puis vide le stockage local. Retourne les favoris fusionnés.
  Future<Set<String>> mergeGuestFavorites();
}
