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

  group('Module 12 : onSale / promotion', () {
    test('sérialisés en on_sale / promotion', () {
      const query = ProductQuery(onSale: true, promotion: 7);
      expect(query.toQueryParameters(), {'on_sale': 'true', 'promotion': '7'});
    });

    test('omis par défaut', () {
      final params = const ProductQuery().toQueryParameters();
      expect(params.containsKey('on_sale'), isFalse);
      expect(params.containsKey('promotion'), isFalse);
    });

    test('aller-retour fromQueryParameters', () {
      const query = ProductQuery(onSale: true, promotion: 3, q: 'tee');
      expect(
        ProductQuery.fromQueryParameters(query.toQueryParameters()),
        query,
      );
    });

    test('valeurs invalides ignorées', () {
      final query = ProductQuery.fromQueryParameters({
        'on_sale': 'yes',
        'promotion': 'abc',
      });
      expect(query.onSale, isFalse);
      expect(query.promotion, isNull);
    });

    test('comptent comme filtres actifs ; clearFilters les retire', () {
      const query = ProductQuery(onSale: true, promotion: 2, q: 'x');
      expect(query.activeFilterCount, 2);
      final cleared = query.clearFilters();
      expect(cleared.onSale, isFalse);
      expect(cleared.promotion, isNull);
      expect(cleared.q, 'x');
    });
  });

  group('Module 14 : ages', () {
    test('sérialisés en clé age (liste séparée par des virgules)', () {
      const query = ProductQuery(ages: ['6-9', '10-13']);
      expect(query.toQueryParameters(), {'age': '6-9,10-13'});
    });

    test('omis par défaut', () {
      expect(
        const ProductQuery().toQueryParameters().containsKey('age'),
        isFalse,
      );
    });

    test('fromQueryParameters lit age (espaces et vides ignorés)', () {
      final query = ProductQuery.fromQueryParameters({'age': '0-2, 3-5,,'});
      expect(query.ages, ['0-2', '3-5']);
      expect(ProductQuery.fromQueryParameters({'age': ''}).ages, isEmpty);
    });

    test('aller-retour', () {
      const query = ProductQuery(ages: ['14-18'], brands: ['zara']);
      expect(
        ProductQuery.fromQueryParameters(query.toQueryParameters()),
        query,
      );
    });

    test('compte pour un groupe de filtres actif et clearFilters le vide', () {
      const query = ProductQuery(ages: ['6-9', '10-13']);
      expect(query.activeFilterCount, 1);
      expect(query.clearFilters().ages, isEmpty);
      expect(
        const ProductQuery(ages: ['6-9'], brands: ['a']).activeFilterCount,
        2,
      );
    });
  });
}
