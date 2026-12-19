import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/addresses/data/addresses_repository_impl.dart';
import 'package:ecomm/features/addresses/domain/addresses_repository.dart';
import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:ecomm/features/addresses/presentation/screens/delivery_screen.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/checkout/data/checkout_repository_impl.dart';
import 'package:ecomm/features/checkout/presentation/widgets/payment_methods_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../addresses/addresses_fixtures.dart';
import '../../checkout_fixtures.dart';

class MockAddressesRepository extends Mock implements AddressesRepository {}

class MockShippingRepository extends Mock implements ShippingRepository {}

/// `DeliveryScreen.paymentSection` : la section paiement du Module 7 est
/// injectée sous les modes de livraison, et absente sinon.
void main() {
  late MockAddressesRepository addresses;
  late MockShippingRepository shipping;
  late MockCheckoutRepository checkout;

  setUp(() {
    addresses = MockAddressesRepository();
    shipping = MockShippingRepository();
    checkout = MockCheckoutRepository();
    when(
      () => addresses.addresses(),
    ).thenAnswer((_) async => [addr('a', isDefault: true)]);
    when(
      () => shipping.quote(any(), subtotal: any(named: 'subtotal')),
    ).thenAnswer((_) async => quoteOf());
    when(
      () => shipping.stopdesks(any()),
    ).thenAnswer((_) async => const StopdeskList(items: [], available: false));
    when(
      () => checkout.paymentOptions(),
    ).thenAnswer((_) async => paymentOptions());
  });

  Future<void> pump(WidgetTester tester, {Widget? section}) async {
    tester.view.physicalSize = const Size(440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              DeliveryScreen(subtotal: 3000, paymentSection: section),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWithValue(AuthStatus.authenticated),
          addressesRepositoryProvider.overrideWithValue(addresses),
          shippingRepositoryProvider.overrideWithValue(shipping),
          checkoutRepositoryProvider.overrideWithValue(checkout),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('section paiement injectée sous la livraison', (tester) async {
    await pump(tester, section: const PaymentMethodsSection());
    expect(find.text('Livraison à domicile'), findsOneWidget);
    expect(find.text('Moyens de paiement'), findsOneWidget);
    expect(find.text('Paiement à la livraison'), findsOneWidget);
    expect(find.text('Paiement par reçu'), findsOneWidget);
  });

  testWidgets('sans paymentSection : aucune section paiement', (tester) async {
    await pump(tester);
    expect(find.text('Livraison à domicile'), findsOneWidget);
    expect(find.text('Moyens de paiement'), findsNothing);
    verifyNever(() => checkout.paymentOptions());
  });
}
