import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../domain/catalog_entities.dart';
import '../../domain/product_query.dart';
import '../catalog_navigation.dart';
import '../providers/catalog_providers.dart';
import '../providers/image_search_providers.dart';
import '../widgets/catalog_header.dart';
import '../widgets/home_widgets.dart';
import '../../../notifications/data/unread_notifications_provider.dart';

/// Onglet « Catégories » (Figma 21) : bandeau promo, sidebar des catégories
/// racines (+ entrées « Marques » et « Nouveautés »), grille des
/// sous-catégories.
class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key});

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  // Racine affichée à droite (état visuel de la sidebar).
  String? _selectedSlug;

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(categoriesProvider);
    final onImageSearch =
        ref.watch(imageSearchEnabledProvider).valueOrNull ?? false
        ? context.openImageSearch
        : null;

    return Scaffold(
      body: Column(
        children: [
          CatalogHeader(
            onFavorites: () => context.pushNamed(AppRoutes.favorites),
            onNotifications: () => context.pushNamed(AppRoutes.notifications),
            unreadNotifications: ref.watch(unreadNotificationsProvider),
            onSearch: () => context.goNamed(AppRoutes.search),
            onImageSearch: onImageSearch,
          ),
          if (catalog.valueOrNull?.promoStrip case final strip?)
            PromoStripBanner(
              text: strip.text,
              onTap: strip.link.isEmpty
                  ? null
                  : () => context.openPromoLink(strip.link, title: strip.text),
            ),
          Expanded(
            child: catalog.when(
              loading: () => const _CategorySkeleton(),
              error: (error, _) => ErrorState.fromError(
                error,
                onRetry: () => ref.invalidate(categoriesProvider),
              ),
              data: (data) => data.roots.isEmpty
                  ? const EmptyState(
                      icon: Icons.category_outlined,
                      title: 'Aucune catégorie',
                    )
                  : RefreshIndicator(
                      color: AppColors.loader,
                      onRefresh: () async {
                        ref.invalidate(categoriesProvider);
                        await ref.read(categoriesProvider.future);
                      },
                      child: _body(data.roots),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(List<Category> roots) {
    final selected = roots.firstWhere(
      (r) => r.slug == _selectedSlug,
      orElse: () => roots.first,
    );
    // Maquette : « Brands » et « New in » juste après la première racine.
    final entries = <Widget>[
      _SidebarItem(
        label: roots.first.name,
        selected: selected.slug == roots.first.slug,
        onTap: () => setState(() => _selectedSlug = roots.first.slug),
      ),
      _SidebarItem(
        label: 'Marques',
        onTap: () => context.goNamed(AppRoutes.brands),
      ),
      _SidebarItem(
        label: 'Nouveautés',
        onTap: () => context.openResults(
          const ProductQuery(sort: ProductSort.newest),
          title: 'Nouveautés',
        ),
      ),
      for (final root in roots.skip(1))
        _SidebarItem(
          label: root.name,
          selected: selected.slug == root.slug,
          onTap: () => setState(() => _selectedSlug = root.slug),
        ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 104,
          color: AppColors.bgPrimary,
          child: ListView(children: entries),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemCount: selected.children.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return CategoryTile(
                  label: 'Tout voir',
                  imageUrl: selected.imageUrl,
                  onTap: () => context.openResults(
                    ProductQuery(category: selected.slug),
                    title: selected.name,
                  ),
                );
              }
              final child = selected.children[index - 1];
              return CategoryTile(
                label: child.name,
                imageUrl: child.imageUrl,
                onTap: () => context.openResults(
                  ProductQuery(category: child.slug),
                  title: child.name,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? AppColors.bgAccentSubtle : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: selected ? AppColors.borderAccent : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            style: AppTypography.body2Medium.copyWith(
              color: selected ? AppColors.textAccent : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}

class _CategorySkeleton extends StatelessWidget {
  const _CategorySkeleton();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 104,
        child: Column(
          children: [
            for (var i = 0; i < 6; i++)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SkeletonBox(height: 14),
              ),
          ],
        ),
      ),
      Expanded(
        child: GridView.count(
          padding: const EdgeInsets.all(12),
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 12,
          childAspectRatio: 0.68,
          physics: const NeverScrollableScrollPhysics(),
          children: [for (var i = 0; i < 9; i++) const SkeletonBox()],
        ),
      ),
    ],
  );
}
