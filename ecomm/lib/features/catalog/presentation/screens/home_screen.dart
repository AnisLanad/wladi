import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../domain/catalog_entities.dart';
import '../../domain/product_query.dart';
import '../catalog_navigation.dart';
import '../providers/catalog_providers.dart';
import '../providers/image_search_providers.dart';
import '../providers/product_list_provider.dart';
import '../widgets/catalog_header.dart';
import '../widgets/catalog_product_card.dart';
import '../widgets/home_widgets.dart';
import '../widgets/paginated_product_grid.dart';
import '../../../notifications/data/unread_notifications_provider.dart';

/// Onglet « Accueil » (Figma 20).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Flux « Discover » : produits populaires de l'onglet courant.
  static ProductQuery discoverQuery(String tab) => ProductQuery(
    category: tab == HomeTabNotifier.all ? null : tab,
    sort: ProductSort.popular,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onImageSearch =
        ref.watch(imageSearchEnabledProvider).valueOrNull ?? false
        ? context.openImageSearch
        : null;
    final tab = ref.watch(homeTabProvider);
    final feed = ref.watch(homeFeedProvider(tab));
    // Les onglets sont identiques pour tous les flux : on garde ceux de
    // « all » pendant le chargement d'un autre onglet.
    final tabs =
        feed.valueOrNull?.tabs ??
        ref.watch(homeFeedProvider(HomeTabNotifier.all)).valueOrNull?.tabs ??
        const <HomeTab>[];

    Future<void> refresh() => Future.wait([
      ref.read(homeFeedProvider(tab).notifier).refresh(),
      ref.read(productListProvider(discoverQuery(tab)).notifier).refresh(),
    ]);

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.loader,
        onRefresh: refresh,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: CatalogHeader(
                // TODO(Module 4): écran Favoris réel.
                onFavorites: () => context.pushNamed(AppRoutes.favorites),
                onNotifications: () =>
                    context.pushNamed(AppRoutes.notifications),
                unreadNotifications: ref.watch(unreadNotificationsProvider),
                onSearch: () => context.goNamed(AppRoutes.search),
                onImageSearch: onImageSearch,
              ),
            ),
            if (tabs.isNotEmpty)
              SliverToBoxAdapter(
                child: HomeTabs(
                  tabs: tabs,
                  selected: tab,
                  onSelected: ref.read(homeTabProvider.notifier).select,
                ),
              ),
            ...feed.when(
              skipLoadingOnRefresh: true,
              loading: () => [const SliverToBoxAdapter(child: _HomeSkeleton())],
              error: (error, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorState.fromError(
                    error,
                    onRetry: () => ref.invalidate(homeFeedProvider(tab)),
                  ),
                ),
              ],
              data: (data) => [
                ..._sections(context, data, tab),
                const SliverToBoxAdapter(
                  child: SectionHeader(title: 'Découvrir'),
                ),
                PaginatedProductGrid(query: discoverQuery(tab)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _sections(BuildContext context, HomeFeed feed, String tab) {
    final category = tab == HomeTabNotifier.all ? null : tab;
    Widget carousel(String title, List<Product> products, ProductSort sort) =>
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: title,
                onViewAll: () => context.openResults(
                  ProductQuery(category: category, sort: sort),
                  title: title,
                ),
              ),
              ProductCarousel(products: products),
            ],
          ),
        );

    return [
      if (feed.banners.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.only(top: 12),
          sliver: SliverToBoxAdapter(
            child: BannerCarousel(
              banners: feed.banners,
              onTap: (banner) => _openBanner(context, banner),
            ),
          ),
        ),
      if (feed.categories.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: 'Catégories',
            onViewAll: () => context.goNamed(AppRoutes.category),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisExtent: 84,
              crossAxisSpacing: 4,
            ),
            itemCount: feed.categories.length,
            itemBuilder: (context, index) {
              final c = feed.categories[index];
              return CategoryBubble(
                category: c,
                onTap: () => context.openResults(
                  ProductQuery(category: c.slug),
                  title: c.name,
                ),
              );
            },
          ),
        ),
      ],
      if (feed.forYou.isNotEmpty)
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: 'Pour vos enfants'),
              ProductCarousel(products: feed.forYou),
            ],
          ),
        ),
      if (feed.newProducts.isNotEmpty)
        carousel('Nouveautés', feed.newProducts, ProductSort.newest),
      if (feed.dailyDeals.isNotEmpty)
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Offres du jour',
                // Produits remisés (`on_sale`), Module 12.
                onViewAll: () => context.openResults(
                  ProductQuery(
                    category: category,
                    onSale: true,
                    sort: ProductSort.popular,
                  ),
                  title: 'Offres du jour',
                ),
              ),
              ProductCarousel(products: feed.dailyDeals),
            ],
          ),
        ),
      if (feed.bestSellers.isNotEmpty)
        carousel('Meilleures ventes', feed.bestSellers, ProductSort.popular),
    ];
  }

  void _openBanner(BuildContext context, HomeBanner banner) =>
      context.openPromoLink(banner.link, title: banner.title);
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AspectRatio(aspectRatio: 2.1, child: SkeletonBox()),
        const SizedBox(height: 24),
        const SkeletonBox(width: 120, height: 18),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 5; i++)
              const SkeletonBox(width: 52, height: 52, shape: BoxShape.circle),
          ],
        ),
        const SizedBox(height: 24),
        const SkeletonBox(width: 140, height: 18),
        const SizedBox(height: 12),
        SizedBox(
          height: ProductCard.heightFor(156),
          child: const Row(
            children: [
              SizedBox(width: 156, child: ProductCardSkeleton()),
              SizedBox(width: 12),
              SizedBox(width: 156, child: ProductCardSkeleton()),
            ],
          ),
        ),
      ],
    ),
  );
}
