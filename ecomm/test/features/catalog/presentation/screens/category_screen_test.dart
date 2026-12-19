import 'package:ecomm/app.dart';
import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_catalog_repository.dart';
import '../../../../helpers/test_app.dart';

void main() {
  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final storage = MockTokenStorage();
    when(storage.read).thenAnswer((_) async => null);
    final container = ProviderContainer(
      overrides: await baseOverrides(
        tokenStorage: storage,
        catalogRepository: FakeCatalogRepository(),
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
    container.read(appRouterProvider).goNamed(AppRoutes.category);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'affiche le bandeau promo et la sidebar (racine active en premier)',
    (tester) async {
      await pumpApp(tester);

      expect(find.text('Back to school discount'), findsOneWidget);
      expect(find.text('Marques'), findsOneWidget);
      expect(find.text('Nouveautés'), findsOneWidget);
      // Sous-catégorie de la racine active ("Men's") visible d'entrée.
      expect(find.text('Polos'), findsOneWidget);
    },
  );

  testWidgets('taper une sous-categorie ouvre les resultats filtres', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    await tester.tap(find.text('Polos'));
    await tester.pumpAndSettle();

    expect(find.text('30 résultats'), findsOneWidget);
    final location = container
        .read(appRouterProvider)
        .routerDelegate
        .currentConfiguration
        .uri
        .toString();
    expect(location, contains('category=mens-polos'));
  });

  testWidgets('"Nouveautés" ouvre les resultats tries par date', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    await tester.tap(find.text('Nouveautés'));
    await tester.pumpAndSettle();

    expect(find.text('30 résultats'), findsOneWidget);
    final location = container
        .read(appRouterProvider)
        .routerDelegate
        .currentConfiguration
        .uri
        .toString();
    expect(location, contains('sort=newest'));
  });

  testWidgets('"Marques" ouvre l\'ecran des marques', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Marques'));
    await tester.pumpAndSettle();

    expect(find.text('Lacoste'), findsOneWidget);
  });
}
