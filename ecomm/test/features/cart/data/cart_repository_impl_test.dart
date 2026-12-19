import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/cart/data/cart_local_storage.dart';
import 'package:ecomm/features/cart/data/cart_repository_impl.dart';
import 'package:ecomm/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cart_fixtures.dart';

class MockRemote extends Mock implements CartRemoteDataSource {}

void main() {
  late MockRemote remote;
  late CartLocalStorage local;

  setUpAll(() {
    registerFallbackValue(<GuestCartEntry>[]);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    local = CartLocalStorage(await SharedPreferences.getInstance());
    remote = MockRemote();
  });

  group('RemoteCartRepository', () {
    late RemoteCartRepository repo;
    setUp(() => repo = RemoteCartRepository(remote, local));

    test('délègue quantité / sélection par id de ligne', () async {
      final l = line('a', id: 'L1');
      when(
        () => remote.updateItem('L1', quantity: 3),
      ).thenAnswer((_) async => cartOf([l]));
      when(
        () => remote.updateItem('L1', selected: false),
      ).thenAnswer((_) async => cartOf([l]));
      await repo.updateQuantity(l, 3);
      await repo.setSelected(l, false);
      verify(() => remote.updateItem('L1', quantity: 3)).called(1);
      verify(() => remote.updateItem('L1', selected: false)).called(1);
    });

    test('remove / selectAll / add délèguent', () async {
      final l = line('a', id: 'L1');
      when(() => remote.removeItem('L1')).thenAnswer((_) async => Cart.empty);
      when(() => remote.selectAll(true)).thenAnswer((_) async => cartOf([l]));
      when(
        () => remote.add(
          productId: 'a',
          variantId: any(named: 'variantId'),
          quantity: 2,
        ),
      ).thenAnswer((_) async => cartOf([l]));
      expect((await repo.remove(l)).isEmpty, isTrue);
      expect((await repo.selectAll(true)).items, hasLength(1));
      await repo.add(productId: 'a', quantity: 2);
      verify(
        () => remote.add(productId: 'a', variantId: null, quantity: 2),
      ).called(1);
    });

    test('clear renvoie un panier vide', () async {
      when(() => remote.clear()).thenAnswer((_) async {});
      expect(await repo.clear(), Cart.empty);
    });

    test(
      'mergeGuestCart sans panier local : simple fetch, pas de merge',
      () async {
        when(() => remote.fetch()).thenAnswer((_) async => cartOf([line('a')]));
        final cart = await repo.mergeGuestCart();
        expect(cart.items, hasLength(1));
        verifyNever(() => remote.merge(any()));
      },
    );

    test('mergeGuestCart fusionne puis vide le local', () async {
      await local.write(const [GuestCartEntry(productId: 'g', quantity: 2)]);
      when(
        () => remote.merge(any()),
      ).thenAnswer((_) async => cartOf([line('g', quantity: 2)]));
      final cart = await repo.mergeGuestCart();
      expect(cart.items.single.productId, 'g');
      expect(local.read(), isEmpty);
      final sent =
          verify(() => remote.merge(captureAny())).captured.single
              as List<GuestCartEntry>;
      expect(sent.single.productId, 'g');
    });

    test('échec de fusion : le panier local est conservé', () async {
      await local.write(const [GuestCartEntry(productId: 'g', quantity: 2)]);
      when(() => remote.merge(any())).thenThrow(const NetworkFailure());
      await expectLater(repo.mergeGuestCart(), throwsA(isA<NetworkFailure>()));
      expect(local.read(), hasLength(1));
    });
  });

  group('GuestCartRepository', () {
    late GuestCartRepository repo;

    /// Simule le serveur : une ligne par entrée, bornes selon [limits].
    void stubPreview({
      Map<String, int> max = const {},
      Map<String, CartLineStatus> status = const {},
      Set<String> unknown = const {},
      Map<String, int?> stock = const {},
    }) {
      when(() => remote.preview(any())).thenAnswer((inv) async {
        final entries = inv.positionalArguments.first as List<GuestCartEntry>;
        return cartOf([
          for (final e in entries)
            if (!unknown.contains(e.productId))
              line(
                e.productId,
                id: null,
                // le serveur résout la variante par défaut (7)
                variantId: e.variantId ?? 7,
                quantity: e.quantity,
                selected: e.selected,
                maxQuantity: max[e.productId] ?? 5,
                availableStock: stock.containsKey(e.productId)
                    ? stock[e.productId]
                    : 5,
                status: status[e.productId] ?? CartLineStatus.available,
              ),
        ]);
      });
    }

    setUp(() => repo = GuestCartRepository(remote, local));

    test('fetch : preview des lignes locales', () async {
      await local.write(const [GuestCartEntry(productId: 'a', quantity: 2)]);
      stubPreview();
      final cart = await repo.fetch();
      expect(cart.items.single.quantity, 2);
    });

    test('fetch : mémorise la variante par défaut résolue', () async {
      await local.write(const [GuestCartEntry(productId: 'a', quantity: 2)]);
      stubPreview();
      await repo.fetch();
      expect(local.read().single.variantId, 7);
    });

    test('fetch : purge les produits disparus du stockage', () async {
      await local.write(const [
        GuestCartEntry(productId: 'a', quantity: 1),
        GuestCartEntry(productId: 'gone', quantity: 1),
      ]);
      stubPreview(unknown: {'gone'});
      final cart = await repo.fetch();
      expect(cart.items.map((l) => l.productId), ['a']);
      expect(local.read().map((e) => e.productId), ['a']);
    });

    test('add : nouvelle ligne en tête', () async {
      await local.write(const [
        GuestCartEntry(productId: 'a', variantId: 7, quantity: 1),
      ]);
      stubPreview();
      await repo.add(productId: 'b', quantity: 2);
      expect(local.read().map((e) => e.productId), ['b', 'a']);
      expect(local.read().first.quantity, 2);
    });

    test(
      'add : cumule avec la ligne existante (même variante résolue)',
      () async {
        await local.write(const [
          GuestCartEntry(productId: 'a', variantId: 7, quantity: 2),
        ]);
        stubPreview();
        await repo.add(productId: 'a', quantity: 2);
        expect(local.read(), hasLength(1));
        expect(local.read().single.quantity, 4);
      },
    );

    test('add : produit inconnu → NotFoundFailure', () async {
      stubPreview(unknown: {'x'});
      await expectLater(
        repo.add(productId: 'x'),
        throwsA(isA<NotFoundFailure>()),
      );
      expect(local.read(), isEmpty);
    });

    test('add : maximum par article dépassé → MAX_QUANTITY_EXCEEDED', () async {
      await local.write(const [
        GuestCartEntry(productId: 'a', variantId: 7, quantity: 4),
      ]);
      stubPreview(max: {'a': 5}, stock: {'a': 50});
      await expectLater(
        repo.add(productId: 'a', quantity: 2),
        throwsA(
          isA<BusinessFailure>().having(
            (f) => f.code,
            'code',
            'MAX_QUANTITY_EXCEEDED',
          ),
        ),
      );
      expect(local.read().single.quantity, 4);
    });

    test('add : stock insuffisant → INSUFFICIENT_STOCK', () async {
      await local.write(const [
        GuestCartEntry(productId: 'a', variantId: 7, quantity: 2),
      ]);
      stubPreview(max: {'a': 3}, stock: {'a': 3});
      await expectLater(
        repo.add(productId: 'a', quantity: 2),
        throwsA(
          isA<BusinessFailure>().having(
            (f) => f.code,
            'code',
            'INSUFFICIENT_STOCK',
          ),
        ),
      );
    });

    test('add : rupture / indisponible → codes dédiés', () async {
      stubPreview(
        status: {
          'oos': CartLineStatus.outOfStock,
          'off': CartLineStatus.unavailable,
        },
      );
      await expectLater(
        repo.add(productId: 'oos'),
        throwsA(
          isA<BusinessFailure>().having((f) => f.code, 'code', 'OUT_OF_STOCK'),
        ),
      );
      await expectLater(
        repo.add(productId: 'off'),
        throwsA(
          isA<BusinessFailure>().having(
            (f) => f.code,
            'code',
            'PRODUCT_UNAVAILABLE',
          ),
        ),
      );
    });

    test(
      'updateQuantity : diminuer toujours permis, augmenter contrôlé',
      () async {
        await local.write(const [
          GuestCartEntry(productId: 'a', variantId: 7, quantity: 8),
        ]);
        stubPreview(max: {'a': 5});
        final l = line('a', variantId: 7, quantity: 8, maxQuantity: 5);
        await repo.updateQuantity(l, 6);
        expect(local.read().single.quantity, 6);
        await expectLater(
          repo.updateQuantity(
            line('a', variantId: 7, quantity: 6, maxQuantity: 5),
            7,
          ),
          throwsA(isA<BusinessFailure>()),
        );
        expect(local.read().single.quantity, 6);
      },
    );

    test('setSelected, selectAll, remove', () async {
      await local.write(const [
        GuestCartEntry(productId: 'a', variantId: 7, quantity: 1),
        GuestCartEntry(productId: 'b', variantId: 7, quantity: 1),
      ]);
      stubPreview();
      await repo.setSelected(line('a', variantId: 7), false);
      expect(local.read().map((e) => e.selected), [false, true]);
      await repo.selectAll(false);
      expect(local.read().every((e) => !e.selected), isTrue);
      await repo.remove(line('a', variantId: 7));
      expect(local.read().map((e) => e.productId), ['b']);
    });

    test('clear vide le local sans appel réseau', () async {
      await local.write(const [GuestCartEntry(productId: 'a', quantity: 1)]);
      expect(await repo.clear(), Cart.empty);
      expect(local.read(), isEmpty);
      verifyZeroInteractions(remote);
    });

    test('mergeGuestCart côté invité = fetch', () async {
      stubPreview();
      final cart = await repo.mergeGuestCart();
      expect(cart.isEmpty, isTrue);
    });
  });
}
