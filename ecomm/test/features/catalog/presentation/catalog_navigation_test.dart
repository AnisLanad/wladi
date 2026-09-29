import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/catalog/presentation/catalog_navigation.dart';
import 'package:ecomm/features/catalog/presentation/widgets/catalog_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late GoRouter router;
  late BuildContext homeContext;
  final visited = <String>[];

  Future<void> pump(WidgetTester tester) async {
    visited.clear();
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          name: AppRoutes.home,
          builder: (context, _) {
            homeContext = context;
            return const Scaffold(body: Text('home'));
          },
        ),
        GoRoute(
          path: '/product/:slug',
          name: AppRoutes.productDetail,
          builder: (_, state) {
            visited.add('product:${state.pathParameters['slug']}');
            return const Scaffold(body: Text('product'));
          },
        ),
        GoRoute(
          path: '/search/results',
          name: AppRoutes.searchResults,
          builder: (_, state) {
            visited.add('results:${state.uri.queryParameters}');
            return const Scaffold(body: Text('results'));
          },
        ),
        GoRoute(
          path: '/offers',
          name: AppRoutes.offers,
          builder: (_, _) {
            visited.add('offers');
            return const Scaffold(body: Text('offers'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  group('openPromoLink', () {
    testWidgets('product:<slug> ouvre la fiche', (tester) async {
      await pump(tester);
      homeContext.openPromoLink('product:tee-coton');
      await tester.pumpAndSettle();
      expect(visited, ['product:tee-coton']);
    });

    testWidgets('category:<slug> ouvre les résultats filtrés', (tester) async {
      await pump(tester);
      homeContext.openPromoLink('category:polos', title: 'Polos');
      await tester.pumpAndSettle();
      expect(visited.single, contains('category: polos'));
      expect(visited.single, contains('title: Polos'));
    });

    testWidgets('promotion:<id> ouvre les résultats avec promotion=<id>', (
      tester,
    ) async {
      await pump(tester);
      homeContext.openPromoLink('promotion:12', title: 'Summer sale');
      await tester.pumpAndSettle();
      expect(visited.single, contains('promotion: 12'));
      expect(visited.single, contains('title: Summer sale'));
    });

    testWidgets('promotion:<id invalide> : ignoré', (tester) async {
      await pump(tester);
      homeContext.openPromoLink('promotion:abc');
      await tester.pumpAndSettle();
      expect(visited, isEmpty);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('offers ouvre l\'écran Offres', (tester) async {
      await pump(tester);
      homeContext.openPromoLink('  offers ');
      await tester.pumpAndSettle();
      expect(visited, ['offers']);
    });

    testWidgets('lien inconnu ou URL externe : rien', (tester) async {
      await pump(tester);
      homeContext.openPromoLink('https://example.com');
      homeContext.openPromoLink('');
      await tester.pumpAndSettle();
      expect(visited, isEmpty);
    });
  });

  group('PromoStripBanner', () {
    testWidgets('affiche le texte et déclenche onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: PromoStripBanner(text: '-30% cet été', onTap: () => taps++),
          ),
        ),
      );
      expect(find.text('-30% cet été'), findsOneWidget);
      await tester.tap(find.text('-30% cet été'));
      expect(taps, 1);
    });

    testWidgets('sans onTap : pas d\'erreur au tap', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: PromoStripBanner(text: 'Promo')),
        ),
      );
      await tester.tap(find.text('Promo'));
      expect(tester.takeException(), isNull);
    });
  });
}
