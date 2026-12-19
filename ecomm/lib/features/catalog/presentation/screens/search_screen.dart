import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../domain/catalog_entities.dart';
import '../../domain/product_query.dart';
import '../catalog_navigation.dart';
import '../providers/image_search_providers.dart';
import '../providers/product_list_provider.dart';
import '../providers/search_providers.dart';
import '../widgets/catalog_header.dart';
import '../widgets/search_widgets.dart';

/// Onglet « Recherche » (Figma 23) : suggestions en direct, historique
/// local, « Découvrir » (produits populaires) quand le champ est vide.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  /// Produits proposés quand aucune recherche n'est saisie.
  static const discoverQuery = ProductQuery(sort: ProductSort.popular);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit(String text) {
    final term = text.trim();
    if (term.isEmpty) return;
    ref.read(searchHistoryProvider.notifier).add(term);
    _focusNode.unfocus();
    context.openResults(ProductQuery(q: term));
  }

  void _fill(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    _submit(term);
  }

  void _clear() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final term = ref.watch(searchQueryProvider);
    final onImageSearch =
        ref.watch(imageSearchEnabledProvider).valueOrNull ?? false
        ? context.openImageSearch
        : null;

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
                        : context.goNamed(AppRoutes.home),
                  ),
                  Expanded(
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _controller,
                      builder: (context, value, _) => CatalogSearchBar(
                        controller: _controller,
                        focusNode: _focusNode,
                        autofocus: true,
                        onChanged: ref
                            .read(searchQueryProvider.notifier)
                            .onChanged,
                        onSubmitted: _submit,
                        onClear: value.text.isEmpty ? null : _clear,
                        onImageSearch: onImageSearch,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: term.isEmpty ? _idle() : _suggestions(term)),
            if (onImageSearch != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: AppButton.secondary(
                  label: 'Rechercher par image',
                  icon: Icons.photo_camera_outlined,
                  size: AppButtonSize.small,
                  expand: false,
                  onPressed: onImageSearch,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _idle() {
    final history = ref.watch(searchHistoryProvider);
    final discover = ref.watch(productListProvider(SearchScreen.discoverQuery));

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (history.isNotEmpty) ...[
          _Title(
            'Recherches récentes',
            action: TextButton(
              onPressed: ref.read(searchHistoryProvider.notifier).clear,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.buttonTertiaryText,
                textStyle: AppTypography.body2Medium,
              ),
              child: const Text('Effacer'),
            ),
          ),
          for (final entry in history)
            ListTile(
              dense: true,
              leading: const Icon(
                Icons.history,
                color: AppColors.iconSecondary,
              ),
              title: Text(entry, style: AppTypography.body1),
              trailing: IconButton(
                tooltip: 'Retirer « $entry »',
                icon: const Icon(Icons.close, size: 18),
                color: AppColors.iconSecondary,
                onPressed: () =>
                    ref.read(searchHistoryProvider.notifier).remove(entry),
              ),
              onTap: () => _fill(entry),
            ),
        ],
        const _Title('Découvrir'),
        discover.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Loader(size: 24),
          ),
          error: (error, _) => SizedBox(
            height: 280,
            child: ErrorState.fromError(
              error,
              onRetry: () => ref.invalidate(
                productListProvider(SearchScreen.discoverQuery),
              ),
            ),
          ),
          data: (state) =>
              SuggestionGrid(children: _productTiles(state.items.take(10))),
        ),
      ],
    );
  }

  Widget _suggestions(String term) {
    final async = ref.watch(searchSuggestionsProvider(term));
    return async.when(
      skipLoadingOnReload: true,
      loading: () => const Loader(size: 24),
      error: (error, _) => ErrorState.fromError(
        error,
        onRetry: () => ref.invalidate(searchSuggestionsProvider(term)),
      ),
      data: (suggestions) => ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          ListTile(
            leading: const Icon(Icons.search, color: AppColors.iconMain),
            title: Text(
              'Rechercher « $term »',
              style: AppTypography.body1Medium.copyWith(
                color: AppColors.textMain,
              ),
            ),
            onTap: () => _submit(term),
          ),
          if (suggestions.isEmpty)
            SizedBox(
              height: 280,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Aucune suggestion',
                message: 'Aucun produit ne correspond à « $term ».',
              ),
            ),
          if (suggestions.categories.isNotEmpty) ...[
            const _Title('Catégories'),
            for (final c in suggestions.categories)
              ListTile(
                dense: true,
                leading: const Icon(
                  Icons.category_outlined,
                  color: AppColors.iconSecondary,
                ),
                title: Text(c.name, style: AppTypography.body1),
                subtitle: c.parent == null
                    ? null
                    : Text(
                        c.parent!.name,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                onTap: () => context.openResults(
                  ProductQuery(category: c.slug),
                  title: c.name,
                ),
              ),
          ],
          if (suggestions.products.isNotEmpty) ...[
            const _Title('Découvrir'),
            SuggestionGrid(children: _productTiles(suggestions.products)),
          ],
        ],
      ),
    );
  }

  List<Widget> _productTiles(Iterable<Product> products) => [
    for (final p in products)
      SuggestionTile(
        title: p.name,
        subtitle: p.category?.name,
        imageUrl: p.thumbnailUrl,
        onTap: () => context.openProduct(p.slug),
      ),
  ];
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
    child: Row(
      children: [
        Expanded(child: Text(text, style: AppTypography.body1Bold)),
        ?action,
      ],
    ),
  );
}
