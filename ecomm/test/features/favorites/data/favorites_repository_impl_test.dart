import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:ecomm/features/favorites/data/favorites_local_storage.dart';
import 'package:ecomm/features/favorites/data/favorites_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockRemote extends Mock implements FavoritesRemoteDataSource {}

Product product(String id) =>
    Product(id: id, slug: 'slug-$id', name: 'Produit $id', price: 10);

void main() {
  late MockRemote remote;
  late FavoritesLocalStorage local;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    local = FavoritesLocalStorage(await SharedPreferences.getInstance());
    remote = MockRemote();
  });

  group('GuestFavoritesRepository', () {
    late GuestFavoritesRepository repository;

    setUp(() => repository = GuestFavoritesRepository(remote, local));

    test('favoriteIds lit le stockage local', () async {
      await local.add('a');
      await local.add('b');

      expect(await repository.favoriteIds(), {'a', 'b'});
    });

    test('add / remove ecrivent en local sans appel reseau', () async {
      await repository.add('a');
      await repository.add('b');
      await repository.remove('a');

      expect(local.read(), ['b']);
      verifyZeroInteractions(remote);
    });

    test('favorites pagine localement et renvoie le total', () async {
      for (final id in ['c', 'b', 'a']) {
        await local.add(id); // ordre final : a, b, c
      }
      when(() => remote.productsByIds(['c'])).thenAnswer(
        (_) async => [product('c')],
      );

      final page = await repository.favorites(page: 2, limit: 2);

      expect(page.items.map((p) => p.id), ['c']);
      expect((page.page, page.limit, page.total), (2, 2, 3));
      expect(page.hasMore, isFalse);
    });

    test('conserve l ordre local meme si l API le change', () async {
      for (final id in ['c', 'b', 'a']) {
        await local.add(id);
      }
      when(() => remote.productsByIds(['a', 'b', 'c'])).thenAnswer(
        (_) async => [product('c'), product('a'), product('b')],
      );

      final page = await repository.favorites();

      expect(page.items.map((p) => p.id), ['a', 'b', 'c']);
    });

    test('ignore les produits absents de la reponse (depublies)', () async {
      await local.add('b');
      await local.add('a');
      when(
        () => remote.productsByIds(['a', 'b']),
      ).thenAnswer((_) async => [product('b')]);

      final page = await repository.favorites();

      expect(page.items.map((p) => p.id), ['b']);
      expect(page.total, 2);
    });

    test('mergeGuestFavorites renvoie les ids locaux', () async {
      await local.add('a');

      expect(await repository.mergeGuestFavorites(), {'a'});
    });
  });

  group('RemoteFavoritesRepository', () {
    late RemoteFavoritesRepository repository;

    setUp(() => repository = RemoteFavoritesRepository(remote, local));

    test('delegue ids / list / add / remove au datasource', () async {
      when(() => remote.ids()).thenAnswer((_) async => {'a'});
      when(
        () => remote.list(page: 3, limit: 10),
      ).thenAnswer(
        (_) async =>
            PageResult(items: [product('a')], page: 3, limit: 10, total: 21),
      );
      when(() => remote.add('a')).thenAnswer((_) async {});
      when(() => remote.remove('a')).thenAnswer((_) async {});

      expect(await repository.favoriteIds(), {'a'});
      expect((await repository.favorites(page: 3, limit: 10)).total, 21);
      await repository.add('a');
      await repository.remove('a');

      verify(() => remote.add('a')).called(1);
      verify(() => remote.remove('a')).called(1);
    });

    test('mergeGuestFavorites sans ids locaux appelle ids()', () async {
      when(() => remote.ids()).thenAnswer((_) async => {'x'});

      expect(await repository.mergeGuestFavorites(), {'x'});

      verify(() => remote.ids()).called(1);
      verifyNever(() => remote.merge(any()));
    });

    test('mergeGuestFavorites avec ids : merge puis clear local', () async {
      await local.add('a');
      await local.add('b'); // b, a
      when(
        () => remote.merge(['b', 'a']),
      ).thenAnswer((_) async => {'a', 'b', 'z'});

      final merged = await repository.mergeGuestFavorites();

      expect(merged, {'a', 'b', 'z'});
      expect(local.read(), isEmpty);
      verifyNever(() => remote.ids());
    });

    test('si merge echoue, le stockage local est conserve', () async {
      await local.add('a');
      when(() => remote.merge(any())).thenThrow(Exception('boom'));

      await expectLater(repository.mergeGuestFavorites(), throwsException);

      expect(local.read(), ['a']);
    });
  });
}
