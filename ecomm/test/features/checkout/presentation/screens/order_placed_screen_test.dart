import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/checkout/domain/checkout_entities.dart';
import 'package:ecomm/features/checkout/presentation/screens/order_placed_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../checkout_fixtures.dart';
import '../../checkout_pump.dart';

void main() {
  late MockCheckoutRepository repo;
  var upload = 0, track = 0, shop = 0;

  setUp(() {
    repo = MockCheckoutRepository();
    upload = track = shop = 0;
  });

  Future<void> pump(WidgetTester tester, PlacedOrder order) async {
    when(() => repo.order('o1')).thenAnswer((_) async => order);
    await pumpCheckout(
      tester,
      OrderPlacedScreen(
        orderId: 'o1',
        onUploadReceipt: () => upload++,
        onTrackOrder: () => track++,
        onContinueShopping: () => shop++,
      ),
      repo: repo,
      scaffold: false,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('COD : numéro, étapes, pas d\'encart de validation', (
    tester,
  ) async {
    await pump(tester, placedOrder());
    expect(find.text('Commande passée !'), findsOneWidget);
    expect(find.text('CMD-2026-000001'), findsOneWidget);
    expect(find.text('Validation du paiement'), findsNothing);
    expect(find.text('Envoyer mon reçu'), findsNothing);
    expect(find.text('Et maintenant ?'), findsOneWidget);
    expect(find.text('Annuler la commande'), findsOneWidget);
  });

  testWidgets(
    'virement : encart de validation avec le délai et bouton d\'envoi',
    (tester) async {
      await pump(
        tester,
        placedOrder(method: PaymentMethod.bankTransfer, canSubmitReceipt: true),
      );
      expect(find.text('Validation du paiement'), findsOneWidget);
      expect(
        find.textContaining('Validation manuelle sous 24h ouvrées'),
        findsOneWidget,
      );
      await tester.tap(find.text('Envoyer mon reçu'));
      expect(upload, 1);
    },
  );

  testWidgets('reçu en attente : bannière, plus de bouton d\'envoi', (
    tester,
  ) async {
    await pump(
      tester,
      placedOrder(
        method: PaymentMethod.bankTransfer,
        paymentStatus: 'receipt_submitted',
        receipt: const OrderReceipt(status: ReceiptStatus.pending),
      ),
    );
    expect(find.text('Reçu en attente de validation'), findsOneWidget);
    expect(find.text('Envoyer mon reçu'), findsNothing);
    expect(find.text('Envoyer un nouveau reçu'), findsNothing);
  });

  testWidgets('reçu rejeté : renvoi possible', (tester) async {
    await pump(
      tester,
      placedOrder(
        method: PaymentMethod.bankTransfer,
        paymentStatus: 'rejected',
        canSubmitReceipt: true,
        receipt: const OrderReceipt(
          status: ReceiptStatus.rejected,
          rejectionReason: 'Illisible',
        ),
      ),
    );
    expect(find.text('Reçu refusé'), findsOneWidget);
    await tester.tap(find.text('Envoyer un nouveau reçu'));
    expect(upload, 1);
  });

  testWidgets(
    'pas de bouton « Annuler » si la commande n\'est plus annulable',
    (tester) async {
      await pump(tester, placedOrder(canCancel: false, status: 'preparing'));
      expect(find.text('Annuler la commande'), findsNothing);
    },
  );

  testWidgets('« Annuler la commande » ouvre le pop-up de motif', (
    tester,
  ) async {
    await pump(tester, placedOrder());
    await tester.tap(find.text('Annuler la commande'));
    await tester.pumpAndSettle();
    expect(find.text('Pourquoi annuler ?'), findsOneWidget);
  });

  testWidgets('annulation : la commande se recharge en « Commande annulée »', (
    tester,
  ) async {
    var cancelled = false;
    when(() => repo.order('o1')).thenAnswer(
      (_) async => cancelled
          ? placedOrder(status: 'cancelled', canCancel: false)
          : placedOrder(),
    );
    when(
      () => repo.cancel(
        'o1',
        reason: any(named: 'reason'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async {
      cancelled = true;
      return placedOrder(status: 'cancelled', canCancel: false);
    });
    await pumpCheckout(
      tester,
      OrderPlacedScreen(
        orderId: 'o1',
        onUploadReceipt: () {},
        onTrackOrder: () {},
        onContinueShopping: () {},
      ),
      repo: repo,
      scaffold: false,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler la commande'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(cancelReasons['changed_mind']!));
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    await tester.pump();
    await tester.tap(find.text('Oui, annuler la commande'));
    await tester.pumpAndSettle();
    expect(find.text('Commande annulée'), findsOneWidget);
    expect(find.text('Cette commande a été annulée.'), findsOneWidget);
    expect(find.text('Et maintenant ?'), findsNothing);
    expect(find.text('Annuler la commande'), findsNothing);
  });

  testWidgets('boutons de pied de page', (tester) async {
    await pump(tester, placedOrder());
    await tester.tap(find.text('Suivre ma commande'));
    await tester.tap(find.text('Continuer mes achats'));
    expect([track, shop], [1, 1]);
  });

  testWidgets('erreur de chargement avec « Réessayer »', (tester) async {
    var calls = 0;
    when(() => repo.order('o1')).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const NetworkFailure();
      return placedOrder();
    });
    await pumpCheckout(
      tester,
      OrderPlacedScreen(
        orderId: 'o1',
        onUploadReceipt: () {},
        onTrackOrder: () {},
        onContinueShopping: () {},
      ),
      repo: repo,
      scaffold: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Commande passée !'), findsOneWidget);
  });

  testWidgets('retour arrière : renvoie vers la poursuite des achats', (
    tester,
  ) async {
    await pump(tester, placedOrder());
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(shop, 1);
  });
}
