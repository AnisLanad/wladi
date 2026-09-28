import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../domain/product_query.dart';
import '../providers/product_list_provider.dart';
import 'catalog_product_card.dart';

/// Grille paginée (sliver) à scroll infini pour une [ProductQuery] :
/// squelettes au premier chargement, erreur avec retry, état vide, pied de
/// liste (chargement / erreur de la page suivante).
class PaginatedProductGrid extends ConsumerWidget {
  const PaginatedProductGrid({
    super.key,
    required this.query,
    this.emptyTitle = 'Aucun produit trouvé',
    this.emptyMessage = 'Essayez d’autres mots-clés ou retirez des filtres.',
    this.onClearFilters,
  });

  final ProductQuery query;
  final String emptyTitle;
  final String emptyMessage;
  final VoidCallback? onClearFilters;

  /// Distance du bas (en éléments) à partir de laquelle la page suivante est
  /// demandée.
  static const _prefetch = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = productListProvider(query);
    final async = ref.watch(provider);

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: async.when(
        skipLoadingOnRefresh: false,
        loading: () => _skeleton(),
        error: (error, _) => SliverToBoxAdapter(
          child: SizedBox(
            height: 320,
            child: ErrorState.fromError(
              error,
              onRetry: () => ref.invalidate(provider),
            ),
          ),
        ),
        data: (state) {
          if (state.items.isEmpty) {
            return SliverToBoxAdapter(
              child: SizedBox(
                height: 320,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: emptyTitle,
                  message: emptyMessage,
                  actionLabel: onClearFilters == null
                      ? null
                      : 'Effacer les filtres',
                  onAction: onClearFilters,
                ),
              ),
            );
          }
          final notifier = ref.read(provider.notifier);
          return SliverMainAxisGroup(
            slivers: [
              SliverLayoutBuilder(
                builder: (context, constraints) => SliverGrid.builder(
                  gridDelegate: productGridDelegate(
                    constraints.crossAxisExtent,
                    horizontalPadding: 0,
                  ),
                  itemCount: state.items.length,
                  itemBuilder: (context, index) {
                    if (state.hasMore &&
                        index >= state.items.length - _prefetch) {
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => notifier.loadMore(),
                      );
                    }
                    return CatalogProductCard(product: state.items[index]);
                  },
                ),
              ),
              SliverToBoxAdapter(child: _footer(state, notifier)),
            ],
          );
        },
      ),
    );
  }

  Widget _skeleton() => SliverLayoutBuilder(
    builder: (context, constraints) => SliverGrid.builder(
      gridDelegate: productGridDelegate(
        constraints.crossAxisExtent,
        horizontalPadding: 0,
      ),
      itemCount: 4,
      itemBuilder: (_, _) => const ProductCardSkeleton(),
    ),
  );

  Widget _footer(ProductListState state, ProductListNotifier notifier) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Loader(size: 24),
      );
    }
    if (state.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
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
        ),
      );
    }
    return const SizedBox(height: 24);
  }
}
