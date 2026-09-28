import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../data/catalog_repository_impl.dart';
import '../../domain/catalog_entities.dart';
import '../../domain/product_query.dart';

/// État d'une liste paginée à scroll infini.
class ProductListState {
  const ProductListState({
    required this.items,
    required this.page,
    required this.total,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  factory ProductListState.fromPage(PageResult<Product> page) =>
      ProductListState(
        items: page.items,
        page: page.page,
        total: page.total,
        hasMore: page.hasMore,
      );

  final List<Product> items;
  final int page;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;

  /// Échec du chargement de la page suivante (la liste reste affichée).
  final Failure? loadMoreError;

  ProductListState copyWith({
    List<Product>? items,
    int? page,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
    Failure? loadMoreError,
    bool clearError = false,
  }) => ProductListState(
    items: items ?? this.items,
    page: page ?? this.page,
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
  );
}

/// Liste de produits pour une [ProductQuery] (Résultats, Discover).
class ProductListNotifier
    extends AutoDisposeFamilyAsyncNotifier<ProductListState, ProductQuery> {
  static const pageSize = 20;

  @override
  Future<ProductListState> build(ProductQuery query) async =>
      ProductListState.fromPage(
        await ref
            .watch(catalogRepositoryProvider)
            .getProducts(query, page: 1, limit: pageSize),
      );

  /// Charge la page suivante ; sans effet si déjà en cours ou terminé.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        state.isLoading) {
      return;
    }
    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));
    try {
      final next = await ref
          .read(catalogRepositoryProvider)
          .getProducts(arg, page: current.page + 1, limit: pageSize);
      final known = {for (final p in current.items) p.id};
      state = AsyncData(
        current.copyWith(
          items: [
            ...current.items,
            ...next.items.where((p) => !known.contains(p.id)),
          ],
          page: next.page,
          total: next.total,
          hasMore: next.hasMore && next.items.isNotEmpty,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: mapToFailure(error),
        ),
      );
    }
  }

  /// Recharge depuis la première page.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // L'erreur est exposée par `state` (AsyncError).
    }
  }
}

final productListProvider = AsyncNotifierProvider.autoDispose
    .family<ProductListNotifier, ProductListState, ProductQuery>(
      ProductListNotifier.new,
    );
