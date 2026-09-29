import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../../../shared/widgets/selectable_chip.dart';
import '../../domain/order_entities.dart';
import '../providers/orders_providers.dart';
import '../widgets/order_status_chip.dart';

/// « Mes achats » (entrée du profil) : onglets En cours / Terminées /
/// Annulées, cartes avec statut coloré (component set « orderStatus »).
class MyPurchasesScreen extends ConsumerStatefulWidget {
  const MyPurchasesScreen({
    super.key,
    required this.onOpenOrder,
    this.onStartShopping,
    this.initialTab = OrdersTab.inProgress,
  });

  final ValueChanged<String> onOpenOrder;
  final VoidCallback? onStartShopping;
  final OrdersTab initialTab;

  @override
  ConsumerState<MyPurchasesScreen> createState() => _MyPurchasesScreenState();
}

class _MyPurchasesScreenState extends ConsumerState<MyPurchasesScreen> {
  late OrdersTab _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(ordersListProvider(_tab));
    final counts = async.valueOrNull?.page.counts ?? const {};
    return Scaffold(
      appBar: AppBar(title: const Text('Mes achats')),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: [
                for (final tab in OrdersTab.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SelectableChip(
                      label: counts[tab] != null
                          ? '${tab.label} (${counts[tab]})'
                          : tab.label,
                      selected: tab == _tab,
                      onTap: () => setState(() => _tab = tab),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(ordersListProvider(_tab).notifier).refresh(),
              child: async.when(
                skipLoadingOnRefresh: false,
                loading: () => const Loader(),
                error: (error, _) => _Scrollable(
                  child: ErrorState.fromError(
                    error,
                    onRetry: () => ref.invalidate(ordersListProvider(_tab)),
                  ),
                ),
                data: (state) => state.items.isEmpty
                    ? _Scrollable(
                        child: EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: _emptyTitle(_tab),
                          actionLabel: _tab == OrdersTab.inProgress
                              ? 'Découvrir nos produits'
                              : null,
                          onAction: _tab == OrdersTab.inProgress
                              ? widget.onStartShopping
                              : null,
                        ),
                      )
                    : _OrdersList(
                        tab: _tab,
                        state: state,
                        onOpenOrder: widget.onOpenOrder,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _emptyTitle(OrdersTab tab) => switch (tab) {
    OrdersTab.inProgress => 'Aucune commande en cours',
    OrdersTab.completed => 'Aucune commande livrée',
    OrdersTab.cancelled => 'Aucune commande annulée',
  };
}

/// Permet le pull-to-refresh sur les états vide / erreur.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(height: constraints.maxHeight, child: child),
    ),
  );
}

class _OrdersList extends ConsumerWidget {
  const _OrdersList({
    required this.tab,
    required this.state,
    required this.onOpenOrder,
  });

  final OrdersTab tab;
  final OrdersListState state;
  final ValueChanged<String> onOpenOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(ordersListProvider(tab).notifier);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: state.items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == state.items.length) return _footer(notifier);
        if (state.hasMore && index >= state.items.length - 3) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => notifier.loadMore(),
          );
        }
        final order = state.items[index];
        return OrderSummaryCard(
          order: order,
          onTap: () => onOpenOrder(order.id),
        );
      },
    );
  }

  Widget _footer(OrdersListNotifier notifier) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Loader(size: 24),
      );
    }
    if (state.loadMoreError != null) {
      return Column(
        children: [
          Text(state.loadMoreError!.message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          AppButton.secondary(
            label: 'Réessayer',
            icon: Icons.refresh,
            expand: false,
            size: AppButtonSize.small,
            onPressed: notifier.loadMore,
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}

/// Carte d'une commande : miniature, numéro, date, articles, total, statut.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key, required this.order, this.onTap});

  final OrderSummary order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final names = order.itemNames.join(', ');
    final more = order.itemCount - order.itemNames.length;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SizedBox(
            width: 64,
            height: 76,
            child: AppNetworkImage(
              url: order.thumbnail,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.number,
                        style: AppTypography.body1Medium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    OrderStatusChip(status: order.status),
                  ],
                ),
                Text(
                  Formatters.date(order.createdAt),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                if (names.isNotEmpty)
                  Text(
                    more > 0 ? '$names +$more' : names,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body1.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.itemCount > 1
                            ? '${order.itemCount} articles'
                            : '${order.itemCount} article',
                        style: AppTypography.body2.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    PriceText(amount: order.total),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
