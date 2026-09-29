import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_status.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../catalog/domain/catalog_entities.dart';
import '../domain/favorites_repository.dart';
import 'datasources/favorites_remote_datasource.dart';
import 'favorites_local_storage.dart';

/// Favoris d'un compte : tout passe par l'API.
class RemoteFavoritesRepository implements FavoritesRepository {
  RemoteFavoritesRepository(this._remote, this._local);

  final FavoritesRemoteDataSource _remote;
  final FavoritesLocalStorage _local;

  @override
  Future<Set<String>> favoriteIds() => _remote.ids();

  @override
  Future<PageResult<Product>> favorites({int page = 1, int limit = 20}) =>
      _remote.list(page: page, limit: limit);

  @override
  Future<void> add(String productId) => _remote.add(productId);

  @override
  Future<void> remove(String productId) => _remote.remove(productId);

  @override
  Future<Set<String>> mergeGuestFavorites() async {
    final guestIds = _local.read();
    if (guestIds.isEmpty) return _remote.ids();
    final merged = await _remote.merge(guestIds);
    await _local.clear();
    return merged;
  }
}

/// Favoris d'un invité : identifiants en `shared_preferences`, produits
/// rechargés depuis le catalogue public (`GET /api/products?ids=`).
class GuestFavoritesRepository implements FavoritesRepository {
  GuestFavoritesRepository(this._remote, this._local);

  final FavoritesRemoteDataSource _remote;
  final FavoritesLocalStorage _local;

  @override
  Future<Set<String>> favoriteIds() async => _local.read().toSet();

  @override
  Future<PageResult<Product>> favorites({int page = 1, int limit = 20}) async {
    final ids = _local.read();
    final slice = ids.skip((page - 1) * limit).take(limit).toList();
    final products = await _remote.productsByIds(slice);
    // L'API ne garantit pas l'ordre : on conserve celui du stockage local.
    final byId = {for (final product in products) product.id: product};
    return PageResult(
      items: [
        for (final id in slice)
          if (byId[id] != null) byId[id]!,
      ],
      page: page,
      limit: limit,
      total: ids.length,
    );
  }

  @override
  Future<void> add(String productId) => _local.add(productId);

  @override
  Future<void> remove(String productId) => _local.remove(productId);

  @override
  Future<Set<String>> mergeGuestFavorites() => favoriteIds();
}

/// Implémentation choisie d'après la session courante.
final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  final remote = ref.watch(favoritesRemoteDataSourceProvider);
  final local = ref.watch(favoritesLocalStorageProvider);
  return ref.watch(authStatusProvider) == AuthStatus.authenticated
      ? RemoteFavoritesRepository(remote, local)
      : GuestFavoritesRepository(remote, local);
});
