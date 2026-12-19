import 'package:ecomm/features/cart/data/models/cart_models.dart';
import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../cart_fixtures.dart';

void main() {
  test('CartModel parse lignes et résumé (montants en chaînes)', () {
    final cart = CartModel.fromJson(
      cartJson([
        lineJson('p1', variantId: 7, quantity: 2, compareAt: '1500.00'),
      ]),
    ).toEntity();

    final l = cart.items.single;
    expect(l.id, 'line-1');
    expect(l.productId, 'p1');
    expect(l.slug, 'slug-p1');
    expect(l.categoryName, 'Chaussures');
    expect(l.variantId, 7);
    expect(l.size, 'M');
    expect(l.color, 'Noir');
    expect(l.quantity, 2);
    expect(l.unitPrice, 1000.0);
    expect(l.lineTotal, 2000.0);
    expect(l.compareAtPrice, 1500.0);
    expect(l.availableStock, 5);
    expect(l.maxQuantity, 5);
    expect(l.status, CartLineStatus.available);
    expect(cart.summary.subtotal, 2000.0);
    expect(cart.summary.savings, 500.0);
    expect(cart.summary.total, 2000.0);
    expect(cart.summary.maxQtyPerOrder, 10);
    expect(cart.summary.canCheckout, isTrue);
    expect(cart.summary.currency, 'DZD');
  });

  test('ligne invitée : id null, précommande et prix changé', () {
    final json = lineJson('p1', id: null)
      ..['available_stock'] = null
      ..['is_backorder'] = true
      ..['backorder_lead_time'] = 7
      ..['price_changed'] = true
      ..['previous_price'] = '900.00';
    final l = CartLineModel.fromJson(json).toEntity();
    expect(l.id, isNull);
    expect(l.availableStock, isNull);
    expect(l.isBackorder, isTrue);
    expect(l.backorderLeadTime, 7);
    expect(l.priceChanged, isTrue);
    expect(l.previousPrice, 900.0);
  });

  test('statuts API mappés, inconnu = available', () {
    expect(CartLineStatus.fromApi('unavailable'), CartLineStatus.unavailable);
    expect(CartLineStatus.fromApi('out_of_stock'), CartLineStatus.outOfStock);
    expect(
      CartLineStatus.fromApi('insufficient_stock'),
      CartLineStatus.insufficientStock,
    );
    expect(CartLineStatus.fromApi('available'), CartLineStatus.available);
    expect(CartLineStatus.fromApi(null), CartLineStatus.available);
    expect(CartLineStatus.fromApi('???'), CartLineStatus.available);
  });

  test('panier vide / résumé absent : valeurs par défaut', () {
    final cart = CartModel.fromJson(<String, dynamic>{}).toEntity();
    expect(cart.items, isEmpty);
    expect(cart.summary.canCheckout, isFalse);
    expect(cart.summary.maxQtyPerOrder, 10);
    expect(cart.summary.total, 0);
  });
}
