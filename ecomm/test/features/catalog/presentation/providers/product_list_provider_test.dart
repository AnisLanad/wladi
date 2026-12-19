import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/catalog/data/catalog_repository_impl.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/domain/catalog_repository.dart';
import 'package:ecomm/features/catalog/domain/product_query.dart';
import 'package:ecomm/features/catalog/presentation/providers/product_list_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late MockCatalogRepository repository;
  late ProviderContainer container;

  const query = ProductQuery();

  Product product(int i) =>
      Product(id: 'p$i', slug: 'p$i', name: 'Produit $i', price: 10);

  PageResult<Product> page({
    required List<Product> items,
    required int page,
    required int total,
    int limit = 20,
  }) => PageResult(items: items, page: page, limit: limit, total: total);

  setUp(() {
    repository = MockCatalogRepository();
    container = ProviderContainer(
      overrides: [catalogRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  Future<ProductListState> load() =>
      container.read(productListProvider(query).future);

  test('build charge la premiere page et expose hasMore', () async {
    when(() => repository.getProducts(query, page: 1, limit: 20)).thenAnswer(
      (_) async => page(
        items: [for (var i = 1; i <= 20; i++) product(i)],
        page: 1,
        total: 45,
      ),
    );

    final state = await load();

    expect(state.items, hasLength(20));
    expect(state.hasMore, isTrue);
    expect(state.page, 1);
    expect(state.total, 45);
  });

  test('hasMore est faux quand page * limit >= total', () async {
    when(() => repository.getProducts(query, page: 1, limit: 20)).thenAnswer(
      (_) async => page(
        items: [for (var i = 1; i <= 10; i++) product(i)],
        page: 1,
        total: 10,
      ),
    );

    final state = await load();

    expect(state.hasMore, isFalse);
  });

  group('loadMore', () {
    test('concatene la page suivante et deduplique les ids connus', () async {
      when(() => repository.getProducts(query, page: 1, limit: 20)).thenAnswer(
        (_) async => page(items: [product(1), product(2)], page: 1, total: 100),
      );
      when(() => repository.getProducts(query, page: 2, limit: 20)).thenAnswer(
        // Le produit 2 est renvoyé une seconde fois par l'API (chevauchement).
        (_) async => page(items: [product(2), product(3)], page: 2, total: 100),
      );
      await load();

      await container.read(productListProvider(query).notifier).loadMore();

      final state = container.read(productListProvider(query)).valueOrNull!;
      expect(state.items.map((p) => p.id), ['p1', 'p2', 'p3']);
      expect(state.page, 2);
      expect(state.hasMore, isTrue);
    });

    test(
      'deux appels concurrents ne declenchent qu\'un seul chargement',
      () async {
        when(
          () => repository.getProducts(query, page: 1, limit: 20),
        ).thenAnswer(
          (_) async => page(items: [product(1)], page: 1, total: 100),
        );
        var calls = 0;
        when(
          () => repository.getProducts(query, page: 2, limit: 20),
        ).thenAnswer((_) async {
          calls++;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return page(items: [product(2)], page: 2, total: 100);
        });
        await load();

        final notifier = container.read(productListProvider(query).notifier);
        final first = notifier.loadMore();
        final second = notifier.loadMore();
        await Future.wait([first, second]);

        expect(calls, 1);
      },
    );

    test('sans hasMore, loadMore ne fait rien', () async {
      when(
        () => repository.getProducts(query, page: 1, limit: 20),
      ).thenAnswer((_) async => page(items: [product(1)], page: 1, total: 1));
      await load();

      await container.read(productListProvider(query).notifier).loadMore();

      verifyNever(() => repository.getProducts(query, page: 2, limit: 20));
    });

    test(
      'echec de la page suivante : erreur inline, liste conservee, retry possible',
      () async {
        when(
          () => repository.getProducts(query, page: 1, limit: 20),
        ).thenAnswer(
          (_) async => page(items: [product(1)], page: 1, total: 100),
        );
        when(
          () => repository.getProducts(query, page: 2, limit: 20),
        ).thenThrow(const NetworkFailure());
        await load();

        final notifier = container.read(productListProvider(query).notifier);
        await notifier.loadMore();

        var state = container.read(productListProvider(query)).valueOrNull!;
        expect(state.items, hasLength(1));
        expect(state.loadMoreError, isA<NetworkFailure>());
        expect(state.isLoadingMore, isFalse);

        // Retry : la seconde tentative réussit et efface l'erreur.
        when(
          () => repository.getProducts(query, page: 2, limit: 20),
        ).thenAnswer(
          (_) async => page(items: [product(2)], page: 2, total: 100),
        );
        await notifier.loadMore();

        state = container.read(productListProvider(query)).valueOrNull!;
        expect(state.items, hasLength(2));
        expect(state.loadMoreError, isNull);
      },
    );
  });

  group('refresh', () {
    test('recharge depuis la premiere page', () async {
      when(
        () => repository.getProducts(query, page: 1, limit: 20),
      ).thenAnswer((_) async => page(items: [product(1)], page: 1, total: 1));
      await load();

      when(
        () => repository.getProducts(query, page: 1, limit: 20),
      ).thenAnswer((_) async => page(items: [product(9)], page: 1, total: 1));
      await container.read(productListProvider(query).notifier).refresh();

      final state = container.read(productListProvider(query)).valueOrNull!;
      expect(state.items.single.id, 'p9');
    });

    test('propage l\'echec via AsyncError sans exception non geree', () async {
      when(
        () => repository.getProducts(query, page: 1, limit: 20),
      ).thenAnswer((_) async => page(items: [product(1)], page: 1, total: 1));
      await load();

      when(
        () => repository.getProducts(query, page: 1, limit: 20),
      ).thenThrow(const NetworkFailure());
      await container.read(productListProvider(query).notifier).refresh();

      final async = container.read(productListProvider(query));
      expect(async.hasError, isTrue);
      expect(async.error, isA<NetworkFailure>());
    });
  });
}
