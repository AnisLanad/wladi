import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/cart/data/cart_repository_impl.dart';
import 'package:ecomm/features/cart/domain/cart_repository.dart';
import 'package:ecomm/features/cart/presentation/screens/cart_screen.dart';
import 'package:ecomm/features/catalog/presentation/screens/product_detail_screen.dart';
import 'package:ecomm/features/profile/data/profile_repository_impl.dart';
import 'package:ecomm/features/profile/domain/profile_entities.dart';
import 'package:ecomm/features/profile/domain/profile_repository.dart';
import 'package:ecomm/features/profile/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';
import '../cart/cart_fixtures.dart';
import 'addresses_fixtures.dart';

class MockCartRepository extends Mock implements CartRepository {}

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  group('routes protégées du Module 6', () {
    test('/addresses et /checkout exigent une session', () {
      expect(AppRoutes.isProtected('/addresses'), isTrue);
      expect(AppRoutes.isProtected('/addresses/new'), isTrue);
      expect(AppRoutes.isProtected('/addresses/abc/edit'), isTrue);
      expect(AppRoutes.isProtected('/checkout/address'), isTrue);
      expect(AppRoutes.isProtected('/checkout/delivery'), isTrue);
    });

    test('un préfixe voisin n\'est pas protégé', () {
      expect(AppRoutes.isProtected('/addressesX'), isFalse);
      expect(AppRoutes.isProtected('/checkoutish'), isFalse);
    });

    test('chemins des routes nommées', () {
      expect(AppRoutes.path(AppRoutes.addresses), '/addresses');
      expect(AppRoutes.path(AppRoutes.addressNew), '/addresses/new');
      expect(AppRoutes.path(AppRoutes.addressEdit), '/addresses/:id/edit');
      expect(AppRoutes.path(AppRoutes.checkoutAddress), '/checkout/address');
      expect(AppRoutes.path(AppRoutes.checkoutDelivery), '/checkout/delivery');
    });
  });

  // « Mes adresses » est passé du Profil aux Paramètres au Module 9.
  group('SettingsScreen.onOpenAddresses', () {
    testWidgets('entrée « Mes adresses » appelle le callback', (t) async {
      final repo = MockProfileRepository();
      when(repo.preferences).thenAnswer((_) async => const UserPreferences());
      var opened = 0;
      await t.pumpWidget(
        ProviderScope(
          overrides: [profileRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: SettingsScreen(onOpenAddresses: () => opened++),
          ),
        ),
      );
      await t.pump();
      await t.tap(find.text('Mes adresses'));
      expect(opened, 1);
    });
  });

  group('CartScreen.onCheckout', () {
    testWidgets('transmet le sous-total des lignes cochées', (t) async {
      final repo = MockCartRepository();
      final cart = cartOf([line('a', quantity: 2), line('b', selected: false)]);
      when(() => repo.fetch()).thenAnswer((_) async => cart);
      when(() => repo.mergeGuestCart()).thenAnswer((_) async => cart);
      when(() => repo.recommendations(any())).thenAnswer((_) async => []);
      double? subtotal;
      t.view.physicalSize = const Size(440, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            authStatusProvider.overrideWithValue(AuthStatus.authenticated),
            cartRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) =>
                      CartScreen(onCheckout: (s) => subtotal = s),
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Commander (1)'));
      await t.pump();
      expect(subtotal, 2000);
      expect(find.text(CartScreen.comingSoonCheckout), findsNothing);
    });
  });

  group('ProductDetailScreen.deliveryLines', () {
    test('tarifs nationaux sans seuil', () {
      expect(ProductDetailScreen.deliveryLines(testShippingInfo), [
        'Domicile 600 DA · Bureau 400 DA · 2–4 jours ouvrés',
      ]);
    });

    test('avec seuil de livraison offerte', () {
      final info = ShippingInfo(
        home: opt(DeliveryMode.home),
        stopdesk: opt(DeliveryMode.stopdesk, fee: 400, days: '2-3'),
        freeDeliveryFrom: 8000,
      );
      final lines = ProductDetailScreen.deliveryLines(info);
      expect(lines, hasLength(2));
      expect(lines.last, 'Livraison offerte dès 8000 DA');
    });
  });
}
