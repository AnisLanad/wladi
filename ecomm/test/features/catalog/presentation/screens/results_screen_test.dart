import 'package:ecomm/app.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/domain/catalog_repository.dart';
import 'package:ecomm/features/catalog/domain/product_query.dart';

import '../../../../helpers/fake_catalog_repository.dart';
import '../../../../helpers/test_app.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

/// Comportements de l'écran Résultats en isolation (compteur, vide, erreur).
void main() {
  setUpAll(() {
    registerFallbackValue(const ProductQuery());
  });

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    CatalogRepository? repository,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final storage = MockTokenStorage();
    when(storage.read).thenAnswer((_) async => null);
    final container = ProviderContainer(
      overrides: await baseOverrides(
        tokenStorage: storage,
        catalogRepository: repository ?? FakeCatalogRepository(),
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
    return container;
  }

  Future<void> goToResults(
    WidgetTester tester,
    ProviderContainer container, {
    Map<String, String> query = const {},
  }) async {
    container
        .read(appRouterProvider)
        .goNamed(AppRoutes.searchResults, queryParameters: query);
    await tester.pumpAndSettle();
  }

  testWidgets('affiche "N résultats" avec le total renvoyé', (tester) async {
    final container = await pumpApp(tester);
    await goToResults(tester, container);

    expect(find.text('30 résultats'), findsOneWidget);
  });

  testWidgets(
    'etat vide avec "Effacer les filtres" quand un filtre est actif',
    (tester) async {
      final repository = MockCatalogRepository();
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
      when(
        () => repository.getFilters(
          category: any(named: 'category'),
          q: any(named: 'q'),
        ),
      ).thenAnswer(
        (_) async => const ProductFacets(minPrice: 0, maxPrice: 100),
      );
      when(
        repository.getCategories,
      ).thenAnswer((_) async => const CategoryCatalog());
      final container = await pumpApp(tester, repository: repository);

      await goToResults(tester, container, query: {'brand': 'inconnu'});

      expect(find.text('Aucun produit trouvé'), findsOneWidget);
      expect(find.text('Effacer les filtres'), findsOneWidget);

      await tester.tap(find.text('Effacer les filtres'));
      await tester.pumpAndSettle();

      expect(find.text('Filtrer'), findsOneWidget);
    },
  );

  testWidgets('etat d\'erreur avec bouton "Réessayer"', (tester) async {
    final container = await pumpApp(
      tester,
      repository: FakeCatalogRepository(error: const NetworkFailure()),
    );
    await goToResults(tester, container);

    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('le badge "Filtrer (n)" reflete le nombre de filtres actifs', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await goToResults(
      tester,
      container,
      query: {'brand': 'lacoste', 'in_stock': 'true'},
    );

    expect(find.text('Filtrer (2)'), findsOneWidget);
  });

  testWidgets('sans filtre, le bouton affiche juste "Filtrer"', (tester) async {
    final container = await pumpApp(tester);
    await goToResults(tester, container);

    expect(find.text('Filtrer'), findsOneWidget);
  });
}
