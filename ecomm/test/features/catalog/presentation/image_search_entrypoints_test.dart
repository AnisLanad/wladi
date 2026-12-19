import 'package:ecomm/app.dart';
import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/catalog/domain/image_search.dart';
import 'package:ecomm/features/catalog/presentation/screens/image_search_screen.dart';
import 'package:ecomm/features/catalog/presentation/widgets/catalog_header.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_image_search_repository.dart';
import '../../../helpers/test_app.dart';

/// Points d'entrée de la recherche par image (Module 16) : icône caméra des
/// barres de recherche et bouton de l'écran Recherche.
void main() {
  group('CatalogSearchBar', () {
    testWidgets('icône caméra seulement si onImageSearch est fourni', (
      tester,
    ) async {
      await tester.pumpThemed(const CatalogSearchBar());
      expect(find.byTooltip('Recherche par image'), findsNothing);
      expect(find.byIcon(Icons.photo_camera_outlined), findsNothing);

      var taps = 0;
      await tester.pumpThemed(CatalogSearchBar(onImageSearch: () => taps++));
      expect(find.byTooltip('Recherche par image'), findsOneWidget);
      await tester.tap(find.byTooltip('Recherche par image'));
      expect(taps, 1);
    });

    testWidgets('CatalogHeader : caméra masquée sans onImageSearch', (
      tester,
    ) async {
      Widget header({VoidCallback? onImageSearch}) => CatalogHeader(
        onFavorites: () {},
        onNotifications: () {},
        onSearch: () {},
        onImageSearch: onImageSearch,
      );
      await tester.pumpThemed(header());
      expect(find.byTooltip('Recherche par image'), findsNothing);
      await tester.pumpThemed(header(onImageSearch: () {}));
      expect(find.byTooltip('Recherche par image'), findsOneWidget);
    });
  });

  group('écrans catalogue', () {
    Future<ProviderContainer> pumpApp(
      WidgetTester tester, {
      required String route,
      bool enabled = true,
      bool authenticated = true,
    }) async {
      tester.view.physicalSize = const Size(1320, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final storage = MockTokenStorage();
      when(storage.read).thenAnswer((_) async => null);
      final overrides = await baseOverrides(
        tokenStorage: storage,
        imageSearchRepository: FakeImageSearchRepository(
          config: ImageSearchConfig(enabled: enabled),
        ),
      );
      final container = ProviderContainer(
        overrides: [
          ...overrides,
          if (authenticated)
            authStatusProvider.overrideWithValue(AuthStatus.authenticated),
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
          .goNamed(
            route,
            queryParameters: route == AppRoutes.searchResults
                ? {'q': 'polo'}
                : const {},
          );
      await tester.pumpAndSettle();
      return container;
    }

    for (final route in [
      AppRoutes.home,
      AppRoutes.category,
      AppRoutes.searchResults,
      AppRoutes.search,
    ]) {
      testWidgets('$route : icône caméra présente si activé', (tester) async {
        await pumpApp(tester, route: route);
        expect(find.byTooltip('Recherche par image'), findsOneWidget);
      });

      testWidgets('$route : icône caméra masquée si désactivé', (tester) async {
        await pumpApp(tester, route: route, enabled: false);
        expect(find.byTooltip('Recherche par image'), findsNothing);
      });
    }

    testWidgets('Recherche : bouton « Rechercher par image » ouvre l\'écran', (
      tester,
    ) async {
      final container = await pumpApp(tester, route: AppRoutes.search);
      expect(find.text('Rechercher par image'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Rechercher par image'));
      await tester.pumpAndSettle();
      expect(find.byType(ImageSearchScreen), findsOneWidget);
      expect(
        container
            .read(appRouterProvider)
            .routerDelegate
            .currentConfiguration
            .last
            .matchedLocation,
        '/image-search',
      );
    });

    testWidgets('Recherche : icône caméra de la barre ouvre l\'écran', (
      tester,
    ) async {
      await pumpApp(tester, route: AppRoutes.search);
      await tester.tap(find.byTooltip('Recherche par image'));
      await tester.pumpAndSettle();
      expect(find.byType(ImageSearchScreen), findsOneWidget);
    });

    testWidgets('Recherche : bouton masqué si désactivé', (tester) async {
      await pumpApp(tester, route: AppRoutes.search, enabled: false);
      expect(find.text('Rechercher par image'), findsNothing);
      expect(find.byType(ImageSearchScreen), findsNothing);
    });

    testWidgets('invité : bouton de la Recherche -> connexion', (tester) async {
      await pumpApp(tester, route: AppRoutes.search, authenticated: false);
      await tester.tap(find.widgetWithText(AppButton, 'Rechercher par image'));
      await tester.pumpAndSettle();
      expect(find.byType(ImageSearchScreen), findsNothing);
      expect(find.text('Rechercher par image'), findsNothing);
    });
  });
}
