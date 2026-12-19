import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/cart/data/cart_repository_impl.dart';
import 'package:ecomm/features/cart/data/models/cart_models.dart';
import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:ecomm/features/cart/domain/cart_repository.dart';
import 'package:ecomm/features/cart/presentation/screens/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../cart_fixtures.dart';

class MockCartRepository extends Mock implements CartRepository {}

const _label = 'Essayer sur un mannequin';

void main() {
  late MockCartRepository repo;

  setUp(() {
    repo = MockCartRepository();
    registerFallbackValue(line('fallback'));
    when(() => repo.recommendations(any())).thenAnswer((_) async => []);
  });

  Future<void> pump(
    WidgetTester tester,
    Cart cart, {
    bool guest = false,
    VoidCallback? onTryOn,
    VoidCallback? onLogin,
  }) async {
    when(() => repo.fetch()).thenAnswer((_) async => cart);
    when(() => repo.mergeGuestCart()).thenAnswer((_) async => cart);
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
            onTryOn: onTryOn,
          ),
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
    await tester.pumpAndSettle();
  }

  group('bouton « Essayer sur un mannequin »', () {
    testWidgets('visible avec onTryOn et une ligne essayable', (t) async {
      var taps = 0;
      await pump(
        t,
        cartOf([line('a', tryonSlot: 'top'), line('b')]),
        onTryOn: () => taps++,
      );
      expect(find.text(_label), findsOneWidget);
      await t.tap(find.text(_label));
      expect(taps, 1);
    });

    testWidgets('masqué sans onTryOn (fonction désactivée)', (t) async {
      await pump(t, cartOf([line('a', tryonSlot: 'top')]));
      expect(find.text(_label), findsNothing);
    });

    testWidgets('masqué sans ligne essayable', (t) async {
      await pump(t, cartOf([line('a'), line('b')]), onTryOn: () {});
      expect(find.text(_label), findsNothing);
    });

    testWidgets('masqué si le seul article essayable est indisponible', (
      t,
    ) async {
      await pump(
        t,
        cartOf([
          line('a', tryonSlot: 'top', status: CartLineStatus.unavailable),
        ]),
        onTryOn: () {},
      );
      expect(find.text(_label), findsNothing);
    });

    testWidgets('invité : le bouton déclenche onLogin, pas onTryOn', (t) async {
      var login = 0;
      var tryOn = 0;
      await pump(
        t,
        cartOf([line('a', tryonSlot: 'shoes')]),
        guest: true,
        onTryOn: () => tryOn++,
        onLogin: () => login++,
      );
      await t.tap(find.text(_label));
      expect(login, 1);
      expect(tryOn, 0);
    });
  });

  group('CartLine.canTryOn et mapping tryon_slot', () {
    test('canTryOn : slot présent et ligne non indisponible', () {
      expect(line('a', tryonSlot: 'top').canTryOn, isTrue);
      expect(line('a').canTryOn, isFalse);
      expect(
        line(
          'a',
          tryonSlot: 'top',
          status: CartLineStatus.unavailable,
        ).canTryOn,
        isFalse,
      );
    });

    test('product.tryon_slot -> CartLine.tryonSlot', () {
      final entity = CartLineModel.fromJson(
        lineJson('p1', tryonSlot: 'full_body'),
      ).toEntity();
      expect(entity.tryonSlot, 'full_body');
      expect(entity.canTryOn, isTrue);
    });

    test('tryon_slot null ou absent -> non essayable', () {
      expect(
        CartLineModel.fromJson(lineJson('p1')).toEntity().tryonSlot,
        isNull,
      );
      final json = lineJson('p1');
      (json['product'] as Map<String, dynamic>).remove('tryon_slot');
      final entity = CartLineModel.fromJson(json).toEntity();
      expect(entity.tryonSlot, isNull);
      expect(entity.canTryOn, isFalse);
    });

    test('panier complet : slots conservés ligne par ligne', () {
      final cart = CartModel.fromJson(
        cartJson([
          lineJson('p1', id: 'l1', tryonSlot: 'top'),
          lineJson('p2', id: 'l2'),
        ]),
      ).toEntity();
      expect(cart.items.map((l) => l.tryonSlot), ['top', null]);
    });
  });
}
