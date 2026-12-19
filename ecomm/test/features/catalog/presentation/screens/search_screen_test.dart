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
  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    Map<String, Object> preferences = const {},
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final storage = MockTokenStorage();
    when(storage.read).thenAnswer((_) async => null);
    final container = ProviderContainer(
      overrides: await baseOverrides(
        tokenStorage: storage,
        catalogRepository: FakeCatalogRepository(),
        preferences: preferences,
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
    container.read(appRouterProvider).goNamed(AppRoutes.search);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('affiche l\'historique local et "Decouvrir"', (tester) async {
    await pumpApp(
      tester,
      preferences: {
        'catalog.search_history': ['jean'],
      },
    );

    expect(find.text('Recherches récentes'), findsOneWidget);
    expect(find.text('jean'), findsOneWidget);
    expect(find.text('Découvrir'), findsOneWidget);
  });

  testWidgets('affiche les suggestions apres une saisie (debounce)', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextField), 'pol');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Rechercher « pol »'), findsOneWidget);
    expect(find.text('Catégories'), findsWidgets);
    expect(find.text('Polos'), findsWidgets);
  });

  testWidgets(
    'valider la recherche ouvre les resultats et l\'ajoute a l\'historique',
    (tester) async {
      final container = await pumpApp(tester);

      await tester.enterText(find.byType(TextField), 'polo');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('30 résultats'), findsOneWidget);
      final location = container
          .read(appRouterProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .toString();
      expect(location, contains('q=polo'));
    },
  );

  testWidgets('taper une entree de l\'historique relance la recherche', (
    tester,
  ) async {
    await pumpApp(
      tester,
      preferences: {
        'catalog.search_history': ['jean'],
      },
    );

    await tester.tap(find.text('jean'));
    await tester.pumpAndSettle();

    expect(find.text('30 résultats'), findsOneWidget);
  });
}
