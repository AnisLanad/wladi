import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/checkout/domain/checkout_entities.dart';
import 'package:ecomm/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:ecomm/features/checkout/presentation/widgets/bank_details_box.dart';
import 'package:ecomm/features/checkout/presentation/widgets/cancel_order_sheet.dart';
import 'package:ecomm/features/checkout/presentation/widgets/checkout_line_tile.dart';
import 'package:ecomm/features/checkout/presentation/widgets/payment_methods_section.dart';
import 'package:ecomm/features/checkout/presentation/widgets/receipt_status_banner.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:ecomm/shared/widgets/loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../checkout_fixtures.dart';
import '../../checkout_pump.dart';

AppButton button(String label) =>
    find.widgetWithText(AppButton, label).evaluate().single.widget as AppButton;

void main() {
  late MockCheckoutRepository repo;

  setUp(() => repo = MockCheckoutRepository());

  group('PaymentMethodsSection', () {
    testWidgets('affiche les deux moyens ; pas d\'encart virement par défaut', (
      tester,
    ) async {
      when(
        () => repo.paymentOptions(),
      ).thenAnswer((_) async => paymentOptions());
      await pumpCheckout(
        tester,
        const SingleChildScrollView(child: PaymentMethodsSection()),
        repo: repo,
      );
      await tester.pumpAndSettle();
      expect(find.text('Moyens de paiement'), findsOneWidget);
      expect(find.text('Paiement à la livraison'), findsOneWidget);
      expect(find.text('Paiement par reçu'), findsOneWidget);
      expect(find.text('Payez cash en espèces à la réception'), findsOneWidget);
      expect(find.text('Informations de virement'), findsNothing);
    });

    testWidgets(
      'choisir le reçu affiche l\'encart virement, puis COD le masque',
      (tester) async {
        when(
          () => repo.paymentOptions(),
        ).thenAnswer((_) async => paymentOptions());
        final container = await pumpCheckout(
          tester,
          const SingleChildScrollView(child: PaymentMethodsSection()),
          repo: repo,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Paiement par reçu'));
        await tester.pumpAndSettle();
        expect(
          container.read(checkoutProvider).paymentMethod,
          PaymentMethod.bankTransfer,
        );
        expect(find.text('Informations de virement'), findsOneWidget);
        expect(find.text('0012345'), findsOneWidget);
        expect(
          find.text('Téléchargez votre reçu à l’étape suivante'),
          findsOneWidget,
        );
        await tester.tap(find.text('Paiement à la livraison'));
        await tester.pumpAndSettle();
        expect(find.text('Informations de virement'), findsNothing);
      },
    );

    testWidgets('moyen désactivé : mention « Indisponible » et tap ignoré', (
      tester,
    ) async {
      when(
        () => repo.paymentOptions(),
      ).thenAnswer((_) async => paymentOptions(cod: false));
      final container = await pumpCheckout(
        tester,
        const SingleChildScrollView(child: PaymentMethodsSection()),
        repo: repo,
      );
      await tester.pumpAndSettle();
      expect(find.text('Indisponible pour le moment'), findsOneWidget);
      await tester.tap(find.text('Paiement à la livraison'));
      await tester.pumpAndSettle();
      expect(container.read(checkoutProvider).paymentMethod, isNull);
      // Seul le reçu est actif : il est retenu et son encart apparaît.
      expect(find.text('Informations de virement'), findsOneWidget);
    });

    testWidgets('aucun moyen actif : alerte', (tester) async {
      when(
        () => repo.paymentOptions(),
      ).thenAnswer((_) async => paymentOptions(cod: false, bank: false));
      await pumpCheckout(
        tester,
        const SingleChildScrollView(child: PaymentMethodsSection()),
        repo: repo,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Aucun moyen de paiement'), findsOneWidget);
    });

    testWidgets('chargement', (tester) async {
      final completer = Completer<PaymentOptions>();
      when(() => repo.paymentOptions()).thenAnswer((_) => completer.future);
      await pumpCheckout(
        tester,
        const SingleChildScrollView(child: PaymentMethodsSection()),
        repo: repo,
      );
      expect(find.byType(Loader), findsOneWidget);
      completer.complete(paymentOptions());
      await tester.pumpAndSettle();
      expect(find.byType(Loader), findsNothing);
      expect(find.text('Paiement par reçu'), findsOneWidget);
    });

    testWidgets('erreur avec « Réessayer »', (tester) async {
      var calls = 0;
      when(() => repo.paymentOptions()).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const NetworkFailure();
        return paymentOptions();
      });
      await pumpCheckout(
        tester,
        const SingleChildScrollView(child: PaymentMethodsSection()),
        repo: repo,
      );
      await tester.pumpAndSettle();
      expect(find.text('Vous êtes hors ligne'), findsOneWidget);
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.text('Paiement par reçu'), findsOneWidget);
      expect(calls, 2);
    });
  });

  group('BankDetailsBox', () {
    testWidgets('lignes vides masquées', (tester) async {
      await pumpCheckout(
        tester,
        const BankDetailsBox(details: BankDetails(ccpAccount: '999')),
        repo: repo,
      );
      expect(find.text('Compte CCP : '), findsOneWidget);
      expect(find.text('Banque : '), findsNothing);
      expect(find.text('RIB : '), findsNothing);
      expect(find.text(BankDetailsBox.manualValidation), findsOneWidget);
    });

    testWidgets('coordonnées absentes : message de repli', (tester) async {
      await pumpCheckout(
        tester,
        const BankDetailsBox(details: BankDetails()),
        repo: repo,
      );
      expect(
        find.textContaining('lors de l’appel de confirmation'),
        findsOneWidget,
      );
    });
  });

  group('CheckoutLineTile', () {
    testWidgets('nom, catégorie, taille, couleur, quantité', (tester) async {
      await pumpCheckout(
        tester,
        CheckoutLineTile(line: previewOf().lines.single),
        repo: repo,
      );
      expect(find.text('T-shirt'), findsOneWidget);
      expect(find.text('Homme'), findsOneWidget);
      expect(find.textContaining('Taille'), findsOneWidget);
      expect(find.textContaining('Couleur'), findsOneWidget);
      expect(find.textContaining('×2'), findsOneWidget);
    });

    testWidgets('sans taille ni couleur : seule la quantité', (tester) async {
      await pumpCheckout(
        tester,
        const CheckoutLineTile(
          line: CheckoutLine(
            productName: 'Sac',
            quantity: 1,
            unitPrice: 10,
            lineTotal: 10,
          ),
        ),
        repo: repo,
      );
      expect(find.textContaining('Taille'), findsNothing);
      expect(find.textContaining('Couleur'), findsNothing);
      expect(find.textContaining('×1'), findsOneWidget);
    });
  });

  group('ReceiptStatusBanner', () {
    Future<void> pump(WidgetTester tester, OrderReceipt? receipt) =>
        pumpCheckout(
          tester,
          ReceiptStatusBanner(order: placedOrder(receipt: receipt)),
          repo: repo,
        );

    testWidgets('en attente', (tester) async {
      await pump(tester, const OrderReceipt(status: ReceiptStatus.pending));
      expect(find.text('Reçu en attente de validation'), findsOneWidget);
      expect(find.textContaining('24h ouvrées'), findsOneWidget);
    });

    testWidgets('approuvé', (tester) async {
      await pump(tester, const OrderReceipt(status: ReceiptStatus.approved));
      expect(find.text('Paiement validé'), findsOneWidget);
    });

    testWidgets('rejeté avec motif', (tester) async {
      await pump(
        tester,
        const OrderReceipt(
          status: ReceiptStatus.rejected,
          rejectionReason: 'Illisible',
        ),
      );
      expect(find.text('Reçu refusé'), findsOneWidget);
      expect(find.textContaining('Illisible'), findsOneWidget);
      expect(find.textContaining('nouveau reçu'), findsOneWidget);
    });

    testWidgets('rejeté sans motif : message par défaut', (tester) async {
      await pump(tester, const OrderReceipt(status: ReceiptStatus.rejected));
      expect(find.textContaining('n’a pas pu être validé'), findsOneWidget);
    });

    testWidgets('sans reçu : rien', (tester) async {
      await pump(tester, null);
      expect(find.byType(Text), findsNothing);
    });
  });

  group('CancelOrderSheet', () {
    Future<void> open(WidgetTester tester, {PlacedOrder? order}) async {
      await pumpCheckout(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showCancelOrderSheet(context, order ?? placedOrder()),
            child: const Text('OUVRIR'),
          ),
        ),
        repo: repo,
      );
      await tester.tap(find.text('OUVRIR'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'motif requis : « Continuer » désactivé tant que rien n\'est choisi',
      (tester) async {
        await open(tester);
        expect(find.text('Pourquoi annuler ?'), findsOneWidget);
        for (final label in cancelReasons.values) {
          expect(find.text(label), findsOneWidget);
        }
        expect(button('Continuer').onPressed, isNull);
        await tester.tap(find.text(cancelReasons['changed_mind']!));
        await tester.pump();
        expect(button('Continuer').onPressed, isNotNull);
      },
    );

    testWidgets('« other » sans note : erreur, pas de confirmation', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text(cancelReasons['other']!));
      await tester.pump();
      await tester.tap(find.text('Continuer'));
      await tester.pump();
      expect(find.text('Précisez la raison de l’annulation.'), findsOneWidget);
      expect(find.text('Confirmer l’annulation ?'), findsNothing);
    });

    testWidgets('« other » avec note : passe à la confirmation puis annule', (
      tester,
    ) async {
      when(
        () => repo.cancel(
          'o1',
          reason: any(named: 'reason'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => placedOrder(status: 'cancelled'));
      await open(tester);
      await tester.tap(find.text(cancelReasons['other']!));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '  Trop cher  ');
      await tester.tap(find.text('Continuer'));
      await tester.pump();
      expect(find.text('Confirmer l’annulation ?'), findsOneWidget);
      expect(find.textContaining('CMD-2026-000001'), findsOneWidget);
      await tester.tap(find.text('Oui, annuler la commande'));
      await tester.pumpAndSettle();
      verify(
        () => repo.cancel('o1', reason: 'other', note: 'Trop cher'),
      ).called(1);
      expect(find.text('Confirmer l’annulation ?'), findsNothing);
      expect(find.textContaining('a été annulée'), findsOneWidget);
    });

    testWidgets('motif standard sans note ; « Retour » revient à la liste', (
      tester,
    ) async {
      when(
        () => repo.cancel(
          'o1',
          reason: any(named: 'reason'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => placedOrder(status: 'cancelled'));
      await open(tester);
      await tester.tap(find.text(cancelReasons['found_cheaper']!));
      await tester.pump();
      await tester.tap(find.text('Continuer'));
      await tester.pump();
      await tester.tap(find.text('Retour'));
      await tester.pump();
      expect(find.text('Pourquoi annuler ?'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      await tester.pump();
      await tester.tap(find.text('Oui, annuler la commande'));
      await tester.pumpAndSettle();
      verify(
        () => repo.cancel('o1', reason: 'found_cheaper', note: ''),
      ).called(1);
    });

    testWidgets('échec de l\'API : message affiché, feuille conservée', (
      tester,
    ) async {
      when(
        () => repo.cancel(
          any(),
          reason: any(named: 'reason'),
          note: any(named: 'note'),
        ),
      ).thenAnswer(
        (_) async => throw const BusinessFailure(
          'Cette commande ne peut plus être annulée.',
          code: 'ORDER_NOT_CANCELLABLE',
        ),
      );
      await open(tester);
      await tester.tap(find.text(cancelReasons['changed_mind']!));
      await tester.pump();
      await tester.tap(find.text('Continuer'));
      await tester.pump();
      await tester.tap(find.text('Oui, annuler la commande'));
      await tester.pumpAndSettle();
      expect(
        find.text('Cette commande ne peut plus être annulée.'),
        findsOneWidget,
      );
      expect(find.text('Confirmer l’annulation ?'), findsOneWidget);
    });

    testWidgets('« Garder ma commande » ferme sans appel', (tester) async {
      await open(tester);
      await tester.tap(find.text('Garder ma commande'));
      await tester.pumpAndSettle();
      expect(find.text('Pourquoi annuler ?'), findsNothing);
      verifyNever(
        () => repo.cancel(
          any(),
          reason: any(named: 'reason'),
          note: any(named: 'note'),
        ),
      );
    });
  });
}
