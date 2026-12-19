import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/utils/formatters.dart';
import 'package:ecomm/features/checkout/domain/checkout_entities.dart';
import 'package:ecomm/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:ecomm/features/checkout/presentation/screens/checkout_summary_screen.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../checkout_fixtures.dart';
import '../../checkout_pump.dart';

void main() {
  late MockCheckoutRepository repo;
  var editItems = 0;
  var changeAddress = 0;
  var addAddress = 0;
  var changePayment = 0;
  PlacedOrder? placed;

  setUpAll(() => registerFallbackValue(request));

  setUp(() {
    repo = MockCheckoutRepository();
    editItems = changeAddress = addAddress = changePayment = 0;
    placed = null;
  });

  Future<dynamic> pump(WidgetTester tester) => pumpCheckout(
    tester,
    CheckoutSummaryScreen(
      request: request,
      onChangeAddress: () => changeAddress++,
      onAddAddress: () => addAddress++,
      onEditItems: () => editItems++,
      onChangePayment: () => changePayment++,
      onPlaced: (order) => placed = order,
    ),
    repo: repo,
    scaffold: false,
  );

  void previewReturns(CheckoutPreview preview) =>
      when(() => repo.preview(any())).thenAnswer((_) async => preview);

  AppButton confirmButton(WidgetTester tester) => tester.widget<AppButton>(
    find.widgetWithText(AppButton, 'Confirmer la commande'),
  );

  testWidgets('chargement puis récapitulatif complet', (tester) async {
    previewReturns(previewOf());
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Confirmation de commande'), findsOneWidget);
    expect(find.textContaining('Amine Benali'), findsOneWidget);
    expect(find.text('12 rue Didouche, Alger Centre, Alger'), findsOneWidget);
    expect(find.text('T-shirt'), findsOneWidget);
    expect(find.text('Récapitulatif (2 articles)'), findsOneWidget);
    expect(find.text(Formatters.price(2000)), findsWidgets);
    expect(find.text(Formatters.price(600)), findsOneWidget);
    expect(find.text('Domicile (Yalidine)'), findsOneWidget);
    expect(find.text('À la livraison (espèces)'), findsOneWidget);
    expect(find.text('Confirmer la commande'), findsOneWidget);
    expect(find.text('Remise'), findsNothing);
  });

  testWidgets('livraison offerte et remise affichées', (tester) async {
    previewReturns(previewOf(free: true, discount: 150));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Offerte'), findsOneWidget);
    expect(find.text('Remise'), findsOneWidget);
    expect(find.text('- ${Formatters.price(150)}'), findsOneWidget);
  });

  testWidgets(
    'actions : changer / ajouter une adresse, modifier le panier, modifier le paiement',
    (tester) async {
      previewReturns(previewOf());
      await pump(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Amine Benali'));
      await tester.tap(find.text('Ajouter une adresse de livraison'));
      await tester.tap(find.byTooltip('Modifier le panier'));
      await tester.tap(find.text('Modifier'));
      expect(
        [changeAddress, addAddress, editItems, changePayment],
        [1, 1, 1, 1],
      );
    },
  );

  testWidgets('erreur INVALID_COUPON affichée sous le champ', (tester) async {
    when(() => repo.preview(any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments.first as CheckoutRequest;
      if (req.couponCode == 'BAD') {
        throw const BusinessFailure(
          'Ce code promo n\'est pas valide.',
          code: 'INVALID_COUPON',
        );
      }
      return previewOf();
    });
    final container = await pump(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Votre code'), 'BAD');
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();
    expect(
      find.text('Ce code promo n’existe pas ou n’est plus actif.'),
      findsOneWidget,
    );
    expect(container.read(checkoutProvider).couponCode, isNull);
    // L'écran reste utilisable.
    expect(find.text('Confirmer la commande'), findsOneWidget);
  });

  testWidgets('code vide : message de saisie, aucun appel supplémentaire', (
    tester,
  ) async {
    previewReturns(previewOf());
    await pump(tester);
    await tester.pumpAndSettle();
    clearInteractions(repo);
    await tester.tap(find.text('Appliquer'));
    await tester.pump();
    expect(find.text('Saisissez un code promo.'), findsOneWidget);
    verifyNever(() => repo.preview(any()));
  });

  testWidgets('code appliqué : bandeau « Retirer » puis champ de saisie', (
    tester,
  ) async {
    when(() => repo.preview(any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments.first as CheckoutRequest;
      return req.couponCode == 'OK'
          ? previewOf(
              couponCode: 'OK',
              discountLabel: 'Back to school',
              discount: 200,
            )
          : previewOf();
    });
    final container = await pump(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Votre code'), 'OK');
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();
    expect(container.read(checkoutProvider).couponCode, 'OK');
    expect(find.text('Code « OK » appliqué'), findsOneWidget);
    expect(
      find.text('Back to school · - ${Formatters.price(200)}'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();
    expect(container.read(checkoutProvider).couponCode, isNull);
    expect(find.text('Appliquer'), findsOneWidget);
  });

  // BUG-1 (production) : `_couponController` est `late final` et lu pour la
  // première fois dans `dispose()` si la carte « Code promo » n'a jamais été
  // construite (aperçu en erreur) → StateError « Cannot use ref after the
  // widget was disposed » (checkout_summary_screen.dart:65 / :73).
  testWidgets('CART_NOT_ORDERABLE : « Retour au panier » (BUG-1 dispose)', (
    tester,
  ) async {
    when(() => repo.preview(any())).thenAnswer(
      (_) async => throw const BusinessFailure(
        'Certains articles ne sont plus disponibles.',
        code: 'CART_NOT_ORDERABLE',
      ),
    );
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Panier à vérifier'), findsOneWidget);
    expect(find.text('Confirmer la commande'), findsNothing);
    await tester.tap(find.text('Retour au panier'));
    expect(editItems, 1);
  });

  testWidgets('WILAYA_NOT_DELIVERED : « Changer d’adresse » (BUG-1 dispose)', (
    tester,
  ) async {
    when(() => repo.preview(any())).thenAnswer(
      (_) async => throw const BusinessFailure(
        'Livraison indisponible.',
        code: 'WILAYA_NOT_DELIVERED',
      ),
    );
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Wilaya non livrée'), findsOneWidget);
    await tester.tap(find.text('Changer d’adresse'));
    expect(changeAddress, 1);
  });

  testWidgets('erreur réseau : réessayer relance l\'aperçu', (tester) async {
    var calls = 0;
    when(() => repo.preview(any())).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const NetworkFailure();
      return previewOf();
    });
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmer la commande'), findsOneWidget);
  });

  testWidgets('confirmer : placeOrder avec le moyen résolu puis onPlaced', (
    tester,
  ) async {
    previewReturns(previewOf());
    when(() => repo.placeOrder(any())).thenAnswer((_) async => placedOrder());
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer la commande'));
    await tester.pumpAndSettle();
    final sent =
        verify(() => repo.placeOrder(captureAny())).captured.single
            as CheckoutRequest;
    expect(sent.paymentMethod, PaymentMethod.cod);
    expect(sent.addressId, 'addr-1');
    expect(placed?.number, 'CMD-2026-000001');
  });

  // BUG-2 (production) : la ligne « Paiement » du récap déborde de 20 px à
  // 440 px de large avec « Par reçu (validation manuelle) »
  // (`_AmountRow`, checkout_summary_screen.dart:481 : valeur non flexible).
  testWidgets('confirmer avec le paiement par reçu choisi (BUG-2 overflow)', (
    tester,
  ) async {
    previewReturns(previewOf());
    when(
      () => repo.placeOrder(any()),
    ).thenAnswer((_) async => placedOrder(method: PaymentMethod.bankTransfer));
    final container = await pump(tester);
    await tester.pumpAndSettle();
    container
        .read(checkoutProvider.notifier)
        .selectPayment(PaymentMethod.bankTransfer);
    await tester.pumpAndSettle();
    expect(find.text('Par reçu (validation manuelle)'), findsOneWidget);
    await tester.tap(find.text('Confirmer la commande'));
    await tester.pumpAndSettle();
    final sent =
        verify(() => repo.placeOrder(captureAny())).captured.single
            as CheckoutRequest;
    expect(sent.paymentMethod, PaymentMethod.bankTransfer);
    expect(placed, isNotNull);
  });

  testWidgets(
    'échec de placeOrder : snackbar, pas de onPlaced, aperçu rechargé',
    (tester) async {
      previewReturns(previewOf());
      when(() => repo.placeOrder(any())).thenAnswer(
        (_) async => throw const BusinessFailure(
          'Stock insuffisant.',
          code: 'INSUFFICIENT_STOCK',
        ),
      );
      await pump(tester);
      await tester.pumpAndSettle();
      clearInteractions(repo);
      await tester.tap(find.text('Confirmer la commande'));
      await tester.pumpAndSettle();
      expect(find.text('Stock insuffisant.'), findsOneWidget);
      expect(placed, isNull);
      verify(() => repo.preview(any())).called(greaterThanOrEqualTo(1));
      expect(confirmButton(tester).isLoading, isFalse);
    },
  );

  testWidgets('aucun moyen de paiement actif : bouton désactivé', (
    tester,
  ) async {
    previewReturns(previewOf(payment: paymentOptions(cod: false, bank: false)));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Aucun moyen disponible'), findsOneWidget);
    expect(confirmButton(tester).onPressed, isNull);
    verifyNever(() => repo.placeOrder(any()));
  });

  testWidgets('accordéons de politique dépliables', (tester) async {
    previewReturns(previewOf());
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sécurité et confidentialité'));
    await tester.tap(find.text('Sécurité et confidentialité'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucun paiement en ligne'), findsOneWidget);
  });

  testWidgets('code livraison offerte : « Livraison offerte » dans la carte', (
    tester,
  ) async {
    previewReturns(
      previewOf(
        couponCode: 'SHIP',
        discountLabel: 'Livraison offerte',
        discount: 600,
        couponFreeShipping: true,
      ),
    );
    final container = await pump(tester);
    container.read(checkoutProvider.notifier).state = const CheckoutState(
      couponCode: 'SHIP',
    );
    await tester.pumpAndSettle();
    expect(find.text('Code « SHIP » appliqué'), findsOneWidget);
    expect(find.text('Livraison offerte · Livraison offerte'), findsOneWidget);
  });

  testWidgets('messages par code : seuil non atteint avec montants', (
    tester,
  ) async {
    when(() => repo.preview(any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments.first as CheckoutRequest;
      if (req.couponCode == 'BIG') {
        throw const BusinessFailure(
          'x',
          code: 'COUPON_MIN_ORDER_NOT_REACHED',
          details: {'min_order_amount': '3000.00', 'missing': '1000.00'},
        );
      }
      return previewOf();
    });
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Votre code'), 'BIG');
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Encore ${Formatters.price(1000)} d’achat pour utiliser ce code '
        '(minimum ${Formatters.price(3000)}).',
      ),
      findsOneWidget,
    );
  });

  testWidgets('placeOrder refusé pour un code : code retiré + message', (
    tester,
  ) async {
    previewReturns(previewOf());
    when(() => repo.placeOrder(any())).thenAnswer(
      (_) async => throw const BusinessFailure('x', code: 'COUPON_EXPIRED'),
    );
    final container = await pump(tester);
    container.read(checkoutProvider.notifier).state = const CheckoutState(
      couponCode: 'OLD',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer la commande'));
    await tester.pumpAndSettle();
    expect(container.read(checkoutProvider).couponCode, isNull);
    expect(find.text('Ce code promo a expiré.'), findsWidgets);
    expect(placed, isNull);
    expect(confirmButton(tester).isLoading, isFalse);
  });

  testWidgets('aperçu en erreur de code : alerte + « Retirer le code »', (
    tester,
  ) async {
    when(() => repo.preview(any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments.first as CheckoutRequest;
      if (req.couponCode == 'OLD') {
        throw const BusinessFailure('x', code: 'COUPON_EXPIRED');
      }
      return previewOf();
    });
    final container = await pump(tester);
    container.read(checkoutProvider.notifier).state = const CheckoutState(
      couponCode: 'OLD',
    );
    await tester.pumpAndSettle();
    expect(find.text('Code promo non applicable'), findsOneWidget);
    expect(find.text('Ce code promo a expiré.'), findsOneWidget);
    expect(find.text('Confirmer la commande'), findsNothing);
    await tester.tap(find.text('Retirer le code'));
    await tester.pumpAndSettle();
    expect(container.read(checkoutProvider).couponCode, isNull);
    expect(find.text('Confirmer la commande'), findsOneWidget);
  });
}
