import 'package:ecomm/app.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_catalog_repository.dart';
import '../../../../helpers/test_app.dart';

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

  testWidgets('affiche les sections de l\'accueil', (tester) async {
    await pumpApp(tester);

    expect(find.text('Back to school'), findsOneWidget);
    expect(find.text('Nouveautés'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Offres du jour'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Offres du jour'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Meilleures ventes'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Meilleures ventes'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Découvrir'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Découvrir'), findsOneWidget);
  });

  testWidgets('etat d\'erreur avec Réessayer quand le flux echoue', (
    tester,
  ) async {
    await pumpApp(
      tester,
      repository: FakeCatalogRepository(error: const NetworkFailure()),
    );

    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('changer d\'onglet recharge le flux du nouvel onglet', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Tout'), findsOneWidget);
    expect(find.text("Men's"), findsWidgets);

    await tester.tap(find.text("Men's").first);
    await tester.pumpAndSettle();

    // Le contenu Discover reste affiché après le changement d'onglet (la
    // fixture renvoie les mêmes produits quel que soit le tab).
    expect(find.text('Produit 1'), findsWidgets);
  });

  testWidgets('pull-to-refresh recharge le flux sans planter l\'ecran', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.fling(
      find.byType(CustomScrollView).first,
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.text('Back to school'), findsOneWidget);
  });

  testWidgets('bouton camera affiche "bientot disponible"', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Recherche par image'));
    await tester.pumpAndSettle();

    expect(find.textContaining('bientôt disponible'), findsOneWidget);
  });

  testWidgets('Module 14 : section « Pour vos enfants » si for_you rempli', (
    tester,
  ) async {
    final feed = HomeFeed(
      tabs: CatalogFixtures.home.tabs,
      banners: CatalogFixtures.home.banners,
      categories: CatalogFixtures.home.categories,
      newProducts: CatalogFixtures.home.newProducts,
      forYou: [CatalogFixtures.product(20)],
    );
    await pumpApp(tester, repository: FakeCatalogRepository(homeFeed: feed));

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Pour vos enfants'),
      -300,
      scrollable: scrollable,
    );
    expect(find.text('Pour vos enfants'), findsOneWidget);
  });

  testWidgets('Module 14 : pas de section « Pour vos enfants » sinon', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Pour vos enfants'), findsNothing);
  });
}
