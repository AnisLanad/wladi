import 'package:ecomm/app.dart';
import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/domain/catalog_repository.dart';
import 'package:ecomm/features/catalog/domain/product_query.dart';
import 'package:ecomm/features/reviews/data/reviews_repository_impl.dart';
import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:ecomm/features/reviews/presentation/screens/product_reviews_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../reviews_fixtures.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const ProductQuery());
    registerReviewFallbacks();
  });

  testWidgets(
    'détail produit : section avis du module, « Voir tout » ouvre la liste',
    (tester) async {
      tester.view.physicalSize = const Size(1170, 4000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final detail = ProductDetail(
        summary: Product(
          id: 'p1',
          slug: 'robe',
          name: 'Robe rouge',
          price: 3500,
          ratingAvg: 1,
          ratingCount: 99,
        ),
        stock: 5,
      );
      final storage = MockTokenStorage();
      when(storage.read).thenAnswer((_) async => null);
      final catalog = MockCatalogRepository();
      when(() => catalog.getProduct(any())).thenAnswer((_) async => detail);
      when(
        () => catalog.getProducts(
          any(),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => const PageResult<Product>(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
        ),
      );
      final reviews = MockReviewsRepository();
      when(
        () => reviews.reviews(
          any(),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => reviewPage(
          [review(id: 1), review(id: 2)],
          summary: const RatingSummary(
            average: 4.5,
            count: 2,
            distribution: {5: 1, 4: 1},
          ),
        ),
      );
      final container = ProviderContainer(
        overrides: [
          ...await baseOverrides(
            tokenStorage: storage,
            catalogRepository: catalog,
          ),
          reviewsRepositoryProvider.overrideWithValue(reviews),
        ],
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
            pathParameters: {'slug': 'robe'},
          );
      await tester.pumpAndSettle();

      // Les valeurs du module remplacent celles du catalogue (99 avis / 1.0).
      expect(find.text('Avis clients (2)'), findsOneWidget);
      expect(find.text('4.5/5'), findsOneWidget);
      expect(find.text('Amira K.'), findsWidgets);

      await tester.ensureVisible(find.text('Voir tout'));
      await tester.tap(find.text('Voir tout'));
      await tester.pumpAndSettle();
      final screen = tester.widget<ProductReviewsScreen>(
        find.byType(ProductReviewsScreen),
      );
      expect(screen.productId, 'p1');
      expect(screen.productName, 'Robe rouge');
    },
  );
}
