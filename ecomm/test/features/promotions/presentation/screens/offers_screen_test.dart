import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/promotions/domain/promotion_entities.dart';
import 'package:ecomm/features/promotions/domain/promotions_repository.dart';
import 'package:ecomm/features/promotions/data/promotions_repository_impl.dart';
import 'package:ecomm/features/promotions/presentation/screens/offers_screen.dart';
import 'package:ecomm/features/promotions/presentation/widgets/coupon_ticket.dart';
import 'package:ecomm/shared/widgets/loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class MockPromotionsRepository extends Mock implements PromotionsRepository {}

const tee = Product(id: 'p1', slug: 'tee', name: 'Tee', price: 700);

const feed = OffersFeed(
  promotions: [
    PromotionOffer(
      id: 3,
      name: 'Summer sale',
      description: '30% OFF',
      label: '-30%',
      productCount: 12,
      products: [tee],
    ),
  ],
  coupons: [
    PublicCoupon(code: 'BACK2SCHOOL', name: 'Back to school', value: 10),
  ],
);

void main() {
  late MockPromotionsRepository repo;
  PromotionOffer? viewed;
  var shopNow = 0;
  List<Product>? built;

  setUpAll(() => initializeDateFormatting('fr'));

  setUp(() {
    repo = MockPromotionsRepository();
    viewed = null;
    shopNow = 0;
    built = null;
  });

  Future<void> pump(WidgetTester tester, {bool withShopNow = true}) async {
    tester.view.physicalSize = const Size(440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => OffersScreen(
            productsBuilder: (products) {
              built = products;
              return Text('carrousel ${products.length}');
            },
            onViewAll: (promotion) => viewed = promotion,
            onShopNow: withShopNow ? () => shopNow++ : null,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [promotionsRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pump();
  }

  testWidgets('chargement puis codes promo et promotions', (tester) async {
    final completer = Completer<OffersFeed>();
    when(() => repo.offers()).thenAnswer((_) => completer.future);
    await pump(tester);
    expect(find.byType(Loader), findsOneWidget);
    completer.complete(feed);
    await tester.pumpAndSettle();
    expect(find.text('Offres'), findsOneWidget);
    expect(find.text('Codes promo'), findsOneWidget);
    expect(find.byType(CouponTicket), findsOneWidget);
    expect(find.text('BACK2SCHOOL'), findsOneWidget);
    expect(find.text('Summer sale'), findsOneWidget);
    expect(find.text('-30%'), findsOneWidget);
    expect(find.textContaining('30% OFF'), findsOneWidget);
    expect(find.text('Voir tout (12)'), findsOneWidget);
    expect(find.text('carrousel 1'), findsOneWidget);
    expect(built, [tee]);
  });

  testWidgets('« Voir tout » appelle onViewAll avec la promotion', (
    tester,
  ) async {
    when(() => repo.offers()).thenAnswer((_) async => feed);
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir tout (12)'));
    expect(viewed?.id, 3);
  });

  testWidgets('promotion sans produit : pas de carrousel', (tester) async {
    when(() => repo.offers()).thenAnswer(
      (_) async => const OffersFeed(
        promotions: [PromotionOffer(id: 1, name: 'Vide')],
      ),
    );
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Vide'), findsOneWidget);
    expect(find.text('Codes promo'), findsNothing);
    expect(built, isNull);
  });

  testWidgets('état vide avec action « Continuer mes achats »', (
    tester,
  ) async {
    when(() => repo.offers()).thenAnswer((_) async => const OffersFeed());
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Aucune offre en ce moment'), findsOneWidget);
    await tester.tap(find.text('Continuer mes achats'));
    expect(shopNow, 1);
  });

  testWidgets('état vide sans onShopNow : pas de bouton', (tester) async {
    when(() => repo.offers()).thenAnswer((_) async => const OffersFeed());
    await pump(tester, withShopNow: false);
    await tester.pumpAndSettle();
    expect(find.text('Continuer mes achats'), findsNothing);
  });

  testWidgets('erreur puis « Réessayer »', (tester) async {
    var calls = 0;
    when(() => repo.offers()).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const NetworkFailure();
      return feed;
    });
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Summer sale'), findsOneWidget);
    expect(calls, 2);
  });
}
