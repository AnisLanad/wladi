import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/product_query.dart';
import '../catalog_navigation.dart';
import '../providers/image_search_providers.dart';
import '../providers/product_list_provider.dart';
import '../providers/search_providers.dart';
import '../widgets/catalog_header.dart';
import '../widgets/filters_drawer.dart';
import '../widgets/paginated_product_grid.dart';
import '../widgets/sort_sheet.dart';

/// Liste / Résultats (Figma 24) : recherche éditable, « N résultats »,
/// Filtrer (n), Trier par, grille 2 colonnes à scroll infini.
///
/// La [query] vient de l'URL ; tout changement (recherche, filtres, tri)
/// navigue vers une nouvelle URL.
class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key, required this.query, this.title});

  final ProductQuery query;

  /// Indication de la barre de recherche (nom de catégorie, de marque...).
  final String? title;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  late final _controller = TextEditingController(text: widget.query.q ?? '');

  ProductQuery get _query => widget.query;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(ProductQuery query) =>
      context.openResults(query, title: widget.title);

  void _submit(String text) {
    final term = text.trim();
    if (term.isNotEmpty) ref.read(searchHistoryProvider.notifier).add(term);
    _open(_query.copyWith(q: term.isEmpty ? null : term));
  }

  Future<void> _sort() async {
    final hasText = _query.q?.trim().isNotEmpty ?? false;
    final sort = await showSortSheet(
      context,
      selected: _query.effectiveSort,
      includeRelevance: hasText,
    );
    if (sort != null && sort != _query.effectiveSort) {
      _open(_query.copyWith(sort: sort));
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(productListProvider(_query));
    final onImageSearch =
        ref.watch(imageSearchEnabledProvider).valueOrNull ?? false
        ? context.openImageSearch
        : null;
    final total = list.valueOrNull?.total;
    final filterCount = _query.activeFilterCount;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Retour',
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.goNamed(AppRoutes.search),
                  ),
                  Expanded(
                    child: CatalogSearchBar(
                      controller: _controller,
                      hint: widget.title ?? 'Rechercher un produit…',
                      onSubmitted: _submit,
                      onImageSearch: onImageSearch,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      total == null
                          ? ''
                          : '$total résultat${total > 1 ? 's' : ''}',
                      style: AppTypography.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  _PillButton(
                    icon: Icons.tune,
                    label: filterCount == 0
                        ? 'Filtrer'
                        : 'Filtrer ($filterCount)',
                    active: filterCount > 0,
                    onTap: () => showFiltersDrawer(
                      context,
                      initial: _query,
                      onApply: _open,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _PillButton(
                    icon: Icons.swap_vert,
                    label: 'Trier',
                    active: _query.sort != null,
                    onTap: _sort,
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.loader,
                onRefresh: () =>
                    ref.read(productListProvider(_query).notifier).refresh(),
                child: CustomScrollView(
                  slivers: [
                    PaginatedProductGrid(
                      query: _query,
                      onClearFilters: filterCount == 0
                          ? null
                          : () => _open(_query.clearFilters()),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.textMain : AppColors.textPrimary;
    return Material(
      color: active ? AppColors.bgMainSubtle : AppColors.bgSurface,
      shape: StadiumBorder(
        side: BorderSide(
          color: active ? AppColors.borderMain : AppColors.borderSecondary,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTypography.body2Medium.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
