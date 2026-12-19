import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../../../shared/widgets/selectable_chip.dart';
import '../../domain/catalog_entities.dart';
import '../../domain/product_query.dart';
import '../providers/catalog_providers.dart';

/// Ouvre le tiroir « Filtres » sur le navigateur racine : il recouvre tout
/// l'écran, bottom nav comprise (Figma 25).
Future<void> showFiltersDrawer(
  BuildContext context, {
  required ProductQuery initial,
  required ValueChanged<ProductQuery> onApply,
}) => showGeneralDialog<void>(
  context: context,
  useRootNavigator: true,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  transitionDuration: const Duration(milliseconds: 250),
  pageBuilder: (context, _, _) => Align(
    alignment: Alignment.centerRight,
    child: FiltersDrawer(initial: initial, onApply: onApply),
  ),
  transitionBuilder: (context, animation, _, child) => SlideTransition(
    position: Tween(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
    child: child,
  ),
);

/// Tiroir latéral « Filtres » (Figma 25).
///
/// Travaille sur un brouillon de [initial] ; [onApply] reçoit la requête
/// complète (recherche et tri conservés) quand on touche « Appliquer ».
class FiltersDrawer extends ConsumerStatefulWidget {
  const FiltersDrawer({
    super.key,
    required this.initial,
    required this.onApply,
  });

  final ProductQuery initial;
  final ValueChanged<ProductQuery> onApply;

  @override
  ConsumerState<FiltersDrawer> createState() => _FiltersDrawerState();
}

class _FiltersDrawerState extends ConsumerState<FiltersDrawer> {
  // Brouillon du formulaire, validé par « Appliquer les filtres ».
  late ProductQuery _draft = widget.initial;
  final _minController = TextEditingController();
  final _maxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncPriceFields();
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _syncPriceFields() {
    _minController.text = _draft.minPrice == null
        ? ''
        : Formatters.priceAmount(_draft.minPrice!);
    _maxController.text = _draft.maxPrice == null
        ? ''
        : Formatters.priceAmount(_draft.maxPrice!);
  }

  void _update(ProductQuery next) => setState(() => _draft = next);

  List<String> _toggle(List<String> values, String value) =>
      values.contains(value)
      ? values.where((v) => v != value).toList()
      : [...values, value];

  void _clearAll() {
    _update(_draft.clearFilters());
    _syncPriceFields();
  }

  void _apply(ProductFacets? facets) {
    var query = _draft;
    // Une borne égale à la limite des facettes n'est pas un filtre.
    if (facets != null) {
      if (query.minPrice != null && query.minPrice! <= facets.minPrice) {
        query = query.copyWith(minPrice: null);
      }
      if (query.maxPrice != null && query.maxPrice! >= facets.maxPrice) {
        query = query.copyWith(maxPrice: null);
      }
    }
    if (query.minPrice != null &&
        query.maxPrice != null &&
        query.minPrice! > query.maxPrice!) {
      query = query.copyWith(
        minPrice: query.maxPrice,
        maxPrice: query.minPrice,
      );
    }
    Navigator.of(context).pop();
    widget.onApply(query);
  }

  @override
  Widget build(BuildContext context) {
    final facetsAsync = ref.watch(
      productFacetsProvider((category: _draft.category, q: _draft.q)),
    );
    final facets = facetsAsync.valueOrNull;
    final width = MediaQuery.sizeOf(context).width;

    return Drawer(
      width: width * 0.85 > 360 ? 360 : width * 0.85,
      backgroundColor: AppColors.bgSurface,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Filtres', style: AppTypography.header2),
                  ),
                  TextButton(
                    onPressed: _draft.activeFilterCount == 0 ? null : _clearAll,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.buttonTertiaryText,
                      textStyle: AppTypography.body2Medium,
                    ),
                    child: const Text('Tout effacer'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: facetsAsync.when(
                skipLoadingOnReload: true,
                loading: () => const Loader(),
                error: (error, _) => ErrorState.fromError(
                  error,
                  onRetry: () => ref.invalidate(
                    productFacetsProvider((
                      category: _draft.category,
                      q: _draft.q,
                    )),
                  ),
                ),
                data: _sections,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: AppButton(
                label: 'Appliquer les filtres',
                onPressed: () => _apply(facets),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sections(ProductFacets facets) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    children: [
      const _GroupTitle('Général'),
      _FilterSection(
        title: 'Catégorie',
        badge: _draft.category == null ? null : 1,
        child: _categoryPicker(),
      ),
      _FilterSection(
        title: 'Prix',
        initiallyExpanded: true,
        badge: _draft.minPrice != null || _draft.maxPrice != null ? 1 : null,
        child: _priceRange(facets),
      ),
      _FilterSection(
        title: 'Disponibilité',
        badge: _draft.inStockOnly ? 1 : null,
        child: CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: AppColors.bgMain,
          value: _draft.inStockOnly,
          title: Text('En stock uniquement', style: AppTypography.body1),
          onChanged: (value) =>
              _update(_draft.copyWith(inStockOnly: value ?? false)),
        ),
      ),
      if (facets.brands.isNotEmpty)
        _FilterSection(
          title: 'Marque',
          badge: _nonZero(_draft.brands.length),
          child: _chips(
            [for (final b in facets.brands) (value: b.slug, label: b.name)],
            _draft.brands,
            (slug) =>
                _update(_draft.copyWith(brands: _toggle(_draft.brands, slug))),
          ),
        ),
      const _GroupTitle('Caractéristiques'),
      if (facets.sizes.isNotEmpty)
        _FilterSection(
          title: 'Tailles',
          initiallyExpanded: true,
          badge: _nonZero(_draft.sizes.length),
          child: _chips(
            [for (final s in facets.sizes) (value: s, label: s)],
            _draft.sizes,
            (s) => _update(_draft.copyWith(sizes: _toggle(_draft.sizes, s))),
          ),
        ),
      if (facets.colors.isNotEmpty)
        _FilterSection(
          title: 'Couleurs',
          initiallyExpanded: true,
          badge: _nonZero(_draft.colors.length),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final c in facets.colors)
                ColorSwatchDot(
                  hex: c.hex,
                  name: c.name,
                  size: 28,
                  selected: _draft.colors.contains(c.name),
                  onTap: () => _update(
                    _draft.copyWith(colors: _toggle(_draft.colors, c.name)),
                  ),
                ),
            ],
          ),
        ),
      if (facets.ageRanges.isNotEmpty)
        _FilterSection(
          title: 'Âge',
          initiallyExpanded: true,
          badge: _nonZero(_draft.ages.length),
          child: _chips(
            [
              for (final a in facets.ageRanges)
                (value: a, label: '${a.replaceAll('-', '–')} ans'),
            ],
            _draft.ages,
            (a) => _update(_draft.copyWith(ages: _toggle(_draft.ages, a))),
          ),
        ),
      if (facets.fits.isNotEmpty)
        _FilterSection(
          title: 'Coupe',
          badge: _nonZero(_draft.fits.length),
          child: _chips(
            [for (final f in facets.fits) (value: f, label: f)],
            _draft.fits,
            (f) => _update(_draft.copyWith(fits: _toggle(_draft.fits, f))),
          ),
        ),
      if (facets.seasons.isNotEmpty)
        _FilterSection(
          title: 'Saison',
          badge: _nonZero(_draft.seasons.length),
          child: _chips(
            [for (final s in facets.seasons) (value: s, label: s)],
            _draft.seasons,
            (s) =>
                _update(_draft.copyWith(seasons: _toggle(_draft.seasons, s))),
          ),
        ),
      const _GroupTitle('Notes et avis'),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _draft.minRating == null
                    ? 'Note minimale'
                    : '${_draft.minRating} étoiles et plus',
                style: AppTypography.body1Medium,
              ),
            ),
            RatingStars(
              rating: (_draft.minRating ?? 0).toDouble(),
              size: 22,
              onChanged: (stars) => _update(
                _draft.copyWith(
                  minRating: _draft.minRating == stars ? null : stars,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
    ],
  );

  int? _nonZero(int count) => count == 0 ? null : count;

  Widget _chips(
    List<({String value, String label})> options,
    List<String> selected,
    ValueChanged<String> onToggle,
  ) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final o in options)
        SelectableChip(
          label: o.label,
          selected: selected.contains(o.value),
          onTap: () => onToggle(o.value),
        ),
    ],
  );

  Widget _categoryPicker() {
    final catalog = ref.watch(categoriesProvider);
    return catalog.when(
      loading: () =>
          const Padding(padding: EdgeInsets.all(8), child: Loader(size: 20)),
      error: (_, _) => Text(
        'Catégories indisponibles.',
        style: AppTypography.body2.copyWith(color: AppColors.textError),
      ),
      data: (catalog) {
        final selected = _draft.category;
        Category? activeRoot;
        for (final root in catalog.roots) {
          if (root.slug == selected ||
              root.children.any((c) => c.slug == selected)) {
            activeRoot = root;
          }
        }
        void pick(String? slug) =>
            _update(_draft.copyWith(category: slug == selected ? null : slug));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final root in catalog.roots)
                  SelectableChip(
                    label: root.name,
                    selected: root.slug == selected,
                    onTap: () => pick(root.slug),
                  ),
              ],
            ),
            if (activeRoot != null && activeRoot.children.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                activeRoot.name,
                style: AppTypography.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final child in activeRoot.children)
                    SelectableChip(
                      label: child.name,
                      selected: child.slug == selected,
                      onTap: () => pick(child.slug),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _priceRange(ProductFacets facets) {
    final min = facets.minPrice;
    final max = facets.maxPrice;
    final canSlide = max > min;
    final start = (_draft.minPrice ?? min).clamp(min, max).toDouble();
    final end = (_draft.maxPrice ?? max).clamp(min, max).toDouble();

    return Column(
      children: [
        if (canSlide)
          RangeSlider(
            min: min,
            max: max,
            values: RangeValues(start, end <= start ? start : end),
            activeColor: AppColors.bgAccent,
            inactiveColor: AppColors.bgAccentMuted,
            onChanged: (range) {
              _update(
                _draft.copyWith(
                  minPrice: range.start.roundToDouble(),
                  maxPrice: range.end.roundToDouble(),
                ),
              );
              _syncPriceFields();
            },
          ),
        Row(
          children: [
            Expanded(
              child: _PriceField(
                controller: _minController,
                hint: Formatters.priceAmount(min),
                label: 'Prix minimum',
                onChanged: (v) => _update(_draft.copyWith(minPrice: v)),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text('—'),
            ),
            Expanded(
              child: _PriceField(
                controller: _maxController,
                hint: Formatters.priceAmount(max),
                label: 'Prix maximum',
                onChanged: (v) => _update(_draft.copyWith(maxPrice: v)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PriceField extends StatelessWidget {
  const _PriceField({
    required this.controller,
    required this.hint,
    required this.label,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final String label;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      textAlign: TextAlign.center,
      style: AppTypography.body2,
      onChanged: (v) => onChanged(double.tryParse(v)),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        semanticCounterText: label,
        hintStyle: AppTypography.body2.copyWith(
          color: AppColors.inputPlaceholder,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        enabledBorder: border(AppColors.inputBorder),
        border: border(AppColors.inputBorder),
        focusedBorder: border(AppColors.inputBorderFocus),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
    child: Text(title, style: AppTypography.header3),
  );
}

/// Section repliable avec compteur de valeurs choisies.
class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.badge,
  });

  final String title;
  final Widget child;
  final bool initiallyExpanded;
  final int? badge;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
    child: ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      expandedAlignment: Alignment.centerLeft,
      iconColor: AppColors.iconPrimary,
      collapsedIconColor: AppColors.iconPrimary,
      shape: const Border(bottom: BorderSide(color: AppColors.divider)),
      collapsedShape: const Border(
        bottom: BorderSide(color: AppColors.divider),
      ),
      title: Row(
        children: [
          Text(title, style: AppTypography.body1Medium),
          if (badge != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.bgMain,
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              ),
              child: Text(
                '$badge',
                style: AppTypography.captionBold.copyWith(
                  color: AppColors.textInverse,
                ),
              ),
            ),
          ],
        ],
      ),
      children: [child],
    ),
  );
}
