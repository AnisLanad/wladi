import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_query.freezed.dart';

/// Tris de `GET /api/products`.
enum ProductSort {
  relevance('relevance', 'Pertinence'),
  newest('newest', 'Nouveautés'),
  priceAsc('price_asc', 'Prix croissant'),
  priceDesc('price_desc', 'Prix décroissant'),
  popular('popular', 'Popularité'),
  rating('rating', 'Mieux notés');

  const ProductSort(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ProductSort? fromApi(String? value) {
    for (final sort in values) {
      if (sort.apiValue == value) return sort;
    }
    return null;
  }
}

/// Recherche + filtres + tri d'une liste de produits.
///
/// Les clés de [toQueryParameters] sont celles de l'API **et** de la route
/// Résultats : une liste filtrée est donc partageable par son URL.
@freezed
abstract class ProductQuery with _$ProductQuery {
  const factory ProductQuery({
    String? q,
    String? category,
    @Default(<String>[]) List<String> brands,
    double? minPrice,
    double? maxPrice,
    @Default(<String>[]) List<String> sizes,
    @Default(<String>[]) List<String> colors,
    @Default(<String>[]) List<String> fits,
    @Default(<String>[]) List<String> seasons,

    /// Tranches d'âge Wladi (`0-2`, `3-5`…), Module 14 : produits de ces
    /// tranches et produits « tous âges ».
    @Default(<String>[]) List<String> ages,
    int? minRating,
    @Default(false) bool inStockOnly,

    /// Produits remisés (prix barré) — « Offres du jour », Module 12.
    @Default(false) bool onSale,

    /// Produits d'une promotion en cours (écran Offres), Module 12.
    int? promotion,
    ProductSort? sort,
  }) = _ProductQuery;

  const ProductQuery._();

  factory ProductQuery.fromQueryParameters(Map<String, String> params) {
    List<String> list(String key) => (params[key] ?? '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    String? text(String key) {
      final value = params[key]?.trim();
      return (value == null || value.isEmpty) ? null : value;
    }

    return ProductQuery(
      q: text('q'),
      category: text('category'),
      brands: list('brand'),
      minPrice: double.tryParse(params['min_price'] ?? ''),
      maxPrice: double.tryParse(params['max_price'] ?? ''),
      sizes: list('size'),
      colors: list('color'),
      fits: list('fit'),
      seasons: list('season'),
      ages: list('age'),
      minRating: int.tryParse(params['min_rating'] ?? ''),
      inStockOnly: params['in_stock'] == 'true',
      onSale: params['on_sale'] == 'true',
      promotion: int.tryParse(params['promotion'] ?? ''),
      sort: ProductSort.fromApi(params['sort']),
    );
  }

  Map<String, String> toQueryParameters() => {
    if (q != null && q!.trim().isNotEmpty) 'q': q!.trim(),
    if (category != null && category!.isNotEmpty) 'category': category!,
    if (brands.isNotEmpty) 'brand': brands.join(','),
    if (minPrice != null) 'min_price': _amount(minPrice!),
    if (maxPrice != null) 'max_price': _amount(maxPrice!),
    if (sizes.isNotEmpty) 'size': sizes.join(','),
    if (colors.isNotEmpty) 'color': colors.join(','),
    if (fits.isNotEmpty) 'fit': fits.join(','),
    if (seasons.isNotEmpty) 'season': seasons.join(','),
    if (ages.isNotEmpty) 'age': ages.join(','),
    if (minRating != null && minRating! > 0) 'min_rating': '$minRating',
    if (inStockOnly) 'in_stock': 'true',
    if (onSale) 'on_sale': 'true',
    if (promotion != null) 'promotion': '$promotion',
    if (sort != null) 'sort': sort!.apiValue,
  };

  /// Nombre de groupes de filtres actifs (bouton « Filtrer (n) »). La
  /// recherche texte et le tri ne comptent pas.
  int get activeFilterCount => [
    category != null,
    brands.isNotEmpty,
    minPrice != null || maxPrice != null,
    sizes.isNotEmpty,
    colors.isNotEmpty,
    fits.isNotEmpty,
    seasons.isNotEmpty,
    ages.isNotEmpty,
    minRating != null && minRating! > 0,
    inStockOnly,
    onSale,
    promotion != null,
  ].where((active) => active).length;

  /// Mêmes recherche et tri, sans aucun filtre (« Tout effacer »).
  ProductQuery clearFilters() => ProductQuery(q: q, sort: sort);

  /// Tri effectif : pertinence si recherche texte, sinon nouveautés (défauts
  /// de l'API).
  ProductSort get effectiveSort =>
      sort ??
      ((q?.trim().isNotEmpty ?? false)
          ? ProductSort.relevance
          : ProductSort.newest);

  static String _amount(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';
}
