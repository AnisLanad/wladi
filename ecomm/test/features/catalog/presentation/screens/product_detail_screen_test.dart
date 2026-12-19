import 'package:ecomm/app.dart';
import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/domain/catalog_repository.dart';
import 'package:ecomm/features/catalog/domain/product_query.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:ecomm/shared/widgets/selectable_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_catalog_repository.dart';
import '../../../../helpers/test_app.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const ProductQuery());
  });

  Future<ProviderContainer> pumpDetail(
    WidgetTester tester,
    ProductDetail detail,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final storage = MockTokenStorage();
    when(storage.read).thenAnswer((_) async => null);
    final repository = MockCatalogRepository();
    when(() => repository.getProduct(any())).thenAnswer((_) async => detail);
    when(
      () => repository.getProducts(
        any(),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async =>
          const PageResult<Product>(items: [], page: 1, limit: 20, total: 0),
    );
    final container = ProviderContainer(
      overrides: await baseOverrides(
        tokenStorage: storage,
        catalogRepository: repository,
      ),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const LajouziApp(),
      ),
    );
    await tester.pumpAndSettle();
    container
        .read(appRouterProvider)
        .pushNamed(
          AppRoutes.productDetail,
          pathParameters: {'slug': detail.summary.slug},
        );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('produit en rupture de stock : bouton desactive', (tester) async {
    final detail = ProductDetail(
      summary: Product(
        id: 'p1',
        slug: 'rupture',
        name: 'Produit rupture',
        price: 1000,
        stockStatus: StockStatus.outOfStock,
      ),
      stock: 0,
    );
    await pumpDetail(tester, detail);

    expect(find.text('Rupture de stock'), findsWidgets);
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.onPressed, isNull);
  });

  testWidgets(
    'produit en precommande : delai affiche et bouton "Précommander"',
    (tester) async {
      final detail = ProductDetail(
        summary: Product(
          id: 'p1',
          slug: 'precommande',
          name: 'Produit precommande',
          price: 1000,
          stockStatus: StockStatus.backorder,
        ),
        stock: 0,
        allowBackorder: true,
        backorderLeadTime: 10,
      );
      await pumpDetail(tester, detail);

      expect(find.text('Précommande, délai 10 j'), findsOneWidget);
      expect(find.text('Précommander'), findsOneWidget);
      final button = tester.widget<AppButton>(find.byType(AppButton));
      expect(button.onPressed, isNotNull);
    },
  );

  testWidgets(
    'selection taille/couleur met a jour le prix et le stock affiches',
    (tester) async {
      final detail = CatalogFixtures.detail;
      await pumpDetail(tester, detail);

      expect(find.text('Disponible'), findsOneWidget);

      await tester.tap(find.text('M'));
      await tester.tap(find.byTooltip('Noir'));
      await tester.pumpAndSettle();

      // Variante M/Noir : prix 3700, stock 4 (<=5 -> "Plus que 4 en stock").
      expect(find.textContaining('3700'), findsWidgets);
      expect(find.text('Plus que 4 en stock'), findsOneWidget);
    },
  );

  testWidgets(
    'une couleur sans aucun stock disponible reste desactivee dans le selecteur',
    (tester) async {
      // Fixture : « Blanc » n'a de stock pour aucune taille (variants 2 et 4
      // à 0). Le sélecteur doit donc la désactiver d'emblée (jamais
      // sélectionnable), conformément à `ProductDetail.isColorAvailable`.
      final detail = CatalogFixtures.detail;
      await pumpDetail(tester, detail);

      final swatch = tester.widget<ColorSwatchDot>(
        find.byWidgetPredicate((w) => w is ColorSwatchDot && w.name == 'Blanc'),
      );
      expect(swatch.enabled, isFalse);

      await tester.tap(find.byTooltip('Blanc'), warnIfMissed: false);
      await tester.pumpAndSettle();

      // Le tap sur une pastille désactivée ne change pas la sélection.
      expect(find.text('Indisponible dans cette combinaison'), findsNothing);
    },
  );

  testWidgets('la quantite est plafonnee au stock de la variante choisie', (
    tester,
  ) async {
    final detail = CatalogFixtures.detail;
    await pumpDetail(tester, detail);

    await tester.tap(find.text('M'));
    await tester.tap(find.byTooltip('Noir'));
    await tester.pumpAndSettle();

    // Stock de la variante M/Noir : 4.
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byTooltip('Augmenter la quantité'));
      await tester.pumpAndSettle();
    }

    expect(find.text('4'), findsOneWidget);
  });
}
