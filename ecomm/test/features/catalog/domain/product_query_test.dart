import 'package:ecomm/features/catalog/domain/product_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toQueryParameters / fromQueryParameters aller-retour', () {
    const query = ProductQuery(
      q: 'jean',
      category: 'mens-jeans',
      brands: ['levis', 'zara'],
      minPrice: 1000,
      maxPrice: 5000.5,
      sizes: ['M'],
      colors: ['Noir'],
      minRating: 4,
      inStockOnly: true,
      sort: ProductSort.priceAsc,
    );
    final params = query.toQueryParameters();
    expect(params, {
      'q': 'jean',
      'category': 'mens-jeans',
      'brand': 'levis,zara',
      'min_price': '1000',
      'max_price': '5000.5',
      'size': 'M',
      'color': 'Noir',
      'min_rating': '4',
      'in_stock': 'true',
      'sort': 'price_asc',
    });
    expect(ProductQuery.fromQueryParameters(params), query);
  });

  test('activeFilterCount ignore recherche et tri', () {
    const query = ProductQuery(
      q: 'x',
      sort: ProductSort.newest,
      brands: ['a', 'b'],
      minPrice: 10,
      inStockOnly: true,
    );
    expect(query.activeFilterCount, 3);
    expect(
      query.clearFilters(),
      const ProductQuery(q: 'x', sort: ProductSort.newest),
    );
  });

  test('effectiveSort : pertinence avec recherche, sinon nouveautes', () {
    expect(const ProductQuery(q: 'x').effectiveSort, ProductSort.relevance);
    expect(const ProductQuery().effectiveSort, ProductSort.newest);
  });
}
