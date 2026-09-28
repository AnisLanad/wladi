import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/catalog_entities.dart';
import '../models/catalog_models.dart';

/// Appels HTTP de la feature catalogue (lèvent une `Failure`).
class CatalogRemoteDataSource {
  CatalogRemoteDataSource(this._api);

  final ApiClient _api;

  Future<HomeFeedModel> home(String tab) async => HomeFeedModel.fromJson(
    await _api.get<Map<String, dynamic>>(
      ApiEndpoints.home,
      query: {'tab': tab},
    ),
  );

  Future<({List<CategoryModel> roots, PromoStripModel? promoStrip})>
  categories() async {
    final json = await _api.get<Map<String, dynamic>>(ApiEndpoints.categories);
    final strip = json['promo_strip'];
    return (
      roots: _list(json['data'], CategoryModel.fromJson),
      promoStrip: strip is Map<String, dynamic>
          ? PromoStripModel.fromJson(strip)
          : null,
    );
  }

  Future<List<BrandModel>> brands() async => _list(
    (await _api.get<Map<String, dynamic>>(ApiEndpoints.brands))['data'],
    BrandModel.fromJson,
  );

  Future<PageResult<ProductCardModel>> products(
    Map<String, String> query, {
    required int page,
    required int limit,
  }) async {
    final json = await _api.get<Map<String, dynamic>>(
      ApiEndpoints.products,
      query: {...query, 'page': '$page', 'limit': '$limit'},
    );
    final meta = json['meta'] is Map ? json['meta'] as Map : const {};
    final items = _list(json['data'], ProductCardModel.fromJson);
    return PageResult(
      items: items,
      page: (meta['page'] as num?)?.toInt() ?? page,
      limit: (meta['limit'] as num?)?.toInt() ?? limit,
      total: (meta['total'] as num?)?.toInt() ?? items.length,
    );
  }

  Future<ProductFacetsModel> filters(Map<String, String> query) async =>
      ProductFacetsModel.fromJson(
        await _api.get<Map<String, dynamic>>(
          ApiEndpoints.productFilters,
          query: query,
        ),
      );

  Future<ProductDetailModel> product(String slug) async =>
      ProductDetailModel.fromJson(
        await _api.get<Map<String, dynamic>>(ApiEndpoints.product(slug)),
      );

  Future<SearchSuggestionsModel> search(String q) async =>
      SearchSuggestionsModel.fromJson(
        await _api.get<Map<String, dynamic>>(
          ApiEndpoints.search,
          query: {'q': q},
        ),
      );

  static List<T> _list<T>(
    Object? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) => raw is List
      ? raw.whereType<Map<String, dynamic>>().map(fromJson).toList()
      : <T>[];
}

final catalogRemoteDataSourceProvider = Provider<CatalogRemoteDataSource>(
  (ref) => CatalogRemoteDataSource(ref.watch(apiClientProvider)),
);
