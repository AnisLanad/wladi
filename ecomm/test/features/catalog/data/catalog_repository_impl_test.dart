import 'package:ecomm/features/catalog/data/catalog_repository_impl.dart';
import 'package:ecomm/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:ecomm/features/catalog/data/models/catalog_models.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/domain/product_query.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogRemoteDataSource extends Mock
    implements CatalogRemoteDataSource {}

void main() {
  late MockCatalogRemoteDataSource remote;
  late DateTime now;
  late CatalogRepositoryImpl repository;

  final homeJson = HomeFeedModel.fromJson(const {
    'tabs': [],
    'banners': [],
    'categories': [],
    'new_products': [],
    'daily_deals': [],
    'best_sellers': [],
  });

  final categoriesResult = (
    roots: <CategoryModel>[
      const CategoryModel(id: 1, name: "Men's", slug: 'mens'),
    ],
    promoStrip: null,
  );

  final brandsResult = [
    const BrandModel(id: 1, name: 'Lacoste', slug: 'lacoste'),
  ];

  final facetsJson = ProductFacetsModel.fromJson(const {
    'brands': [],
    'sizes': [],
    'colors': [],
    'fits': [],
    'seasons': [],
    'min_price': '0',
    'max_price': '0',
  });

  final detailJson = ProductDetailModel.fromJson(const {
    'id': 'p1',
    'slug': 'p1',
    'name': 'P1',
    'price': '10.00',
    'stock_status': 'in_stock',
  });

  setUp(() {
    remote = MockCatalogRemoteDataSource();
    now = DateTime(2024, 1, 1, 12);
    repository = CatalogRepositoryImpl(remote, clock: () => now);

    when(() => remote.home(any())).thenAnswer((_) async => homeJson);
    when(remote.categories).thenAnswer((_) async => categoriesResult);
    when(remote.brands).thenAnswer((_) async => brandsResult);
    when(() => remote.filters(any())).thenAnswer((_) async => facetsJson);
    when(() => remote.product(any())).thenAnswer((_) async => detailJson);
  });

  group('cache mémoire (5 min)', () {
    test(
      'getHome ne rappelle pas la source dans la fenetre de 5 min',
      () async {
        await repository.getHome(tab: 'all');
        now = now.add(const Duration(minutes: 4, seconds: 59));
        await repository.getHome(tab: 'all');

        verify(() => remote.home('all')).called(1);
      },
    );

    test('getHome rappelle la source apres expiration du cache', () async {
      await repository.getHome(tab: 'all');
      now = now.add(const Duration(minutes: 5, seconds: 1));
      await repository.getHome(tab: 'all');

      verify(() => remote.home('all')).called(2);
    });

    test('forceRefresh ignore le cache meme valide', () async {
      await repository.getHome(tab: 'all');
      await repository.getHome(tab: 'all', forceRefresh: true);

      verify(() => remote.home('all')).called(2);
    });

    test(
      'des onglets differents ont des entrees de cache distinctes',
      () async {
        await repository.getHome(tab: 'all');
        await repository.getHome(tab: 'mens');

        verify(() => remote.home('all')).called(1);
        verify(() => remote.home('mens')).called(1);
      },
    );

    test('getCategories est cache', () async {
      await repository.getCategories();
      await repository.getCategories();

      verify(remote.categories).called(1);
    });

    test('getBrands est cache', () async {
      await repository.getBrands();
      await repository.getBrands();

      verify(remote.brands).called(1);
    });

    test('getProduct est cache par slug', () async {
      await repository.getProduct('p1');
      await repository.getProduct('p1');
      await repository.getProduct('p2');

      verify(() => remote.product('p1')).called(1);
      verify(() => remote.product('p2')).called(1);
    });

    test('clearCache force un nouvel appel', () async {
      await repository.getHome(tab: 'all');
      repository.clearCache();
      await repository.getHome(tab: 'all');

      verify(() => remote.home('all')).called(2);
    });
  });

  group('getFilters : cle de cache par categorie / recherche', () {
    test('des categories differentes ont des caches distincts', () async {
      await repository.getFilters(category: 'mens');
      await repository.getFilters(category: 'womens');
      await repository.getFilters(category: 'mens');

      verify(() => remote.filters({'category': 'mens'})).called(1);
      verify(() => remote.filters({'category': 'womens'})).called(1);
    });

    test('des recherches differentes ont des caches distincts', () async {
      await repository.getFilters(q: 'polo');
      await repository.getFilters(q: 'jean');

      verify(() => remote.filters({'q': 'polo'})).called(1);
      verify(() => remote.filters({'q': 'jean'})).called(1);
    });

    test('q vide ou blanc -> aucun parametre q envoye', () async {
      await repository.getFilters(q: '   ');

      verify(() => remote.filters({})).called(1);
    });
  });

  group('listes et recherche : jamais cachees', () {
    test('getProducts rappelle toujours la source', () async {
      when(
        () => remote.products(
          any(),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const PageResult(items: [], page: 1, limit: 20, total: 0),
      );

      await repository.getProducts(const ProductQuery());
      await repository.getProducts(const ProductQuery());

      verify(
        () => remote.products(
          any(),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).called(2);
    });

    test('search rappelle toujours la source et trim le terme', () async {
      when(() => remote.search('polo')).thenAnswer(
        (_) async => SearchSuggestionsModel.fromJson(const {
          'products': [],
          'categories': [],
        }),
      );

      await repository.search(' polo ');
      await repository.search(' polo ');

      verify(() => remote.search('polo')).called(2);
    });

    test('search avec un terme vide ne contacte pas la source', () async {
      final result = await repository.search('   ');

      expect(result.isEmpty, isTrue);
      verifyNever(() => remote.search(any()));
    });
  });
}
