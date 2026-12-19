import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/catalog/data/catalog_repository_impl.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/domain/catalog_repository.dart';
import 'package:ecomm/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late MockCatalogRepository repository;
  late ProviderContainer container;

  const allFeed = HomeFeed(
    newProducts: [Product(id: '1', slug: 'p1', name: 'P1', price: 10)],
  );
  const mensFeed = HomeFeed(
    newProducts: [Product(id: '2', slug: 'p2', name: 'P2', price: 20)],
  );

  setUp(() {
    repository = MockCatalogRepository();
    container = ProviderContainer(
      overrides: [catalogRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  group('HomeTabNotifier', () {
    test('demarre sur "all" et bascule vers le slug choisi', () {
      expect(container.read(homeTabProvider), HomeTabNotifier.all);

      container.read(homeTabProvider.notifier).select('mens');

      expect(container.read(homeTabProvider), 'mens');
    });
  });

  group('HomeFeedNotifier', () {
    test('build charge le flux du tab demande', () async {
      when(
        () => repository.getHome(tab: 'all'),
      ).thenAnswer((_) async => allFeed);

      final feed = await container.read(homeFeedProvider('all').future);

      expect(feed, allFeed);
    });

    test('chaque tab a son propre etat (family)', () async {
      when(
        () => repository.getHome(tab: 'all'),
      ).thenAnswer((_) async => allFeed);
      when(
        () => repository.getHome(tab: 'mens'),
      ).thenAnswer((_) async => mensFeed);

      final all = await container.read(homeFeedProvider('all').future);
      final mens = await container.read(homeFeedProvider('mens').future);

      expect(all, allFeed);
      expect(mens, mensFeed);
    });

    test(
      'refresh en succes remplace les donnees et force le rechargement',
      () async {
        when(
          () => repository.getHome(tab: 'all'),
        ).thenAnswer((_) async => allFeed);
        await container.read(homeFeedProvider('all').future);

        when(
          () => repository.getHome(tab: 'all', forceRefresh: true),
        ).thenAnswer((_) async => mensFeed);
        await container.read(homeFeedProvider('all').notifier).refresh();

        expect(container.read(homeFeedProvider('all')).valueOrNull, mensFeed);
        verify(
          () => repository.getHome(tab: 'all', forceRefresh: true),
        ).called(1);
      },
    );

    test(
      'refresh en echec conserve les donnees precedentes affichees',
      () async {
        when(
          () => repository.getHome(tab: 'all'),
        ).thenAnswer((_) async => allFeed);
        await container.read(homeFeedProvider('all').future);

        when(
          () => repository.getHome(tab: 'all', forceRefresh: true),
        ).thenThrow(const NetworkFailure());
        await container.read(homeFeedProvider('all').notifier).refresh();

        final state = container.read(homeFeedProvider('all'));
        expect(state.hasValue, isTrue);
        expect(state.valueOrNull, allFeed);
        expect(state.hasError, isFalse);
      },
    );

    test(
      'refresh en echec sans donnees precedentes expose l\'erreur',
      () async {
        when(
          () => repository.getHome(tab: 'all', forceRefresh: true),
        ).thenThrow(const NetworkFailure());
        // `build` échoue également : aucune donnée n'a jamais été chargée.
        when(
          () => repository.getHome(tab: 'all'),
        ).thenThrow(const NetworkFailure());

        final notifier = container.read(homeFeedProvider('all').notifier);
        // Laisse `build` échouer avant de rafraîchir.
        await container
            .read(homeFeedProvider('all').future)
            .catchError((_) => allFeed);
        await notifier.refresh();

        final state = container.read(homeFeedProvider('all'));
        expect(state.hasError, isTrue);
      },
    );
  });

  group('categoriesProvider / brandsProvider / productDetailProvider', () {
    test('categoriesProvider expose le catalogue du repository', () async {
      when(repository.getCategories).thenAnswer(
        (_) async => const CategoryCatalog(
          roots: [Category(id: 1, name: "Men's", slug: 'mens')],
        ),
      );

      final result = await container.read(categoriesProvider.future);

      expect(result.roots.single.slug, 'mens');
    });

    test('brandsProvider expose les marques du repository', () async {
      when(repository.getBrands).thenAnswer(
        (_) async => const [Brand(id: 1, name: 'Lacoste', slug: 'lacoste')],
      );

      final result = await container.read(brandsProvider.future);

      expect(result.single.name, 'Lacoste');
    });

    test('productFacetsProvider transmet categorie et recherche', () async {
      when(() => repository.getFilters(category: 'mens', q: 'polo')).thenAnswer(
        (_) async => const ProductFacets(minPrice: 10, maxPrice: 90),
      );

      final result = await container.read(
        productFacetsProvider((category: 'mens', q: 'polo')).future,
      );

      expect(result.minPrice, 10);
      expect(result.maxPrice, 90);
    });
  });
}
