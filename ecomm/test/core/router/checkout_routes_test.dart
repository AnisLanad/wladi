import 'package:ecomm/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('routes du checkout (Module 7)', () {
    test('chemins déclarés', () {
      expect(AppRoutes.path(AppRoutes.checkoutSummary), '/checkout/summary');
      expect(
        AppRoutes.path(AppRoutes.checkoutNewAddress),
        '/checkout/address/new',
      );
      expect(AppRoutes.path(AppRoutes.checkoutPlaced), '/checkout/placed/:id');
      expect(AppRoutes.path(AppRoutes.orderReceipt), '/orders/:id/receipt');
    });

    test('noms de routes uniques', () {
      expect(AppRoutes.checkoutSummary, 'checkout-summary');
      expect(AppRoutes.checkoutPlaced, 'checkout-placed');
      expect(AppRoutes.orderReceipt, 'order-receipt');
    });

    test('/orders (et sous-routes) protégé pour les invités', () {
      expect(AppRoutes.isProtected('/orders'), isTrue);
      expect(AppRoutes.isProtected('/orders/42/receipt'), isTrue);
    });

    test('les étapes du checkout sont protégées', () {
      expect(AppRoutes.isProtected('/checkout/summary'), isTrue);
      expect(AppRoutes.isProtected('/checkout/placed/42'), isTrue);
    });

    test('le panier reste public', () {
      expect(AppRoutes.isProtected('/cart'), isFalse);
    });
  });
}
