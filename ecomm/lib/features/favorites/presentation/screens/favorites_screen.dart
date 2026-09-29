import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/guest_login_banner.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../../auth/domain/auth_status.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/favorite_product_card.dart';

/// Écran Favoris (Figma 26) : retour, titre centré, grille 2 colonnes des
/// produits mis en favori. En invité, les favoris sont locaux et un bandeau
/// invite à se connecter pour les synchroniser.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  /// Distance du bas (en éléments) à partir de laquelle la page suivante est
  /// demandée.
  static const _prefetch = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(authStatusProvider) == AuthStatus.unauthenticated;
    final async = ref.watch(favoritesListProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Favoris'),
        leading: IconButton(
          tooltip: 'Retour',
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.goNamed(AppRoutes.home),
        ),
      ),
      body: Column(
        children: [
          if (isGuest)
            GuestLoginBanner(
              message: 'Connectez-vous pour retrouver vos favoris partout.',
              onLogin: () => context.pushNamed(
                AppRoutes.login,
                queryParameters: {'from': AppRoutes.path(AppRoutes.favorites)},
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(favoritesProvider.notifier).refresh();
                await ref.read(favoritesListProvider.notifier).refresh();
              },
              child: async.when(
                skipLoadingOnRefresh: false,
                loading: _Skeleton.new,
                error: (error, _) => _Scrollable(
                  child: ErrorState.fromError(
                    error,
                    onRetry: () => ref.invalidate(favoritesListProvider),
                  ),
                ),
                data: (state) => state.items.isEmpty
                    ? const _Scrollable(
                        child: EmptyState(
                          icon: Icons.favorite_border,
                          title: 'Aucun favori',
                          message:
                              'Touchez le cœur d’un produit pour le retrouver ici.',
                        ),
                      )
                    : _Grid(state: state, prefetch: _prefetch),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Grid extends ConsumerWidget {
  const _Grid({required this.state, required this.prefetch});

  final FavoritesListState state;
  final int prefetch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(favoritesListProvider.notifier);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverLayoutBuilder(
            builder: (context, constraints) => SliverGrid.builder(
              gridDelegate: favoriteGridDelegate(constraints.crossAxisExtent),
              itemCount: state.items.length,
              itemBuilder: (context, index) {
                if (state.hasMore && index >= state.items.length - prefetch) {
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => notifier.loadMore(),
                  );
                }
                return FavoriteProductCard(product: state.items[index]);
              },
            ),
          ),
        ),
        SliverToBoxAdapter(child: _footer(notifier)),
      ],
    );
  }

  Widget _footer(FavoritesListNotifier notifier) {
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

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        sliver: SliverLayoutBuilder(
          builder: (context, constraints) => SliverGrid.builder(
            gridDelegate: favoriteGridDelegate(constraints.crossAxisExtent),
            itemCount: 4,
            itemBuilder: (_, _) => const ProductCardSkeleton(),
          ),
        ),
      ),
    ],
  );
}

/// Contenu centré mais défilable, pour que le pull-to-refresh reste possible.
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
