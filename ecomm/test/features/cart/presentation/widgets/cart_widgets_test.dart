import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:ecomm/features/cart/presentation/widgets/added_to_cart_sheet.dart';
import 'package:ecomm/features/cart/presentation/widgets/cart_line_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_app.dart';
import '../../cart_fixtures.dart';

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('CartLineCard', () {
    Future<void> pump(
      WidgetTester tester,
      CartLine l, {
      VoidCallback? onToggle,
      ValueChanged<int>? onQty,
      VoidCallback? onRemove,
    }) {
      phone(tester);
      return tester.pumpThemed(
        SingleChildScrollView(
          child: CartLineCard(
            line: l,
            onToggle: onToggle ?? () {},
            onQuantityChanged: onQty ?? (_) {},
            onRemove: onRemove ?? () {},
          ),
        ),
      );
    }

    testWidgets('affiche nom, catégorie, options, prix et quantité', (t) async {
      await pump(
        t,
        line('a', quantity: 2, size: 'M', color: 'Noir', name: 'Sneakers'),
      );
      expect(find.text('Sneakers'), findsOneWidget);
      expect(find.text('Catégorie'), findsOneWidget);
      expect(find.textContaining('Taille'), findsOneWidget);
      expect(find.textContaining('Couleur'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.textContaining('1000.00'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('actions : cocher, retirer, +/-', (t) async {
      var toggled = 0, removed = 0;
      final qty = <int>[];
      await pump(
        t,
        line('a', quantity: 2),
        onToggle: () => toggled++,
        onRemove: () => removed++,
        onQty: qty.add,
      );
      await t.tap(find.byType(CartCheckbox));
      await t.tap(find.byTooltip('Retirer du panier'));
      await t.tap(find.byTooltip('Augmenter la quantité'));
      await t.tap(find.byTooltip('Diminuer la quantité'));
      expect(toggled, 1);
      expect(removed, 1);
      expect(qty, [3, 1]);
    });

    testWidgets('quantité 1 : « - » désactivé ; au max : « + » désactivé', (
      t,
    ) async {
      await pump(t, line('a', quantity: 1, maxQuantity: 1));
      final minus = t.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.remove),
      );
      final plus = t.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.add),
      );
      expect(minus.onPressed, isNull);
      expect(plus.onPressed, isNull);
    });

    testWidgets('messages de blocage', (t) async {
      await pump(t, line('a', status: CartLineStatus.unavailable));
      expect(find.text('Plus disponible'), findsOneWidget);

      await pump(t, line('a', status: CartLineStatus.outOfStock));
      expect(find.text('Rupture de stock'), findsOneWidget);

      await pump(
        t,
        line(
          'a',
          quantity: 5,
          status: CartLineStatus.insufficientStock,
          availableStock: 3,
          maxQuantity: 3,
        ),
      );
      expect(find.text('Stock insuffisant : 3 disponible(s)'), findsOneWidget);
      // ligne bloquée : « + » désactivé
      expect(
        t
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add))
            .onPressed,
        isNull,
      );

      await pump(
        t,
        line(
          'a',
          quantity: 12,
          status: CartLineStatus.insufficientStock,
          availableStock: 50,
          maxQuantity: 10,
        ),
      );
      expect(find.text('Maximum 10 par article'), findsOneWidget);
    });

    testWidgets('prix mis à jour et précommande', (t) async {
      await pump(t, line('a', priceChanged: true, previousPrice: 900));
      expect(find.textContaining('Prix mis à jour'), findsOneWidget);

      await pump(
        t,
        line(
          'a',
          isBackorder: true,
          backorderLeadTime: 7,
          availableStock: null,
        ),
      );
      expect(find.text('Précommande, délai 7 j'), findsOneWidget);
    });
  });

  group('cartLineIssue', () {
    test('null si disponible', () {
      expect(cartLineIssue(line('a')), isNull);
    });
  });

  group('AddedToCartSheet', () {
    testWidgets('résumé de la ligne et bouton « Voir le panier »', (t) async {
      phone(t);
      var viewed = false;
      await t.pumpThemed(
        AddedToCartSheet(
          line: line(
            'a',
            quantity: 2,
            size: 'L',
            color: 'Rouge',
            name: 'Veste',
          ),
          onViewCart: () => viewed = true,
        ),
      );
      expect(find.text('Ajouté au panier'), findsOneWidget);
      expect(find.text('Veste'), findsOneWidget);
      expect(find.text('Taille : L · Couleur : Rouge'), findsOneWidget);
      expect(find.text('Quantité : 2'), findsOneWidget);
      await t.tap(find.text('Voir le panier'));
      expect(viewed, isTrue);
      expect(t.takeException(), isNull);
    });

    testWidgets('show : ouvre le bottom-sheet, « Continuer » le ferme', (
      t,
    ) async {
      phone(t);
      var viewed = false;
      await t.pumpThemed(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AddedToCartSheet.show(
              context,
              line: line('a'),
              onViewCart: () => viewed = true,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(find.byType(AddedToCartSheet), findsOneWidget);

      await t.tap(find.text('Continuer mes achats'));
      await t.pumpAndSettle();
      expect(find.byType(AddedToCartSheet), findsNothing);
      expect(viewed, isFalse);

      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tap(find.text('Voir le panier'));
      await t.pumpAndSettle();
      expect(find.byType(AddedToCartSheet), findsNothing);
      expect(viewed, isTrue);
    });
  });
}
