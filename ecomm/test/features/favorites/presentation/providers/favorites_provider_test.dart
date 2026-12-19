import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/favorites/data/favorites_repository_impl.dart';
import 'package:ecomm/features/favorites/domain/favorites_repository.dart';
import 'package:ecomm/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFavoritesRepository extends Mock implements FavoritesRepository {}

Product product(int i) =>
    Product(id: 'p$i', slug: 'p$i', name: 'Produit $i', price: 10);

PageResult<Product> page(
  List<Product> items, {
  int page = 1,
  int total = 0,
  int limit = 20,
}) => PageResult(items: items, page: page, limit: limit, total: total);

void main() {
  late MockFavoritesRepository repository;

  ProviderContainer build(AuthStatus status) {
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWithValue(status),
        favoritesRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() => repository = MockFavoritesRepository());

  group('FavoritesNotifier', () {
    test('etat initial vide si AuthStatus.unknown, sans appel', () async {
      final container = build(AuthStatus.unknown);

      expect(await container.read(favoritesProvider.future), isEmpty);
      verifyZeroInteractions(repository);
    });

    test('invite : ids locaux, sans fusion', () async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'a'});
      final container = build(AuthStatus.unauthenticated);

      expect(await container.read(favoritesProvider.future), {'a'});
      verifyNever(() => repository.mergeGuestFavorites());
    });

    test('connecte : fusionne les favoris invite', () async {
      when(
        () => repository.mergeGuestFavorites(),
      ).thenAnswer((_) async => {'a', 'b'});
      final container = build(AuthStatus.authenticated);

      expect(await container.read(favoritesProvider.future), {'a', 'b'});
      verify(() => repository.mergeGuestFavorites()).called(1);
    });

    test('erreur de chargement exposee en AsyncError', () async {
      when(() => repository.favoriteIds()).thenThrow(const NetworkFailure());
      final container = build(AuthStatus.unauthenticated);

      await expectLater(
        container.read(favoritesProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      expect(container.read(favoritesProvider).hasError, isTrue);
    });

    test('toggle ajout : optimiste puis confirme', () async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'a'});
      final add = Completer<void>();
      when(() => repository.add('b')).thenAnswer((_) => add.future);
      final container = build(AuthStatus.unauthenticated);
      await container.read(favoritesProvider.future);

      final future = container.read(favoritesProvider.notifier).toggle('b');
      // Mise a jour optimiste avant la reponse du repository.
      expect(container.read(favoritesProvider).value, {'a', 'b'});
      add.complete();

      expect(await future, isTrue);
      expect(container.read(favoritesProvider).value, {'a', 'b'});
      verify(() => repository.add('b')).called(1);
    });

    test('toggle retrait : optimiste puis confirme', () async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'a', 'b'});
      when(() => repository.remove('a')).thenAnswer((_) async {});
      final container = build(AuthStatus.unauthenticated);
      await container.read(favoritesProvider.future);

      final result = await container
          .read(favoritesProvider.notifier)
          .toggle('a');

      expect(result, isFalse);
      expect(container.read(favoritesProvider).value, {'b'});
      verify(() => repository.remove('a')).called(1);
    });

    test('toggle en erreur : rollback + Failure', () async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'a'});
      when(() => repository.add('b')).thenThrow(const NetworkFailure());
      final container = build(AuthStatus.unauthenticated);
      await container.read(favoritesProvider.future);

      await expectLater(
        container.read(favoritesProvider.notifier).toggle('b'),
        throwsA(isA<NetworkFailure>()),
      );

      expect(container.read(favoritesProvider).value, {'a'});
    });

    test('toggle retrait en erreur : rollback, erreur mappee', () async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'a'});
      when(() => repository.remove('a')).thenThrow(Exception('boom'));
      final container = build(AuthStatus.unauthenticated);
      await container.read(favoritesProvider.future);

      await expectLater(
        container.read(favoritesProvider.notifier).toggle('a'),
        throwsA(isA<UnknownFailure>()),
      );

      expect(container.read(favoritesProvider).value, {'a'});
    });

    test(
      'favoriteIdsProvider : null tant que non charge, puis le set',
      () async {
        final completer = Completer<Set<String>>();
        when(
          () => repository.favoriteIds(),
        ).thenAnswer((_) => completer.future);
        final container = build(AuthStatus.unauthenticated);
        container.listen(favoritesProvider, (_, _) {});

        expect(container.read(favoriteIdsProvider), isNull);

        completer.complete({'a'});
        await container.read(favoritesProvider.future);

        expect(container.read(favoriteIdsProvider), {'a'});
      },
    );
  });

  group('FavoritesListNotifier', () {
    test('build charge la premiere page (limit 20)', () async {
      when(
        () => repository.favorites(limit: 20),
      ).thenAnswer((_) async => page([product(1), product(2)], total: 45));
      final container = build(AuthStatus.unauthenticated);

      final state = await container.read(favoritesListProvider.future);

      expect(state.items.map((p) => p.id), ['p1', 'p2']);
      expect(state.total, 45);
      expect(state.hasMore, isTrue);
      expect(state.loadMoreError, isNull);
    });

    test('loadMore ajoute la page suivante en dedoublonnant', () async {
      when(
        () => repository.favorites(limit: 20),
      ).thenAnswer((_) async => page([product(1), product(2)], total: 25));
      when(() => repository.favorites(page: 2, limit: 20)).thenAnswer(
        (_) async => page([product(2), product(3)], page: 2, total: 25),
      );
      final container = build(AuthStatus.unauthenticated);
      await container.read(favoritesListProvider.future);

      await container.read(favoritesListProvider.notifier).loadMore();

      final state = container.read(favoritesListProvider).value!;
      expect(state.items.map((p) => p.id), ['p1', 'p2', 'p3']);
      expect(state.page, 2);
      expect(state.isLoadingMore, isFalse);
      expect(state.hasMore, isFalse);
    });

    test('loadMore ne fait rien quand hasMore est faux', () async {
      when(
        () => repository.favorites(limit: 20),
      ).thenAnswer((_) async => page([product(1)], total: 1));
      final container = build(AuthStatus.unauthenticated);
      await container.read(favoritesListProvider.future);

      await container.read(favoritesListProvider.notifier).loadMore();

      verifyNever(() => repository.favorites(page: 2, limit: 20));
    });

    test('hasMore devient faux si la page suivante est vide', () async {
      when(
        () => repository.favorites(limit: 20),
      ).thenAnswer((_) async => page([product(1)], total: 50));
      when(
        () => repository.favorites(page: 2, limit: 20),
      ).thenAnswer((_) async => page([], page: 2, total: 50));
      final container = build(AuthStatus.unauthenticated);
      await container.read(favoritesListProvider.future);

      await container.read(favoritesListProvider.notifier).loadMore();

      expect(container.read(favoritesListProvider).value!.hasMore, isFalse);
    });

    test('erreur de loadMore conservee dans l etat, items intacts', () async {
      when(
        () => repository.favorites(limit: 20),
      ).thenAnswer((_) async => page([product(1)], total: 50));
      when(
        () => repository.favorites(page: 2, limit: 20),
      ).thenThrow(const NetworkFailure());
      final container = build(AuthStatus.unauthenticated);
      await container.read(favoritesListProvider.future);

      await container.read(favoritesListProvider.notifier).loadMore();

      final state = container.read(favoritesListProvider).value!;
      expect(state.items, hasLength(1));
      expect(state.isLoadingMore, isFalse);
      expect(state.loadMoreError, isA<NetworkFailure>());
      expect(state.hasMore, isTrue);
    });

    test('erreur de la premiere page : AsyncError', () async {
      when(
        () => repository.favorites(limit: 20),
      ).thenThrow(const NetworkFailure());
      final container = build(AuthStatus.unauthenticated);

      await expectLater(
        container.read(favoritesListProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('toggle invalide la liste qui est rechargee', () async {
      var call = 0;
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'p1'});
      when(() => repository.remove('p1')).thenAnswer((_) async {});
      when(() => repository.favorites(limit: 20)).thenAnswer((_) async {
        call++;
        return call == 1 ? page([product(1)], total: 1) : page([], total: 0);
      });
      final container = build(AuthStatus.unauthenticated);
      container.listen(favoritesListProvider, (_, _) {});
      await container.read(favoritesListProvider.future);
      await container.read(favoritesProvider.future);

      await container.read(favoritesProvider.notifier).toggle('p1');
      final state = await container.read(favoritesListProvider.future);

      expect(state.items, isEmpty);
      expect(call, 2);
    });
  });
}
