import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../cart_fixtures.dart';

void main() {
  group('Cart.withItems', () {
    test('recalcule total, économies et compteurs sur les lignes cochées', () {
      final cart = cartOf([
        line('a', quantity: 2, unitPrice: 800, compareAtPrice: 1000),
        line('b', quantity: 1, unitPrice: 500, selected: false),
      ]);
      final s = cart.summary;
      expect(s.count, 2);
      expect(s.quantity, 3);
      expect(s.selectedCount, 1);
      expect(s.subtotal, 1600);
      expect(s.total, 1600);
      expect(s.savings, 400);
      expect(s.canCheckout, isTrue);
      expect(s.hasIssues, isFalse);
      expect(cart.items.first.lineTotal, 1600);
    });

    test('quantité au-delà du max : insufficientStock, exclue du total', () {
      final cart = cartOf([line('a', quantity: 6, maxQuantity: 5)]);
      expect(cart.items.single.status, CartLineStatus.insufficientStock);
      expect(cart.summary.total, 0);
      expect(cart.summary.canCheckout, isFalse);
      expect(cart.summary.hasIssues, isTrue);
    });

    test('redescendre sous le max redevient available', () {
      final cart = cartOf([
        line(
          'a',
          quantity: 3,
          maxQuantity: 5,
          status: CartLineStatus.insufficientStock,
        ),
      ]);
      expect(cart.items.single.status, CartLineStatus.available);
      expect(cart.summary.canCheckout, isTrue);
    });

    test('statuts unavailable / outOfStock conservés', () {
      final cart = cartOf([
        line('a', status: CartLineStatus.unavailable),
        line('b', status: CartLineStatus.outOfStock),
      ]);
      expect(cart.items[0].status, CartLineStatus.unavailable);
      expect(cart.items[1].status, CartLineStatus.outOfStock);
      expect(cart.summary.canCheckout, isFalse);
    });

    test('rien de coché : pas de checkout', () {
      final cart = cartOf([line('a', selected: false)]);
      expect(cart.summary.selectedCount, 0);
      expect(cart.summary.canCheckout, isFalse);
    });
  });

  test('blockingLines, allSelected, lineFor, isEmpty', () {
    final cart = cartOf([
      line('a'),
      line('b', status: CartLineStatus.outOfStock),
      line('c', status: CartLineStatus.unavailable, selected: false),
      line('d', variantId: 3),
    ]);
    expect(cart.blockingLines.map((l) => l.productId), ['b']);
    expect(cart.allSelected, isFalse);
    expect(cart.lineFor('d', 3)?.productId, 'd');
    expect(cart.lineFor('d', null), isNull);
    expect(cart.lineFor('zzz', null), isNull);
    expect(Cart.empty.isEmpty, isTrue);
    expect(Cart.empty.allSelected, isFalse);
    expect(cartOf([line('a'), line('b')]).allSelected, isTrue);
  });

  test('canIncrement respecte statut et maximum', () {
    expect(line('a', quantity: 4, maxQuantity: 5).canIncrement, isTrue);
    expect(line('a', quantity: 5, maxQuantity: 5).canIncrement, isFalse);
    expect(
      line('a', quantity: 1, status: CartLineStatus.outOfStock).canIncrement,
      isFalse,
    );
  });

  group('GuestCartEntry', () {
    test('toJson / tryParse aller-retour', () {
      const e = GuestCartEntry(productId: 'p', variantId: 2, quantity: 3);
      expect(e.toJson(), {
        'product_id': 'p',
        'variant_id': 2,
        'quantity': 3,
        'selected': true,
      });
      expect(GuestCartEntry.tryParse(e.toJson()), e);
      expect(e.key, 'p:2');
    });

    test('tryParse rejette les entrées invalides', () {
      expect(GuestCartEntry.tryParse('x'), isNull);
      expect(GuestCartEntry.tryParse({'quantity': 1}), isNull);
      expect(
        GuestCartEntry.tryParse({'product_id': 'p', 'quantity': 0}),
        isNull,
      );
      expect(GuestCartEntry.tryParse({'product_id': 1, 'quantity': 1}), isNull);
      expect(GuestCartEntry.tryParse({'product_id': 'p'}), isNull);
    });

    test('selected false conservé, variant absent = null', () {
      final e = GuestCartEntry.tryParse({
        'product_id': 'p',
        'quantity': 2,
        'selected': false,
      })!;
      expect(e.selected, isFalse);
      expect(e.variantId, isNull);
      expect(e.key, 'p:-');
    });
  });
}
