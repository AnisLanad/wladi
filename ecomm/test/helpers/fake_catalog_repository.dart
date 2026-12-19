import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/domain/catalog_repository.dart';
import 'package:ecomm/features/catalog/domain/product_query.dart';

/// Données de catalogue en mémoire (sans réseau) pour les tests de widgets.
abstract final class CatalogFixtures {
  static const mens = Category(id: 6, name: "Men's", slug: 'mens');
  static const polos = Category(
    id: 8,
    name: 'Polos',
    slug: 'mens-polos',
    parent: mens,
  );

  static Product product(int i, {StockStatus status = StockStatus.inStock}) =>
      Product(
        id: 'p$i',
        slug: 'produit-$i',
        name: 'Produit $i',
        category: polos,
        price: 3500,
        compareAtPrice: i.isEven ? 3900 : null,
        discountPercent: i.isEven ? 10 : 0,
        ratingAvg: 4.5,
        ratingCount: 206,
        soldCount: 620,
        stockStatus: status,
      );

  static final products = [for (var i = 1; i <= 30; i++) product(i)];

  static final detail = ProductDetail(
    summary: product(2),
    description: 'Polo classique piqué.',
    sku: 'LJZ-0001',
    stock: 8,
    fit: 'Regular',
    season: 'Summer',
    attributes: const [ProductAttribute(name: 'Matière', value: 'Coton')],
    sizes: const ['S', 'M'],
    colors: const [
      ColorOption(name: 'Noir', hex: '#1A1A1A'),
      ColorOption(name: 'Blanc', hex: '#FAFAFA'),
    ],
    variants: const [
      ProductVariant(
        id: 1,
        size: 'S',
        color: 'Noir',
        effectivePrice: 3500,
        stock: 4,
      ),
      ProductVariant(
        id: 2,
        size: 'S',
        color: 'Blanc',
        effectivePrice: 3500,
        stock: 0,
      ),
      ProductVariant(
        id: 3,
        size: 'M',
        color: 'Noir',
        effectivePrice: 3700,
        stock: 4,
      ),
      ProductVariant(
        id: 4,
        size: 'M',
        color: 'Blanc',
        effectivePrice: 3500,
        stock: 0,
      ),
    ],
    similar: [product(3), product(4)],
  );

  static final home = HomeFeed(
    tabs: const [
      HomeTab(slug: 'all', name: 'Tout'),
      HomeTab(slug: 'mens', name: "Men's"),
    ],
    banners: const [HomeBanner(id: 1, title: 'Back to school')],
    categories: const [polos, mens],
    newProducts: products.take(4).toList(),
    dailyDeals: products.skip(4).take(4).toList(),
    bestSellers: products.skip(8).take(4).toList(),
  );

  static final categories = CategoryCatalog(
    roots: const [
      Category(id: 6, name: "Men's", slug: 'mens', children: [polos]),
      Category(id: 1, name: "Women's", slug: 'womens'),
    ],
    promoStrip: const PromoStrip(text: 'Back to school discount'),
  );
}

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({this.error, this.homeFeed, this.facets});

  /// Surcharges facultatives des réponses d'accueil / de facettes.
  final HomeFeed? homeFeed;
  final ProductFacets? facets;

  /// Si défini, toutes les méthodes échouent avec cette erreur.
  final Object? error;

  final List<ProductQuery> productQueries = [];

  Future<T> _answer<T>(T value) =>
      error == null ? Future.value(value) : Future.error(error!);

  @override
  Future<HomeFeed> getHome({String tab = 'all', bool forceRefresh = false}) =>
      _answer(homeFeed ?? CatalogFixtures.home);

  @override
  Future<CategoryCatalog> getCategories({bool forceRefresh = false}) =>
      _answer(CatalogFixtures.categories);

  @override
  Future<List<Brand>> getBrands({bool forceRefresh = false}) =>
      _answer(const [Brand(id: 1, name: 'Lacoste', slug: 'lacoste')]);

  @override
  Future<PageResult<Product>> getProducts(
    ProductQuery query, {
    int page = 1,
    int limit = 20,
  }) {
    productQueries.add(query);
    final all = CatalogFixtures.products;
    return _answer(
      PageResult(
        items: all.skip((page - 1) * limit).take(limit).toList(),
        page: page,
        limit: limit,
        total: all.length,
      ),
    );
  }

  @override
  Future<ProductFacets> getFilters({String? category, String? q}) => _answer(
    facets ??
        const ProductFacets(
          brands: [Brand(id: 1, name: 'Lacoste', slug: 'lacoste')],
          sizes: ['S', 'M'],
          colors: [ColorOption(name: 'Noir', hex: '#1A1A1A')],
          fits: ['Regular'],
          seasons: ['Summer'],
          minPrice: 1800,
          maxPrice: 9800,
        ),
  );

  @override
  Future<ProductDetail> getProduct(String slug, {bool forceRefresh = false}) =>
      _answer(CatalogFixtures.detail);

  @override
  Future<SearchSuggestions> search(String q) => _answer(
    SearchSuggestions(
      products: CatalogFixtures.products.take(2).toList(),
      categories: const [CatalogFixtures.polos],
    ),
  );
}
