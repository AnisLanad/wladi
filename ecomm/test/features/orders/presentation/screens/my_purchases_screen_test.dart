import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:ecomm/features/orders/presentation/screens/my_purchases_screen.dart';
import 'package:ecomm/shared/widgets/loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../orders_fixtures.dart';
import '../../orders_pump.dart';

void main() {
  late MockOrdersRepository repo;
  String? opened;
  var shop = 0;

  setUp(() {
    repo = MockOrdersRepository();
    opened = null;
    shop = 0;
  });

  void stub(OrdersTab tab, Future<OrderPage> Function() answer) {
    when(
      () => repo.orders(
        tab: tab,
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => answer());
  }

  Future<void> pump(WidgetTester tester) => pumpOrders(
    tester,
    MyPurchasesScreen(
      onOpenOrder: (id) => opened = id,
      onStartShopping: () => shop++,
    ),
    repo: repo,
  );

  testWidgets('chargement puis liste avec compteurs des onglets', (
    tester,
  ) async {
    final completer = Completer<OrderPage>();
    stub(OrdersTab.inProgress, () => completer.future);
    await pump(tester);
    expect(find.byType(Loader), findsOneWidget);
    completer.complete(
      pageOf(
        ['a', 'b'],
        counts: {
          OrdersTab.inProgress: 2,
          OrdersTab.completed: 1,
          OrdersTab.cancelled: 0,
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('CMD-a'), findsOneWidget);
    expect(find.text('CMD-b'), findsOneWidget);
    expect(find.text('En cours (2)'), findsOneWidget);
    expect(find.text('Terminées (1)'), findsOneWidget);
    expect(find.text('Annulées (0)'), findsOneWidget);
    expect(find.text('Commande reçue'), findsWidgets);
  });

  testWidgets('tap sur une carte : onOpenOrder(id)', (tester) async {
    stub(OrdersTab.inProgress, () async => pageOf(['a']));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('CMD-a'));
    expect(opened, 'a');
  });

  testWidgets('changement d\'onglet charge la liste correspondante', (
    tester,
  ) async {
    stub(OrdersTab.inProgress, () async => pageOf(['a']));
    stub(OrdersTab.completed, () async => pageOf(['z']));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminées'));
    await tester.pumpAndSettle();
    expect(find.text('CMD-z'), findsOneWidget);
    expect(find.text('CMD-a'), findsNothing);
  });

  testWidgets('état vide « En cours » avec action de découverte', (
    tester,
  ) async {
    stub(OrdersTab.inProgress, () async => pageOf([], total: 0));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Aucune commande en cours'), findsOneWidget);
    await tester.tap(find.text('Découvrir nos produits'));
    expect(shop, 1);
  });

  testWidgets('états vides des autres onglets sans action', (tester) async {
    stub(OrdersTab.inProgress, () async => pageOf([], total: 0));
    stub(OrdersTab.completed, () async => pageOf([], total: 0));
    stub(OrdersTab.cancelled, () async => pageOf([], total: 0));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminées'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune commande livrée'), findsOneWidget);
    expect(find.text('Découvrir nos produits'), findsNothing);
    await tester.tap(find.text('Annulées'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune commande annulée'), findsOneWidget);
  });

  testWidgets('erreur puis « Réessayer »', (tester) async {
    var fail = true;
    stub(OrdersTab.inProgress, () async {
      if (fail) throw const ServerFailure();
      return pageOf(['a']);
    });
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Oups, un problème est survenu'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('CMD-a'), findsOneWidget);
  });

  testWidgets('hors ligne : message dédié', (tester) async {
    stub(OrdersTab.inProgress, () async => throw const NetworkFailure());
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
  });

  testWidgets('pull-to-refresh recharge la liste', (tester) async {
    var calls = 0;
    stub(OrdersTab.inProgress, () async {
      calls++;
      return pageOf(calls == 1 ? ['a'] : ['a', 'b']);
    });
    await pump(tester);
    await tester.pumpAndSettle();
    unawaited(
      tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator)).show(),
    );
    await tester.pumpAndSettle();
    expect(find.text('CMD-b'), findsOneWidget);
  });

  testWidgets('scroll infini : charge la page suivante', (tester) async {
    stub(OrdersTab.inProgress, () async => pageOf(['a', 'b'], total: 3));
    when(
      () => repo.orders(tab: OrdersTab.inProgress, page: 2, limit: 20),
    ).thenAnswer((_) async => pageOf(['c'], page: 2, total: 3));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('CMD-c'), findsOneWidget);
  });

  testWidgets('carte : « +N » articles et pluriel', (tester) async {
    stub(
      OrdersTab.inProgress,
      () async => OrderPage(
        items: [
          OrderSummary(
            id: 'x',
            number: 'CMD-X',
            status: OrderStatus.shipped,
            total: 3500,
            itemCount: 3,
            createdAt: DateTime.utc(2026, 9, 1),
            itemNames: const ['Tee', 'Jean'],
          ),
        ],
        page: 1,
        total: 1,
      ),
    );
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Tee, Jean +1'), findsOneWidget);
    expect(find.text('3 articles'), findsOneWidget);
    expect(find.text('Expédiée'), findsOneWidget);
  });
}
