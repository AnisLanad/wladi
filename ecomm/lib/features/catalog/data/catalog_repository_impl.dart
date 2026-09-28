import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/catalog_entities.dart';
import '../domain/catalog_repository.dart';
import '../domain/product_query.dart';
import 'datasources/catalog_remote_datasource.dart';

/// Implémentation avec un cache mémoire à durée de vie courte pour les
/// lectures stables. Les listes paginées et la recherche ne sont pas cachées.
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(
    this._remote, {
    this.ttl = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final CatalogRemoteDataSource _remote;
  final Duration ttl;
  final DateTime Function() _now;

  final _cache = <String, _Entry<Object>>{};

  Future<T> _cached<T extends Object>(
    String key,
    bool forceRefresh,
    Future<T> Function() load,
  ) async {
    final entry = _cache[key];
    if (!forceRefresh && entry != null && _now().difference(entry.at) < ttl) {
      return entry.value as T;
    }
    final value = await load();
    _cache[key] = _Entry(value, _now());
    return value;
  }

  /// Vide le cache (déconnexion, changement de compte...).
  void clearCache() => _cache.clear();

  @override
  Future<HomeFeed> getHome({String tab = 'all', bool forceRefresh = false}) =>
      _cached(
        'home:$tab',
        forceRefresh,
        () async => (await _remote.home(tab)).toEntity(),
      );

  @override
  Future<CategoryCatalog> getCategories({bool forceRefresh = false}) =>
      _cached('categories', forceRefresh, () async {
        final result = await _remote.categories();
        return CategoryCatalog(
          roots: result.roots.map((c) => c.toEntity()).toList(),
          promoStrip: result.promoStrip?.toEntity(),
        );
      });

  @override
  Future<List<Brand>> getBrands({bool forceRefresh = false}) => _cached(
    'brands',
    forceRefresh,
    () async => (await _remote.brands()).map((b) => b.toEntity()).toList(),
  );

  @override
  Future<PageResult<Product>> getProducts(
    ProductQuery query, {
    int page = 1,
    int limit = 20,
  }) async {
    final result = await _remote.products(
      query.toQueryParameters(),
      page: page,
      limit: limit,
    );
    return PageResult(
      items: result.items.map((p) => p.toEntity()).toList(),
      page: result.page,
      limit: result.limit,
      total: result.total,
    );
  }

  @override
  Future<ProductFacets> getFilters({String? category, String? q}) {
    final params = {
      if (category != null && category.isNotEmpty) 'category': category,
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
    };
    return _cached(
      'filters:${params['category'] ?? ''}:${params['q'] ?? ''}',
      false,
      () async => (await _remote.filters(params)).toEntity(),
    );
  }

  @override
  Future<ProductDetail> getProduct(String slug, {bool forceRefresh = false}) =>
      _cached(
        'product:$slug',
        forceRefresh,
        () async => (await _remote.product(slug)).toEntity(),
      );

  @override
  Future<SearchSuggestions> search(String q) async {
    final term = q.trim();
    if (term.isEmpty) return const SearchSuggestions();
    return (await _remote.search(term)).toEntity();
  }
}

class _Entry<T> {
  const _Entry(this.value, this.at);

  final T value;
  final DateTime at;
}

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepositoryImpl(ref.watch(catalogRemoteDataSourceProvider)),
);
