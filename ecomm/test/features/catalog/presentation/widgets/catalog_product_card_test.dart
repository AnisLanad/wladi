import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/presentation/widgets/catalog_product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Teste `CatalogProductCard` (adaptation d'un `Product` vers `ProductCard`)
/// dans un vrai `GoRouter` minimal, pour vérifier la navigation `onTap`.
void main() {
  Product product({
    double price = 3500,
    double? compareAtPrice,
    int discountPercent = 0,
    StockStatus status = StockStatus.inStock,
    bool isFavorite = false,
  }) => Product(
    id: 'p1',
    slug: 'polo-noir',
    name: 'Polo noir',
    category: const Category(id: 1, name: 'Polos', slug: 'polos'),
    price: price,
    compareAtPrice: compareAtPrice,
    discountPercent: discountPercent,
    ratingAvg: 4.5,
    ratingCount: 12,
    soldCount: 120,
    stockStatus: status,
    isFavorite: isFavorite,
  );

  late GoRouter router;
  String? pushedSlug;

  Future<void> pump(WidgetTester tester, Product product) async {
    router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          // Largeur bornée comme dans une grille / un carrousel réel
          // (`CatalogProductCard` n'impose pas sa propre largeur).
          builder: (context, state) => Scaffold(
            body: SizedBox(
              width: 180,
              child: CatalogProductCard(product: product),
            ),
          ),
        ),
        GoRoute(
          path: '/product/:slug',
          name: 'product',
          builder: (context, state) {
            pushedSlug = state.pathParameters['slug'];
            return const Scaffold(body: Text('Détail'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => pushedSlug = null);

  testWidgets('affiche le badge de remise et le prix barré en promotion', (
    tester,
  ) async {
    await pump(
      tester,
      product(price: 3500, compareAtPrice: 3900, discountPercent: 10),
    );

    expect(find.text('-10%'), findsOneWidget);
    expect(find.textContaining('3900'), findsOneWidget);
  });

  testWidgets('pas de badge ni de prix barré sans promotion', (tester) async {
    await pump(tester, product());

    expect(find.textContaining('-10%'), findsNothing);
  });

  testWidgets('affiche ventes et note', (tester) async {
    await pump(tester, product());

    expect(find.textContaining('+120 vendus'), findsOneWidget);
    expect(find.textContaining('(12)'), findsOneWidget);
  });

  testWidgets('rupture de stock : bandeau visible', (tester) async {
    await pump(tester, product(status: StockStatus.outOfStock));

    expect(find.text('Rupture de stock'), findsOneWidget);
  });

  testWidgets('tap ouvre le detail du produit (slug)', (tester) async {
    await pump(tester, product());

    await tester.tap(find.text('Polo noir'));
    await tester.pumpAndSettle();

    expect(pushedSlug, 'polo-noir');
  });
}
