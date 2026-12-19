import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/cart/data/cart_repository_impl.dart';
import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:ecomm/features/cart/domain/cart_repository.dart';
import 'package:ecomm/features/cart/presentation/providers/cart_provider.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../cart_fixtures.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late MockCartRepository repo;

  ProviderContainer build(AuthStatus status) {
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWithValue(status),
        cartRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    repo = MockCartRepository();
    registerFallbackValue(line('fallback'));
  });

  group('build', () {
    test('unknown : panier vide sans appel', () async {
      final c = build(AuthStatus.unknown);
      expect(await c.read(cartProvider.future), Cart.empty);
      verifyZeroInteractions(repo);
    });

    test('invité : fetch', () async {
      when(() => repo.fetch()).thenAnswer((_) async => cartOf([line('a')]));
      final c = build(AuthStatus.unauthenticated);
      expect((await c.read(cartProvider.future)).items, hasLength(1));
      verifyNever(() => repo.mergeGuestCart());
    });

    test('connecté : fusion du panier invité', () async {
      when(
        () => repo.mergeGuestCart(),
      ).thenAnswer((_) async => cartOf([line('a'), line('b')]));
      final c = build(AuthStatus.authenticated);
      expect((await c.read(cartProvider.future)).items, hasLength(2));
      verify(() => repo.mergeGuestCart()).called(1);
      verifyNever(() => repo.fetch());
    });

    test('erreur de chargement → AsyncError', () async {
      when(() => repo.fetch()).thenThrow(const NetworkFailure());
      final c = build(AuthStatus.unauthenticated);
      await expectLater(
        c.read(cartProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      expect(c.read(cartProvider).hasError, isTrue);
    });
  });

  group('écritures', () {
    Future<ProviderContainer> loaded(List<CartLine> lines) async {
      when(() => repo.fetch()).thenAnswer((_) async => cartOf(lines));
      final c = build(AuthStatus.unauthenticated);
      await c.read(cartProvider.future);
      return c;
    }

    test('setQuantity : optimiste puis remplacé par le serveur', () async {
      final a = line('a', quantity: 1);
      final c = await loaded([a]);
      final gate = Completer<Cart>();
      when(() => repo.updateQuantity(any(), 3)).thenAnswer((_) => gate.future);

      final f = c.read(cartProvider.notifier).setQuantity(a, 3);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(cartProvider).value!.items.single.quantity, 3);
      expect(c.read(cartProvider).value!.summary.subtotal, 3000);

      gate.complete(cartOf([line('a', quantity: 3, unitPrice: 900)]));
      await f;
      expect(c.read(cartProvider).value!.items.single.unitPrice, 900);
    });

    test('setQuantity : échec → rollback et Failure levée', () async {
      final a = line('a', quantity: 1);
      final c = await loaded([a]);
      when(() => repo.updateQuantity(any(), 4)).thenAnswer(
        (_) async => throw const BusinessFailure(
          'Stock insuffisant',
          code: 'INSUFFICIENT_STOCK',
        ),
      );
      await expectLater(
        c.read(cartProvider.notifier).setQuantity(a, 4),
        throwsA(isA<BusinessFailure>()),
      );
      expect(c.read(cartProvider).value!.items.single.quantity, 1);
      expect(c.read(cartProvider).value!.summary.subtotal, 1000);
    });

    test('setQuantity : quantité identique ou < 1 ignorée', () async {
      final a = line('a', quantity: 2);
      final c = await loaded([a]);
      await c.read(cartProvider.notifier).setQuantity(a, 2);
      await c.read(cartProvider.notifier).setQuantity(a, 0);
      verifyNever(() => repo.updateQuantity(any(), any()));
    });

    test('toggleSelected : rollback en cas d\'erreur', () async {
      final a = line('a');
      final c = await loaded([a]);
      when(
        () => repo.setSelected(any(), false),
      ).thenAnswer((_) async => throw const NetworkFailure());
      await expectLater(
        c.read(cartProvider.notifier).toggleSelected(a),
        throwsA(isA<NetworkFailure>()),
      );
      expect(c.read(cartProvider).value!.items.single.selected, isTrue);
      expect(c.read(cartProvider).value!.summary.canCheckout, isTrue);
    });

    test('toggleSelected : succès', () async {
      final a = line('a');
      final c = await loaded([a]);
      when(
        () => repo.setSelected(any(), false),
      ).thenAnswer((_) async => cartOf([line('a', selected: false)]));
      await c.read(cartProvider.notifier).toggleSelected(a);
      expect(c.read(cartProvider).value!.items.single.selected, isFalse);
      expect(c.read(cartProvider).value!.summary.canCheckout, isFalse);
    });

    test('toggleAll : décoche tout si tout coché, coche sinon', () async {
      final c = await loaded([line('a'), line('b', selected: false)]);
      when(
        () => repo.selectAll(true),
      ).thenAnswer((_) async => cartOf([line('a'), line('b')]));
      await c.read(cartProvider.notifier).toggleAll();
      verify(() => repo.selectAll(true)).called(1);
      expect(c.read(cartProvider).value!.allSelected, isTrue);

      when(() => repo.selectAll(false)).thenAnswer(
        (_) async =>
            cartOf([line('a', selected: false), line('b', selected: false)]),
      );
      await c.read(cartProvider.notifier).toggleAll();
      verify(() => repo.selectAll(false)).called(1);
      expect(c.read(cartProvider).value!.summary.selectedCount, 0);
    });

    test('toggleAll : rollback si échec', () async {
      final c = await loaded([line('a'), line('b')]);
      when(
        () => repo.selectAll(false),
      ).thenAnswer((_) async => throw const ServerFailure());
      await expectLater(
        c.read(cartProvider.notifier).toggleAll(),
        throwsA(isA<ServerFailure>()),
      );
      expect(c.read(cartProvider).value!.allSelected, isTrue);
    });

    test('toggleAll sur panier vide : aucun appel', () async {
      final c = await loaded([]);
      await c.read(cartProvider.notifier).toggleAll();
      verifyNever(() => repo.selectAll(any()));
    });

    test('remove : ligne retirée tout de suite, rollback si échec', () async {
      final a = line('a'), b = line('b');
      final c = await loaded([a, b]);
      final gate = Completer<Cart>();
      when(() => repo.remove(any())).thenAnswer((_) => gate.future);
      final f = c.read(cartProvider.notifier).remove(a);
      final expectation = expectLater(f, throwsA(isA<NetworkFailure>()));
      await Future<void>.delayed(Duration.zero);
      expect(c.read(cartProvider).value!.items.map((l) => l.productId), ['b']);
      gate.completeError(const NetworkFailure());
      await expectation;
      expect(c.read(cartProvider).value!.items, hasLength(2));
    });

    test('clear : vide, rollback si échec', () async {
      final c = await loaded([line('a')]);
      when(
        () => repo.clear(),
      ).thenAnswer((_) async => throw const NetworkFailure());
      await expectLater(
        c.read(cartProvider.notifier).clear(),
        throwsA(isA<NetworkFailure>()),
      );
      expect(c.read(cartProvider).value!.items, hasLength(1));

      when(() => repo.clear()).thenAnswer((_) async => Cart.empty);
      await c.read(cartProvider.notifier).clear();
      expect(c.read(cartProvider).value!.isEmpty, isTrue);
    });

    test(
      'add : retourne la ligne ajoutée (sans variante : par produit)',
      () async {
        final c = await loaded([]);
        when(
          () => repo.add(productId: 'a', variantId: null, quantity: 2),
        ).thenAnswer(
          (_) async => cartOf([line('a', variantId: 7, quantity: 2)]),
        );
        final added = await c
            .read(cartProvider.notifier)
            .add(productId: 'a', quantity: 2);
        expect(added?.variantId, 7);
        expect(c.read(cartProvider).value!.items, hasLength(1));
      },
    );

    test('add : avec variante retourne la ligne exacte', () async {
      final c = await loaded([]);
      when(
        () => repo.add(productId: 'a', variantId: 2, quantity: 1),
      ).thenAnswer(
        (_) async => cartOf([line('a', variantId: 1), line('a', variantId: 2)]),
      );
      final added = await c
          .read(cartProvider.notifier)
          .add(productId: 'a', variantId: 2);
      expect(added?.variantId, 2);
    });

    test(
      'add sur ligne existante : optimiste puis rollback si refus',
      () async {
        final a = line('a', quantity: 2);
        final c = await loaded([a]);
        final gate = Completer<Cart>();
        when(
          () => repo.add(productId: 'a', variantId: null, quantity: 1),
        ).thenAnswer((_) => gate.future);
        final f = c.read(cartProvider.notifier).add(productId: 'a');
        final expectation = expectLater(f, throwsA(isA<BusinessFailure>()));
        await Future<void>.delayed(Duration.zero);
        expect(c.read(cartProvider).value!.items.single.quantity, 3);
        gate.completeError(
          const BusinessFailure('max', code: 'MAX_QUANTITY_EXCEEDED'),
        );
        await expectation;
        expect(c.read(cartProvider).value!.items.single.quantity, 2);
      },
    );

    test('opérations sérialisées dans l\'ordre des gestes', () async {
      final a = line('a', quantity: 1);
      final c = await loaded([a]);
      final first = Completer<Cart>();
      final order = <String>[];
      when(() => repo.updateQuantity(any(), 2)).thenAnswer((_) {
        order.add('qty2:start');
        return first.future;
      });
      when(() => repo.updateQuantity(any(), 3)).thenAnswer((_) async {
        order.add('qty3:start');
        return cartOf([line('a', quantity: 3)]);
      });
      final n = c.read(cartProvider.notifier);
      final f1 = n.setQuantity(a, 2);
      final f2 = n.setQuantity(a, 3);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(order, ['qty2:start']); // la 2e attend la fin de la 1re
      first.complete(cartOf([line('a', quantity: 2)]));
      await Future.wait([f1, f2]);
      expect(order, ['qty2:start', 'qty3:start']);
      expect(c.read(cartProvider).value!.items.single.quantity, 3);
    });

    test('un échec n\'empêche pas l\'opération suivante', () async {
      final a = line('a', quantity: 1);
      final c = await loaded([a]);
      when(
        () => repo.updateQuantity(any(), 2),
      ).thenAnswer((_) async => throw const NetworkFailure());
      when(
        () => repo.updateQuantity(any(), 3),
      ).thenAnswer((_) async => cartOf([line('a', quantity: 3)]));
      final n = c.read(cartProvider.notifier);
      final f1 = n.setQuantity(a, 2);
      final e1 = expectLater(f1, throwsA(isA<NetworkFailure>()));
      final f2 = n.setQuantity(a, 3);
      await e1;
      await f2;
      expect(c.read(cartProvider).value!.items.single.quantity, 3);
    });

    test('refresh recharge depuis le dépôt', () async {
      final c = await loaded([line('a')]);
      when(() => repo.fetch()).thenAnswer((_) async => cartOf([]));
      await c.read(cartProvider.notifier).refresh();
      expect(c.read(cartProvider).value!.isEmpty, isTrue);
    });
  });

  group('providers dérivés', () {
    test('cartCountProvider : 0 avant chargement puis nb de lignes', () async {
      when(
        () => repo.fetch(),
      ).thenAnswer((_) async => cartOf([line('a', quantity: 4), line('b')]));
      final c = build(AuthStatus.unauthenticated);
      expect(c.read(cartCountProvider), 0);
      await c.read(cartProvider.future);
      expect(c.read(cartCountProvider), 2);
    });

    test('cartProductIdsProvider : chaîne triée, dédupliquée', () async {
      when(() => repo.fetch()).thenAnswer(
        (_) async => cartOf([
          line('b'),
          line('a', variantId: 1),
          line('a', variantId: 2),
        ]),
      );
      final c = build(AuthStatus.unauthenticated);
      await c.read(cartProvider.future);
      expect(c.read(cartProductIdsProvider), 'a,b');
    });

    test(
      'cartProductIdsProvider stable quand seule la quantité change',
      () async {
        when(() => repo.fetch()).thenAnswer((_) async => cartOf([line('a')]));
        final c = build(AuthStatus.unauthenticated);
        await c.read(cartProvider.future);
        var notifications = 0;
        c.listen(cartProductIdsProvider, (_, _) => notifications++);
        when(
          () => repo.updateQuantity(any(), 2),
        ).thenAnswer((_) async => cartOf([line('a', quantity: 2)]));
        await c.read(cartProvider.notifier).setQuantity(line('a'), 2);
        expect(notifications, 0);
      },
    );

    test(
      'cartRecommendationsProvider : appelle le dépôt avec les ids',
      () async {
        when(
          () => repo.fetch(),
        ).thenAnswer((_) async => cartOf([line('b'), line('a')]));
        when(() => repo.recommendations(['a', 'b'])).thenAnswer(
          (_) async => [Product(id: 'r', slug: 'r', name: 'R', price: 1)],
        );
        final c = build(AuthStatus.unauthenticated);
        await c.read(cartProvider.future);
        final products = await c.read(cartRecommendationsProvider.future);
        expect(products.single.id, 'r');
      },
    );

    test(
      'cartRecommendationsProvider : panier vide et erreur mappée',
      () async {
        when(() => repo.fetch()).thenAnswer((_) async => Cart.empty);
        when(
          () => repo.recommendations(const []),
        ).thenAnswer((_) async => throw const NetworkFailure());
        final c = build(AuthStatus.unauthenticated);
        await c.read(cartProvider.future);
        await expectLater(
          c.read(cartRecommendationsProvider.future),
          throwsA(isA<NetworkFailure>()),
        );
      },
    );
  });
}
