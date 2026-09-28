import 'package:ecomm/app.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_catalog_repository.dart';
import '../../../helpers/test_app.dart';

/// Parcours de fumée des écrans du catalogue avec un dépôt en mémoire :
/// rendu sans débordement, navigation entre écrans.
void main() {
  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    FakeCatalogRepository? repository,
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

  testWidgets('accueil : sections et flux Discover', (tester) async {
    await pumpApp(tester);
    expect(find.text('Back to school'), findsOneWidget);
    expect(find.text('Catégories'), findsWidgets);
    expect(find.text('Nouveautés'), findsOneWidget);
    expect(find.text('Produit 1'), findsWidgets);
  });

  testWidgets('accueil hors ligne : etat d erreur avec reessayer', (
    tester,
  ) async {
    await pumpApp(
      tester,
      repository: FakeCatalogRepository(error: const NetworkFailure()),
    );
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('categories : bandeau promo, sidebar et sous-categories', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Catégories').last);
    await tester.pumpAndSettle();
    expect(find.text('Back to school discount'), findsOneWidget);
    expect(find.text('Marques'), findsOneWidget);
    expect(find.text('Polos'), findsOneWidget);
  });

  testWidgets('resultats : compteur, filtres et tri', (tester) async {
    final container = await pumpApp(tester);
    container
        .read(appRouterProvider)
        .goNamed(
          AppRoutes.searchResults,
          queryParameters: {'q': 'polo', 'brand': 'lacoste'},
        );
    await tester.pumpAndSettle();

    expect(find.text('30 résultats'), findsOneWidget);
    expect(find.text('Filtrer (1)'), findsOneWidget);

    await tester.tap(find.text('Filtrer (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Appliquer les filtres'), findsOneWidget);
    await tester.tap(find.text('Appliquer les filtres'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trier'));
    await tester.pumpAndSettle();
    expect(find.text('Prix croissant'), findsOneWidget);
  });

  testWidgets('detail produit : options, prix de variante, barre sticky', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container
        .read(appRouterProvider)
        .pushNamed(
          AppRoutes.productDetail,
          pathParameters: {'slug': 'produit-2'},
        );
    await tester.pumpAndSettle();

    expect(find.text('Produit 2'), findsWidgets);
    expect(find.text('Disponible'), findsOneWidget);
    expect(find.text('Ajouter au panier'), findsOneWidget);

    await tester.tap(find.text('M'));
    await tester.tap(find.byTooltip('Noir'));
    await tester.pumpAndSettle();
    expect(find.text('Plus que 4 en stock'), findsOneWidget);
  });

  testWidgets('recherche : suggestions apres saisie', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Recherche').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pol');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Rechercher « pol »'), findsOneWidget);
  });
}
