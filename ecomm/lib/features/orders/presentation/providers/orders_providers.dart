import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../data/orders_repository_impl.dart';
import '../../domain/order_entities.dart';

/// Liste d'un onglet de « Mes achats » (pages cumulées).
class OrdersListState {
  const OrdersListState({
    required this.page,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final OrderPage page;
  final bool isLoadingMore;
  final Failure? loadMoreError;

  List<OrderSummary> get items => page.items;

  bool get hasMore => page.hasMore;

  OrdersListState copyWith({
    OrderPage? page,
    bool? isLoadingMore,
    Failure? loadMoreError,
    bool clearError = false,
  }) => OrdersListState(
    page: page ?? this.page,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
  );
}

class OrdersListNotifier
    extends AutoDisposeFamilyAsyncNotifier<OrdersListState, OrdersTab> {
  static const pageSize = 20;

  @override
  Future<OrdersListState> build(OrdersTab tab) async => OrdersListState(
    page: await ref
        .watch(ordersRepositoryProvider)
        .orders(tab: tab, limit: pageSize),
  );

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
          .read(ordersRepositoryProvider)
          .orders(tab: arg, page: current.page.page + 1, limit: pageSize);
      final known = {for (final order in current.items) order.id};
      state = AsyncData(
        current.copyWith(
          page: next.copyWith(
            items: [
              ...current.items,
              ...next.items.where((order) => !known.contains(order.id)),
            ],
            // Sans nouvel élément, on considère la liste complète.
            total: next.items.isEmpty ? current.items.length : next.total,
          ),
          isLoadingMore: false,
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

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // L'erreur est exposée par `state` (AsyncError).
    }
  }
}

final ordersListProvider = AsyncNotifierProvider.autoDispose
    .family<OrdersListNotifier, OrdersListState, OrdersTab>(
      OrdersListNotifier.new,
    );

/// Détail / suivi d'une commande (Figma 32).
final orderDetailProvider = FutureProvider.autoDispose
    .family<OrderDetail, String>(
      (ref, id) => ref.watch(ordersRepositoryProvider).order(id),
    );

/// « Commander à nouveau » : les listes et le détail restent inchangés.
final reorderProvider = Provider<Future<ReorderResult> Function(String)>(
  (ref) =>
      (id) => ref.read(ordersRepositoryProvider).reorder(id),
);
