import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/cart/data/cart_repository_impl.dart';
import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:ecomm/features/cart/domain/cart_repository.dart';
import 'package:ecomm/features/cart/presentation/cart_actions.dart';
import 'package:ecomm/features/cart/presentation/screens/cart_screen.dart';
import 'package:ecomm/features/cart/presentation/widgets/added_to_cart_sheet.dart';
import 'package:ecomm/features/cart/presentation/widgets/cart_line_card.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:ecomm/shared/widgets/guest_login_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../cart_fixtures.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late MockCartRepository repo;

  setUp(() {
    repo = MockCartRepository();
    registerFallbackValue(line('fallback'));
    when(() => repo.recommendations(any())).thenAnswer((_) async => []);
  });

  Future<void> pump(
    WidgetTester tester, {
    bool guest = false,
    VoidCallback? onLogin,
    ProductCardBuilder? cardBuilder,
  }) async {
    tester.view.physicalSize = const Size(440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => CartScreen(
            isGuest: guest,
            onLogin: onLogin,
            productCardBuilder: cardBuilder,
          ),
        ),
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (_, _) => const Scaffold(body: Text('Accueil page')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWithValue(
            guest ? AuthStatus.unauthenticated : AuthStatus.authenticated,
          ),
          cartRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
  }

  void stubCart(Cart cart) {
    when(() => repo.fetch()).thenAnswer((_) async => cart);
    when(() => repo.mergeGuestCart()).thenAnswer((_) async => cart);
  }

  testWidgets('chargement : squelette sans texte de panier', (t) async {
    final gate = Completer<Cart>();
    when(() => repo.mergeGuestCart()).thenAnswer((_) => gate.future);
    await pump(t);
    await t.pump();
    expect(find.text('Panier'), findsOneWidget);
    expect(find.byType(CartLineCard), findsNothing);
    gate.complete(Cart.empty);
    await t.pumpAndSettle();
  });

  testWidgets('vide : message et CTA vers l\'accueil', (t) async {
    stubCart(Cart.empty);
    await pump(t);
    await t.pumpAndSettle();
    expect(find.text('Votre panier est vide'), findsOneWidget);
    expect(find.textContaining('Commander'), findsNothing);
    await t.tap(find.text('Découvrir les produits'));
    await t.pumpAndSettle();
    expect(find.text('Accueil page'), findsOneWidget);
  });

  testWidgets('erreur : message et retry recharge', (t) async {
    var calls = 0;
    when(() => repo.mergeGuestCart()).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const NetworkFailure();
      return cartOf([line('a')]);
    });
    await pump(t);
    await t.pumpAndSettle();
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    await t.tap(find.text('Réessayer'));
    await t.pumpAndSettle();
    expect(find.byType(CartLineCard), findsOneWidget);
    expect(find.text('Vous êtes hors ligne'), findsNothing);
  });

  testWidgets('succès : titre Panier (n), lignes, total et Commander (n)', (
    t,
  ) async {
    stubCart(
      cartOf([
        line('a', quantity: 2, unitPrice: 1000, compareAtPrice: 1500),
        line('b', unitPrice: 500),
        line('c', unitPrice: 300, selected: false),
      ]),
    );
    await pump(t);
    await t.pumpAndSettle();
    expect(find.text('Panier (3)'), findsOneWidget);
    expect(find.byType(CartLineCard), findsNWidgets(3));
    expect(find.text('Tout'), findsOneWidget);
    expect(find.text('Commander (2)'), findsOneWidget);
    expect(find.textContaining('2500.00'), findsOneWidget);
    expect(find.textContaining('Économie'), findsOneWidget);
    final button = t.widget<AppButton>(
      find.widgetWithText(AppButton, 'Commander (2)'),
    );
    expect(button.onPressed, isNotNull);
    expect(t.takeException(), isNull);
  });

  testWidgets('lignes bloquantes : messages, bouton désactivé', (t) async {
    stubCart(
      cartOf([
        line('a', status: CartLineStatus.unavailable),
        line('b', status: CartLineStatus.outOfStock),
      ]),
    );
    await pump(t);
    await t.pumpAndSettle();
    expect(find.text('Plus disponible'), findsOneWidget);
    expect(find.text('Rupture de stock'), findsOneWidget);
    expect(
      find.text('2 articles sélectionnés ne peuvent pas être commandés.'),
      findsOneWidget,
    );
    final button = t.widget<AppButton>(
      find.widgetWithText(AppButton, 'Commander (2)'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('un seul article bloquant : message au singulier', (t) async {
    stubCart(cartOf([line('a'), line('b', status: CartLineStatus.outOfStock)]));
    await pump(t);
    await t.pumpAndSettle();
    expect(
      find.text('Un article sélectionné ne peut pas être commandé.'),
      findsOneWidget,
    );
  });

  testWidgets('interaction : « + » met à jour quantité et total', (t) async {
    stubCart(cartOf([line('a', quantity: 1, unitPrice: 1000)]));
    when(() => repo.updateQuantity(any(), 2)).thenAnswer(
      (_) async => cartOf([line('a', quantity: 2, unitPrice: 1000)]),
    );
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Augmenter la quantité'));
    await t.pumpAndSettle();
    verify(() => repo.updateQuantity(any(), 2)).called(1);
    expect(find.textContaining('2000.00'), findsWidgets);
  });

  testWidgets('échec de quantité : rollback et snackbar', (t) async {
    stubCart(cartOf([line('a', quantity: 1)]));
    when(() => repo.updateQuantity(any(), 2)).thenAnswer(
      (_) async => throw const BusinessFailure(
        'Stock insuffisant : 1 disponible(s).',
        code: 'INSUFFICIENT_STOCK',
      ),
    );
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Augmenter la quantité'));
    await t.pumpAndSettle();
    expect(find.text('Stock insuffisant : 1 disponible(s).'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('retirer une ligne', (t) async {
    stubCart(cartOf([line('a'), line('b')]));
    when(() => repo.remove(any())).thenAnswer((_) async => cartOf([line('b')]));
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Retirer du panier').first);
    await t.pumpAndSettle();
    expect(find.byType(CartLineCard), findsOneWidget);
    expect(find.text('Panier (1)'), findsOneWidget);
  });

  testWidgets('« Tout » décoche puis Commander (0) désactivé', (t) async {
    stubCart(cartOf([line('a'), line('b')]));
    when(() => repo.selectAll(false)).thenAnswer(
      (_) async =>
          cartOf([line('a', selected: false), line('b', selected: false)]),
    );
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.text('Tout'));
    await t.pumpAndSettle();
    verify(() => repo.selectAll(false)).called(1);
    expect(find.text('Commander (0)'), findsOneWidget);
    final button = t.widget<AppButton>(
      find.widgetWithText(AppButton, 'Commander (0)'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('connecté : Commander affiche l\'écran à venir', (t) async {
    stubCart(cartOf([line('a')]));
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.text('Commander (1)'));
    await t.pump();
    expect(find.text(CartScreen.comingSoonCheckout), findsOneWidget);
  });

  testWidgets('invité : bandeau, Commander déclenche onLogin', (t) async {
    var login = 0;
    stubCart(cartOf([line('a')]));
    await pump(t, guest: true, onLogin: () => login++);
    await t.pumpAndSettle();
    expect(find.byType(GuestLoginBanner), findsOneWidget);
    await t.tap(find.text('Commander (1)'));
    await t.pump();
    expect(login, 1);
    await t.tap(find.byType(GuestLoginBanner));
    expect(login, 2);
  });

  testWidgets('connecté : pas de bandeau invité', (t) async {
    stubCart(Cart.empty);
    await pump(t);
    await t.pumpAndSettle();
    expect(find.byType(GuestLoginBanner), findsNothing);
  });

  testWidgets('« Vous aimerez aussi » via productCardBuilder', (t) async {
    stubCart(cartOf([line('a')]));
    when(() => repo.recommendations(['a'])).thenAnswer(
      (_) async => [
        Product(id: 'r1', slug: 'r1', name: 'Reco 1', price: 100),
        Product(id: 'r2', slug: 'r2', name: 'Reco 2', price: 200),
      ],
    );
    await pump(
      t,
      cardBuilder: (p) => Container(
        key: ValueKey('reco-${p.id}'),
        alignment: Alignment.center,
        child: Text(p.name),
      ),
    );
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Vous aimerez aussi'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Vous aimerez aussi'), findsOneWidget);
    expect(find.text('Reco 1'), findsOneWidget);
    expect(find.text('Reco 2'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('sans recommandations : section absente', (t) async {
    stubCart(cartOf([line('a')]));
    await pump(t, cardBuilder: (p) => Text(p.name));
    await t.pumpAndSettle();
    expect(find.text('Vous aimerez aussi'), findsNothing);
  });

  group('addToCart', () {
    Future<void> pumpAction(
      WidgetTester t, {
      required Future<bool> Function(BuildContext, WidgetRef) run,
      required void Function(bool) onResult,
    }) async {
      t.view.physicalSize = const Size(440, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: Consumer(
                builder: (context, ref, _) => TextButton(
                  onPressed: () async => onResult(await run(context, ref)),
                  child: const Text('add'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/cart',
            name: 'cart',
            builder: (_, _) => const Scaffold(body: Text('Panier page')),
          ),
        ],
      );
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            authStatusProvider.overrideWithValue(AuthStatus.unauthenticated),
            cartRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('succès : ouvre le bottom-sheet, « Voir le panier » navigue', (
      t,
    ) async {
      when(() => repo.fetch()).thenAnswer((_) async => Cart.empty);
      when(
        () => repo.add(productId: 'a', variantId: 3, quantity: 2),
      ).thenAnswer(
        (_) async =>
            cartOf([line('a', variantId: 3, quantity: 2, name: 'Veste')]),
      );
      bool? result;
      await pumpAction(
        t,
        run: (c, r) =>
            addToCart(c, r, productId: 'a', variantId: 3, quantity: 2),
        onResult: (v) => result = v,
      );
      await t.tap(find.text('add'));
      await t.pumpAndSettle();
      expect(find.byType(AddedToCartSheet), findsOneWidget);
      expect(find.text('Veste'), findsOneWidget);
      await t.tap(find.text('Voir le panier'));
      await t.pumpAndSettle();
      expect(find.text('Panier page'), findsOneWidget);
      expect(result, isTrue);
    });

    testWidgets('refus du serveur : snackbar, pas de bottom-sheet', (t) async {
      when(() => repo.fetch()).thenAnswer((_) async => Cart.empty);
      when(
        () => repo.add(productId: 'a', variantId: null, quantity: 1),
      ).thenAnswer(
        (_) async => throw const BusinessFailure(
          'Ce produit est en rupture de stock.',
          code: 'OUT_OF_STOCK',
        ),
      );
      bool? result;
      await pumpAction(
        t,
        run: (c, r) => addToCart(c, r, productId: 'a'),
        onResult: (v) => result = v,
      );
      await t.tap(find.text('add'));
      await t.pumpAndSettle();
      expect(result, isFalse);
      expect(find.byType(AddedToCartSheet), findsNothing);
      expect(find.text('Ce produit est en rupture de stock.'), findsOneWidget);
    });
  });
}
