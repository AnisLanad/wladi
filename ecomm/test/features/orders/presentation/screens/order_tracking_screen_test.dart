import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/orders/data/models/order_models.dart';
import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:ecomm/features/orders/presentation/screens/order_tracking_screen.dart';
import 'package:ecomm/shared/widgets/loader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../orders_fixtures.dart';
import '../../orders_pump.dart';

OrderDetail detail(Map<String, dynamic> json) =>
    OrderDetailModel.fromJson(json).toEntity();

void main() {
  late MockOrdersRepository repo;
  var cancelCalls = 0, receipt = 0, reordered = 0;
  bool cancelResult = false;
  late List<OrderLine> reviewed;

  setUp(() {
    reviewed = [];
    repo = MockOrdersRepository();
    cancelCalls = receipt = reordered = 0;
    cancelResult = false;
  });

  Future<void> pump(
    WidgetTester tester,
    Map<String, dynamic> json, {
    bool withCancel = true,
  }) async {
    when(() => repo.order('o1')).thenAnswer((_) async => detail(json));
    await pumpOrders(
      tester,
      OrderTrackingScreen(
        orderId: 'o1',
        onCancel: withCancel
            ? (order) async {
                cancelCalls++;
                return cancelResult;
              }
            : null,
        onUploadReceipt: () => receipt++,
        onReordered: () => reordered++,
        onWriteReview: (line) async => reviewed.add(line),
      ),
      repo: repo,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('chargement puis contenu complet', (tester) async {
    final completer = Completer<OrderDetail>();
    when(() => repo.order('o1')).thenAnswer((_) => completer.future);
    await pumpOrders(
      tester,
      const OrderTrackingScreen(orderId: 'o1'),
      repo: repo,
    );
    expect(find.byType(Loader), findsOneWidget);
    completer.complete(detail(detailJson()));
    await tester.pumpAndSettle();
    expect(find.text('CMD-2026-000001'), findsOneWidget);
    expect(find.text('Progression'), findsOneWidget);
    expect(find.text('Articles'), findsOneWidget);
    expect(find.text('Tee coton'), findsOneWidget);
    expect(find.text('Sous-total'), findsOneWidget);
    expect(find.text('2600.00 DZD'), findsOneWidget);
    expect(find.text('Adresse de livraison'), findsOneWidget);
    expect(
      find.textContaining('12 rue Didouche, Alger Centre, Alger'),
      findsOneWidget,
    );
  });

  testWidgets('remise : « Remise (libellé) » et montant négatif', (
    tester,
  ) async {
    await pump(
      tester,
      detailJson()
        ..['discount'] = '200.00'
        ..['discount_label'] = 'Back to school'
        ..['coupon_code'] = 'BACK2SCHOOL',
    );
    expect(find.text('Remise (Back to school)'), findsOneWidget);
    expect(find.text('-200.00 DZD'), findsOneWidget);
  });

  testWidgets('remise sans libellé : « Remise » ; sans remise : rien', (
    tester,
  ) async {
    await pump(tester, detailJson()..['discount'] = '50.00');
    expect(find.text('Remise'), findsOneWidget);
  });

  testWidgets('aucune ligne de remise quand discount = 0', (tester) async {
    await pump(tester, detailJson());
    expect(find.textContaining('Remise'), findsNothing);
  });

  testWidgets('timeline : étapes futures « En attente »', (tester) async {
    await pump(tester, detailJson());
    expect(find.text('Commande reçue'), findsWidgets);
    expect(find.text('Confirmée par téléphone'), findsOneWidget);
    expect(find.text('Expédiée via Yalidine'), findsOneWidget);
    expect(find.text('En attente'), findsNWidgets(2));
  });

  testWidgets('bannière d\'appel quand la commande attend la confirmation', (
    tester,
  ) async {
    await pump(tester, detailJson(awaitingCall: true));
    expect(
      find.text('Nous allons vous appeler pour confirmer votre commande.'),
      findsOneWidget,
    );
  });

  testWidgets('bannière « Rappel demandé le … » avec la date', (tester) async {
    await pump(
      tester,
      detailJson(awaitingCall: true, callbackAt: '2026-12-16T09:20:00Z'),
    );
    expect(find.textContaining('Rappel demandé le'), findsOneWidget);
    expect(find.textContaining('16 déc. 2026'), findsOneWidget);
    expect(find.textContaining('Nous allons vous appeler'), findsNothing);
  });

  testWidgets('pas de bannière une fois confirmée', (tester) async {
    await pump(tester, detailJson(status: 'confirmed', awaitingCall: false));
    expect(find.textContaining('appeler'), findsNothing);
    expect(find.textContaining('Rappel demandé'), findsNothing);
  });

  testWidgets('n° Yalidine, lien et dernier statut transporteur', (
    tester,
  ) async {
    await pump(
      tester,
      detailJson(
        status: 'shipped',
        awaitingCall: false,
        trackingNumber: 'yal-123',
        trackingUrl: 'https://y.test/?t=yal-123',
        carrierStatus: 'Centre de tri',
      ),
    );
    expect(find.text('N° suivi Yalidine'), findsOneWidget);
    expect(find.text('yal-123'), findsOneWidget);
    expect(find.text('Ouvrir Yalidine →'), findsOneWidget);
    expect(
      find.text('Dernier statut Yalidine : Centre de tri'),
      findsOneWidget,
    );
  });

  testWidgets('sans n° de suivi : pas de bloc Yalidine', (tester) async {
    await pump(tester, detailJson());
    expect(find.text('N° suivi Yalidine'), findsNothing);
  });

  testWidgets('n° de suivi sans URL : pas de lien', (tester) async {
    await pump(
      tester,
      detailJson(trackingNumber: 'man-1', awaitingCall: false),
    );
    expect(find.text('man-1'), findsOneWidget);
    expect(find.text('Ouvrir Yalidine →'), findsNothing);
  });

  testWidgets('commande annulée : alerte avec le motif, pas d\'annulation', (
    tester,
  ) async {
    await pump(
      tester,
      detailJson(
        status: 'cancelled',
        awaitingCall: false,
        canCancel: false,
        canReorder: true,
        cancelReasonLabel: 'Client injoignable',
      ),
    );
    expect(find.text('Commande annulée : Client injoignable.'), findsOneWidget);
    expect(find.text('Annuler la commande'), findsNothing);
  });

  testWidgets('annulée sans motif : message générique', (tester) async {
    await pump(
      tester,
      detailJson(status: 'cancelled', awaitingCall: false, canCancel: false),
    );
    expect(find.text('Cette commande a été annulée.'), findsOneWidget);
  });

  testWidgets('« Envoyer mon reçu » quand canSubmitReceipt', (tester) async {
    await pump(tester, detailJson(canSubmitReceipt: true));
    await tester.tap(find.text('Envoyer mon reçu'));
    expect(receipt, 1);
    expect(find.text('Paiement en attente'), findsOneWidget);
  });

  testWidgets('pas de bouton reçu par défaut', (tester) async {
    await pump(tester, detailJson());
    expect(find.text('Envoyer mon reçu'), findsNothing);
  });

  testWidgets('pas de « Laisser un avis » sans canReview', (tester) async {
    await pump(tester, detailJson());
    expect(find.text('Laisser un avis'), findsNothing);
  });

  testWidgets('« Laisser un avis » si canReview : ouvre l\'avis du produit', (
    tester,
  ) async {
    await pump(
      tester,
      detailJson(
        status: 'delivered',
        awaitingCall: false,
        canReview: true,
        canCancel: false,
      ),
    );
    await tester.ensureVisible(find.text('Laisser un avis'));
    await tester.tap(find.text('Laisser un avis'));
    await tester.pumpAndSettle();
    expect(reviewed.single.productId, 'p1');
  });

  testWidgets('« Annuler la commande » : appelle onCancel', (tester) async {
    await pump(tester, detailJson());
    await tester.ensureVisible(find.text('Annuler la commande'));
    await tester.tap(find.text('Annuler la commande'));
    await tester.pumpAndSettle();
    expect(cancelCalls, 1);
    verify(
      () => repo.order('o1'),
    ).called(1); // non annulée : pas de rechargement
  });

  testWidgets('annulation confirmée : le détail est rechargé', (tester) async {
    cancelResult = true;
    await pump(tester, detailJson());
    await tester.ensureVisible(find.text('Annuler la commande'));
    await tester.tap(find.text('Annuler la commande'));
    await tester.pumpAndSettle();
    verify(() => repo.order('o1')).called(2);
  });

  testWidgets('pas d\'annulation sans onCancel', (tester) async {
    await pump(tester, detailJson(), withCancel: false);
    expect(find.text('Annuler la commande'), findsNothing);
  });

  testWidgets('pas d\'annulation sans canCancel', (tester) async {
    await pump(tester, detailJson(canCancel: false));
    expect(find.text('Annuler la commande'), findsNothing);
  });

  testWidgets('reorder : snack avec le nombre d\'articles et onReordered', (
    tester,
  ) async {
    when(() => repo.reorder('o1')).thenAnswer(
      (_) async => const ReorderResult(addedCount: 2, skipped: ['Gone']),
    );
    await pump(tester, detailJson());
    await tester.ensureVisible(find.text('Commander à nouveau'));
    await tester.tap(find.text('Commander à nouveau'));
    await tester.pumpAndSettle();
    expect(
      find.text('2 article(s) ajouté(s) au panier. Indisponible(s) : Gone.'),
      findsOneWidget,
    );
    expect(reordered, 1);
  });

  testWidgets('reorder sans indisponibles : message simple', (tester) async {
    when(
      () => repo.reorder('o1'),
    ).thenAnswer((_) async => const ReorderResult(addedCount: 1));
    await pump(tester, detailJson());
    await tester.ensureVisible(find.text('Commander à nouveau'));
    await tester.tap(find.text('Commander à nouveau'));
    await tester.pumpAndSettle();
    expect(find.text('1 article(s) ajouté(s) au panier.'), findsOneWidget);
  });

  testWidgets('reorder en échec (422) : message d\'erreur, pas de navigation', (
    tester,
  ) async {
    when(() => repo.reorder('o1')).thenThrow(
      const BusinessFailure(
        'Aucun article disponible.',
        code: 'NOTHING_TO_REORDER',
      ),
    );
    await pump(tester, detailJson());
    await tester.ensureVisible(find.text('Commander à nouveau'));
    await tester.tap(find.text('Commander à nouveau'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun article disponible.'), findsOneWidget);
    expect(reordered, 0);
  });

  testWidgets('erreur 404 : état d\'erreur avec réessai', (tester) async {
    when(() => repo.order('o1')).thenThrow(const NotFoundFailure());
    await pumpOrders(
      tester,
      const OrderTrackingScreen(orderId: 'o1'),
      repo: repo,
    );
    await tester.pumpAndSettle();
    expect(find.text('Élément introuvable.'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
