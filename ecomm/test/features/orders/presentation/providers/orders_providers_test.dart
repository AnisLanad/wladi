import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/orders/data/orders_repository_impl.dart';
import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:ecomm/features/orders/presentation/providers/orders_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../orders_fixtures.dart';

void main() {
  late MockOrdersRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = MockOrdersRepository();
    container = ProviderContainer(
      overrides: [ordersRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
  });

  void stubOrders(
    OrdersTab tab,
    Future<OrderPage> Function() answer, {
    int? page,
  }) {
    when(
      () => repo.orders(
        tab: tab,
        page: page ?? any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => answer());
  }

  test('build : charge la première page de l\'onglet', () async {
    stubOrders(OrdersTab.inProgress, () async => pageOf(['a', 'b'], total: 2));
    final state = await container.read(
      ordersListProvider(OrdersTab.inProgress).future,
    );
    expect(state.items.map((o) => o.id), ['a', 'b']);
    expect(state.hasMore, isFalse);
    verify(() => repo.orders(tab: OrdersTab.inProgress, limit: 20)).called(1);
  });

  test('build : erreur exposée en AsyncError', () async {
    stubOrders(OrdersTab.completed, () async => throw const NetworkFailure());
    final provider = ordersListProvider(OrdersTab.completed);
    container.listen(provider, (_, _) {});
    await expectLater(
      container.read(provider.future),
      throwsA(isA<NetworkFailure>()),
    );
    expect(container.read(provider).hasError, isTrue);
  });

  test('un onglet vide donne une liste vide', () async {
    stubOrders(OrdersTab.cancelled, () async => pageOf([], total: 0));
    final state = await container.read(
      ordersListProvider(OrdersTab.cancelled).future,
    );
    expect(state.items, isEmpty);
    expect(state.hasMore, isFalse);
  });

  group('loadMore', () {
    final provider = ordersListProvider(OrdersTab.inProgress);

    test('ajoute la page suivante sans doublon', () async {
      when(
        () => repo.orders(tab: OrdersTab.inProgress, limit: 20),
      ).thenAnswer((_) async => pageOf(['a', 'b'], total: 4));
      when(
        () => repo.orders(tab: OrdersTab.inProgress, page: 2, limit: 20),
      ).thenAnswer((_) async => pageOf(['b', 'c'], page: 2, total: 4));
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      await container.read(provider.notifier).loadMore();
      final state = container.read(provider).requireValue;
      expect(state.items.map((o) => o.id), ['a', 'b', 'c']);
      expect(state.page.page, 2);
      expect(state.isLoadingMore, isFalse);
    });

    test('ne fait rien quand tout est chargé', () async {
      when(
        () => repo.orders(tab: OrdersTab.inProgress, limit: 20),
      ).thenAnswer((_) async => pageOf(['a'], total: 1));
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      await container.read(provider.notifier).loadMore();
      verifyNever(
        () => repo.orders(tab: OrdersTab.inProgress, page: 2, limit: 20),
      );
    });

    test('erreur : conserve la liste et expose loadMoreError', () async {
      when(
        () => repo.orders(tab: OrdersTab.inProgress, limit: 20),
      ).thenAnswer((_) async => pageOf(['a'], total: 3));
      when(
        () => repo.orders(tab: OrdersTab.inProgress, page: 2, limit: 20),
      ).thenThrow(const NetworkFailure());
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      await container.read(provider.notifier).loadMore();
      final state = container.read(provider).requireValue;
      expect(state.items.length, 1);
      expect(state.loadMoreError, isA<NetworkFailure>());
      expect(state.isLoadingMore, isFalse);
    });

    test('une page suivante vide termine la pagination', () async {
      when(
        () => repo.orders(tab: OrdersTab.inProgress, limit: 20),
      ).thenAnswer((_) async => pageOf(['a', 'b'], total: 5));
      when(
        () => repo.orders(tab: OrdersTab.inProgress, page: 2, limit: 20),
      ).thenAnswer((_) async => pageOf([], page: 2, total: 5));
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      await container.read(provider.notifier).loadMore();
      expect(container.read(provider).requireValue.hasMore, isFalse);
    });

    test('appels concurrents : une seule requête', () async {
      final completer = Completer<OrderPage>();
      when(
        () => repo.orders(tab: OrdersTab.inProgress, limit: 20),
      ).thenAnswer((_) async => pageOf(['a'], total: 3));
      when(
        () => repo.orders(tab: OrdersTab.inProgress, page: 2, limit: 20),
      ).thenAnswer((_) => completer.future);
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      final first = container.read(provider.notifier).loadMore();
      final second = container.read(provider.notifier).loadMore();
      completer.complete(pageOf(['b'], page: 2, total: 3));
      await Future.wait([first, second]);
      verify(
        () => repo.orders(tab: OrdersTab.inProgress, page: 2, limit: 20),
      ).called(1);
    });
  });

  test('refresh : recharge depuis la première page', () async {
    var calls = 0;
    stubOrders(OrdersTab.inProgress, () async {
      calls++;
      return pageOf(calls == 1 ? ['a'] : ['x', 'y'], total: calls == 1 ? 1 : 2);
    });
    final provider = ordersListProvider(OrdersTab.inProgress);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    await container.read(provider.notifier).refresh();
    expect(container.read(provider).requireValue.items.map((o) => o.id), [
      'x',
      'y',
    ]);
  });

  test('refresh en erreur ne lève pas', () async {
    var calls = 0;
    stubOrders(OrdersTab.inProgress, () async {
      if (++calls > 1) throw const ServerFailure();
      return pageOf(['a']);
    });
    final provider = ordersListProvider(OrdersTab.inProgress);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    await container.read(provider.notifier).refresh();
    expect(container.read(provider).hasError, isTrue);
  });

  test('orderDetailProvider : détail ou erreur 404', () async {
    when(() => repo.order('o1')).thenAnswer(
      (_) async => OrderDetail(
        id: 'o1',
        number: 'N',
        status: OrderStatus.confirmed,
        createdAt: _epoch,
        subtotal: 1,
        shippingFee: 1,
        total: 2,
      ),
    );
    final d = await container.read(orderDetailProvider('o1').future);
    expect(d.status, OrderStatus.confirmed);

    when(() => repo.order('nope')).thenThrow(const NotFoundFailure());
    final provider = orderDetailProvider('nope');
    container.listen(provider, (_, _) {});
    await expectLater(
      container.read(provider.future),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('reorderProvider délègue au dépôt', () async {
    when(() => repo.reorder('o1')).thenAnswer(
      (_) async => const ReorderResult(addedCount: 2, skipped: ['A']),
    );
    final result = await container.read(reorderProvider)('o1');
    expect(result.addedCount, 2);
    expect(result.skipped, ['A']);
    verify(() => repo.reorder('o1')).called(1);
  });

  test('reorderProvider propage NOTHING_TO_REORDER', () async {
    when(() => repo.reorder('o1')).thenAnswer(
      (_) async =>
          throw const BusinessFailure('Rien', code: 'NOTHING_TO_REORDER'),
    );
    expect(
      container.read(reorderProvider)('o1'),
      throwsA(isA<BusinessFailure>()),
    );
  });
}

final _epoch = DateTime.utc(2026, 9, 1);
