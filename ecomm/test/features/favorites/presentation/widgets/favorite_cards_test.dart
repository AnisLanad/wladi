import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/presentation/widgets/catalog_product_card.dart';
import 'package:ecomm/features/favorites/data/favorites_repository_impl.dart';
import 'package:ecomm/features/favorites/domain/favorites_repository.dart';
import 'package:ecomm/features/favorites/presentation/widgets/favorite_product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFavoritesRepository extends Mock implements FavoritesRepository {}

void main() {
  late MockFavoritesRepository repository;

  Product product({bool isFavorite = false}) => Product(
    id: 'p1',
    slug: 'polo',
    name: 'Polo noir',
    price: 3500,
    isFavorite: isFavorite,
  );

  Future<void> pump(WidgetTester tester, Widget card) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWithValue(AuthStatus.unauthenticated),
          favoritesRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: SizedBox(width: 180, child: card)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  bool filled() => find.byIcon(Icons.favorite).evaluate().isNotEmpty;
  bool outlined() => find.byIcon(Icons.favorite_border).evaluate().isNotEmpty;

  setUp(() => repository = MockFavoritesRepository());

  group('CatalogProductCard', () {
    testWidgets('coeur suit favoriteIdsProvider (present)', (tester) async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'p1'});

      await pump(tester, CatalogProductCard(product: product()));

      expect(filled(), isTrue);
    });

    testWidgets('favoriteIdsProvider prime sur product.isFavorite', (
      tester,
    ) async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => <String>{});

      await pump(
        tester,
        CatalogProductCard(product: product(isFavorite: true)),
      );

      expect(outlined(), isTrue);
      expect(filled(), isFalse);
    });

    testWidgets('tant que non charge : retombe sur product.isFavorite', (
      tester,
    ) async {
      when(() => repository.favoriteIds()).thenAnswer(
        (_) => Future.delayed(const Duration(seconds: 5), () => <String>{}),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStatusProvider.overrideWithValue(AuthStatus.unauthenticated),
            favoritesRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: SizedBox(
                width: 180,
                child: CatalogProductCard(product: product(isFavorite: true)),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(filled(), isTrue);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('tap sur le coeur : toggle optimiste (ajout)', (tester) async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => <String>{});
      when(() => repository.add('p1')).thenAnswer((_) async {});

      await pump(tester, CatalogProductCard(product: product()));
      expect(outlined(), isTrue);

      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pump();

      expect(filled(), isTrue);
      verify(() => repository.add('p1')).called(1);
    });

    testWidgets('tap sur un favori : retrait', (tester) async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'p1'});
      when(() => repository.remove('p1')).thenAnswer((_) async {});

      await pump(tester, CatalogProductCard(product: product()));
      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pump();

      expect(outlined(), isTrue);
      verify(() => repository.remove('p1')).called(1);
    });

    testWidgets('echec : rollback du coeur et snackbar', (tester) async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => <String>{});
      when(() => repository.add('p1')).thenThrow(const NetworkFailure());

      await pump(tester, CatalogProductCard(product: product()));
      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pump();
      await tester.pump();

      expect(outlined(), isTrue);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(const NetworkFailure().message), findsOneWidget);
    });
  });

  group('FavoriteProductCard', () {
    testWidgets('coeur plein par defaut, tap retire', (tester) async {
      when(() => repository.favoriteIds()).thenAnswer((_) async => {'p1'});
      when(() => repository.remove('p1')).thenAnswer((_) async {});

      await pump(tester, FavoriteProductCard(product: product()));
      expect(filled(), isTrue);

      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pump();

      expect(outlined(), isTrue);
      verify(() => repository.remove('p1')).called(1);
    });
  });
}
