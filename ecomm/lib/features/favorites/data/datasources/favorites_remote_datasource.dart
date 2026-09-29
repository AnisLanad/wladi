import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../catalog/data/models/catalog_models.dart';
import '../../../catalog/domain/catalog_entities.dart';

/// Appels HTTP des favoris (lèvent une `Failure`).
class FavoritesRemoteDataSource {
  FavoritesRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Set<String>> ids() async =>
      _ids(await _api.get<Map<String, dynamic>>(ApiEndpoints.favoriteIds));

  Future<PageResult<Product>> list({
    required int page,
    required int limit,
  }) async {
    final json = await _api.get<Map<String, dynamic>>(
      ApiEndpoints.favorites,
      query: {'page': '$page', 'limit': '$limit'},
    );
    return _page(json, page: page, limit: limit);
  }

  /// Produits d'une liste d'identifiants (favoris locaux d'un invité).
  Future<List<Product>> productsByIds(List<String> productIds) async {
    if (productIds.isEmpty) return const [];
    final json = await _api.get<Map<String, dynamic>>(
      ApiEndpoints.products,
      query: {'ids': productIds.join(','), 'limit': '${productIds.length}'},
    );
    return _page(json, page: 1, limit: productIds.length).items;
  }

  Future<void> add(String productId) =>
      _api.post<void>(ApiEndpoints.favorite(productId));

  Future<void> remove(String productId) =>
      _api.delete<void>(ApiEndpoints.favorite(productId));

  Future<Set<String>> merge(List<String> productIds) async => _ids(
    await _api.post<Map<String, dynamic>>(
      ApiEndpoints.favoritesMerge,
      data: {'product_ids': productIds},
    ),
  );

  Set<String> _ids(Map<String, dynamic> json) {
    final raw = json['product_ids'];
    return raw is List ? raw.map((e) => '$e').toSet() : <String>{};
  }

  PageResult<Product> _page(
    Map<String, dynamic> json, {
    required int page,
    required int limit,
  }) {
    final raw = json['data'];
    final items = raw is List
        ? raw
              .whereType<Map<String, dynamic>>()
              .map((e) => ProductCardModel.fromJson(e).toEntity())
              .toList()
        : <Product>[];
    final meta = json['meta'] is Map ? json['meta'] as Map : const {};
    return PageResult(
      items: items,
      page: (meta['page'] as num?)?.toInt() ?? page,
      limit: (meta['limit'] as num?)?.toInt() ?? limit,
      total: (meta['total'] as num?)?.toInt() ?? items.length,
    );
  }
}

final favoritesRemoteDataSourceProvider = Provider<FavoritesRemoteDataSource>(
  (ref) => FavoritesRemoteDataSource(ref.watch(apiClientProvider)),
);
