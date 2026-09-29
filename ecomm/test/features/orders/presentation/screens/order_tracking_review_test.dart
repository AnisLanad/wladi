import 'package:ecomm/features/orders/data/models/order_models.dart';
import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:ecomm/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../orders_fixtures.dart';
import '../../orders_pump.dart';

Map<String, dynamic> item(
  String? productId,
  String name, {
  String? status,
  bool can = true,
}) => {
  'product_id': productId,
  'product_slug': 'slug',
  'name': name,
  'category': 'Hauts',
  'image': null,
  'size': 'M',
  'color': 'Noir',
  'quantity': 1,
  'unit_price': '1000.00',
  'line_total': '1000.00',
  'review_status': status,
  'can_review': can,
};

void main() {
  late MockOrdersRepository repo;
  late List<OrderLine> reviewed;

  setUp(() {
    repo = MockOrdersRepository();
    reviewed = [];
  });

  Future<void> pump(
    WidgetTester tester,
    List<Map<String, dynamic>> items,
  ) async {
    final json = detailJson(
      status: 'delivered',
      awaitingCall: false,
      canReview: true,
      canCancel: false,
    );
    json['items'] = items;
    when(
      () => repo.order('o1'),
    ).thenAnswer((_) async => OrderDetailModel.fromJson(json).toEntity());
    await pumpOrders(
      tester,
      OrderTrackingScreen(
        orderId: 'o1',
        onWriteReview: (line) async => reviewed.add(line),
      ),
      repo: repo,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapReview(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('order-review')));
    await tester.tap(find.byKey(const Key('order-review')));
    await tester.pumpAndSettle();
  }

  testWidgets('un seul produit : ouvre directement l\'avis', (tester) async {
    await pump(tester, [item('p1', 'Tee')]);
    await tapReview(tester);
    expect(reviewed.single.productId, 'p1');
    expect(find.text('Quel produit souhaitez-vous noter ?'), findsNothing);
  });

  testWidgets(
    'plusieurs produits : feuille de choix puis avis du produit choisi',
    (tester) async {
      await pump(tester, [
        item('p1', 'Tee'),
        item('p2', 'Jean', status: 'approved', can: false),
      ]);
      await tapReview(tester);
      expect(find.text('Quel produit souhaitez-vous noter ?'), findsOneWidget);
      expect(reviewed, isEmpty);
      await tester.tap(find.byKey(const ValueKey('review-line-p2')));
      await tester.pumpAndSettle();
      expect(reviewed.single.productId, 'p2');
    },
  );

  testWidgets('variantes d\'un même produit : pas de feuille', (tester) async {
    await pump(tester, [item('p1', 'Tee M'), item('p1', 'Tee L')]);
    await tapReview(tester);
    expect(reviewed.single.name, 'Tee M');
  });

  testWidgets('feuille fermée sans choix : aucun avis ouvert', (tester) async {
    await pump(tester, [item('p1', 'Tee'), item('p2', 'Jean')]);
    await tapReview(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(reviewed, isEmpty);
  });

  testWidgets('produits retirés du catalogue : message', (tester) async {
    await pump(tester, [item(null, 'Ancien produit')]);
    await tapReview(tester);
    expect(find.text('Ces produits ne sont plus disponibles.'), findsOneWidget);
    expect(reviewed, isEmpty);
  });

  testWidgets('libellé selon les avis restants à donner', (tester) async {
    await pump(tester, [item('p1', 'Tee')]);
    expect(find.text('Laisser un avis'), findsOneWidget);
  });

  testWidgets('tous les produits notés : « Voir / modifier mes avis »', (
    tester,
  ) async {
    await pump(tester, [item('p1', 'Tee', status: 'pending', can: false)]);
    expect(find.text('Voir / modifier mes avis'), findsOneWidget);
    expect(find.text('Laisser un avis'), findsNothing);
    await tapReview(tester);
    expect(reviewed.single.reviewStatus, 'pending');
  });
}
