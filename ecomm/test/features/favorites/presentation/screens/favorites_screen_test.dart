import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/favorites/data/favorites_repository_impl.dart';
import 'package:ecomm/features/favorites/domain/favorites_repository.dart';
import 'package:ecomm/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:ecomm/features/favorites/presentation/widgets/favorite_product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockFavoritesRepository extends Mock implements FavoritesRepository {}

Product product(int i) =>
    Product(id: 'p$i', slug: 'p$i', name: 'Produit $i', price: 3500);

void main() {
  late MockFavoritesRepository repository;
  String? loginFrom;

  Future<void> pump(WidgetTester tester, AuthStatus status) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const FavoritesScreen()),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (_, state) {
            loginFrom = state.uri.queryParameters['from'];
            return const Scaffold(body: Text('Login page'));
          },
        ),
        GoRoute(
          path: '/favorites',
          name: 'favorites',
          builder: (_, _) => const SizedBox(),
        ),
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (_, _) => const SizedBox(),
        ),
        GoRoute(
          path: '/product/:slug',
          name: 'product',
          builder: (_, _) => const Scaffold(body: Text('Détail')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWithValue(status),
          favoritesRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  PageResult<Product> page(List<Product> items) =>
      PageResult(items: items, page: 1, limit: 20, total: items.length);

  setUp(() {
    repository = MockFavoritesRepository();
    loginFrom = null;
    when(() => repository.favoriteIds()).thenAnswer((_) async => <String>{});
    when(
      () => repository.mergeGuestFavorites(),
    ).thenAnswer((_) async => <String>{});
  });

  testWidgets('etat vide : Aucun favori', (tester) async {
    when(
      () => repository.favorites(limit: 20),
    ).thenAnswer((_) async => page([]));

    await pump(tester, AuthStatus.authenticated);

    expect(find.text('Favoris'), findsOneWidget);
    expect(find.text('Aucun favori'), findsOneWidget);
    expect(find.byType(FavoriteProductCard), findsNothing);
  });

  testWidgets('grille avec les produits favoris', (tester) async {
    when(() => repository.favorites(limit: 20)).thenAnswer(
      (_) async => page([product(1), product(2), product(3)]),
    );
    when(
      () => repository.favoriteIds(),
    ).thenAnswer((_) async => {'p1', 'p2', 'p3'});
    when(
      () => repository.mergeGuestFavorites(),
    ).thenAnswer((_) async => {'p1', 'p2', 'p3'});

    await pump(tester, AuthStatus.authenticated);

    expect(find.byType(FavoriteProductCard), findsWidgets);
    expect(find.text('Produit 1'), findsOneWidget);
    expect(find.text('Produit 2'), findsOneWidget);
    expect(find.text('Aucun favori'), findsNothing);
    expect(find.text('Connectez-vous pour retrouver vos favoris partout.'),
        findsNothing);
  });

  testWidgets('erreur : message + Reessayer recharge la liste', (tester) async {
    var calls = 0;
    when(() => repository.favorites(limit: 20)).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const NetworkFailure();
      return page([product(1)]);
    });

    await pump(tester, AuthStatus.authenticated);

    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Produit 1'), findsOneWidget);
    expect(calls, greaterThanOrEqualTo(2));
  });

  testWidgets('invite : bandeau de connexion, tap ouvre le login', (
    tester,
  ) async {
    when(
      () => repository.favorites(limit: 20),
    ).thenAnswer((_) async => page([product(1)]));

    await pump(tester, AuthStatus.unauthenticated);

    const message = 'Connectez-vous pour retrouver vos favoris partout.';
    expect(find.text(message), findsOneWidget);

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Login page'), findsOneWidget);
    expect(loginFrom, '/favorites');
  });

  testWidgets('connecte : pas de bandeau', (tester) async {
    when(
      () => repository.favorites(limit: 20),
    ).thenAnswer((_) async => page([]));

    await pump(tester, AuthStatus.authenticated);

    expect(find.text('Se connecter'), findsNothing);
  });
}
