import 'dart:async';

import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/reviews/data/reviews_repository_impl.dart';
import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:ecomm/features/reviews/presentation/widgets/product_reviews_section.dart';
import 'package:ecomm/features/reviews/presentation/widgets/review_card.dart';
import 'package:ecomm/shared/widgets/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

import '../../reviews_fixtures.dart';

void main() {
  late MockReviewsRepository repo;
  late List<String> visited;

  setUpAll(registerReviewFallbacks);

  setUp(() {
    repo = MockReviewsRepository();
    visited = [];
  });

  void stubPreview(FutureOr<ReviewPage> page) => when(
    () => repo.reviews(any(), limit: any(named: 'limit')),
  ).thenAnswer((_) async => page);

  Future<void> pumpSection(WidgetTester tester) async {
    await initializeDateFormatting('fr');
    tester.view.physicalSize = const Size(440, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(
            body: SingleChildScrollView(
              child: ProductReviewsSection(
                productId: 'p1',
                productName: 'Robe',
                fallbackAverage: 3.5,
                fallbackCount: 9,
              ),
            ),
          ),
        ),
        GoRoute(
          name: AppRoutes.productReviews,
          path: '/product-reviews/:id',
          builder: (context, state) {
            visited.add(
              'all:${state.pathParameters['id']}:'
              '${state.uri.queryParameters['name']}',
            );
            return const Scaffold(body: Text('ALL'));
          },
        ),
        GoRoute(
          name: AppRoutes.writeReview,
          path: '/reviews/write/:productId',
          builder: (context, state) {
            visited.add('write:${state.pathParameters['productId']}');
            return const Scaffold(body: Text('WRITE'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [reviewsRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pump();
  }

  testWidgets('chargement : skeleton et valeurs de repli du catalogue', (
    tester,
  ) async {
    final completer = Completer<ReviewPage>();
    when(
      () => repo.reviews(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) => completer.future);
    await pumpSection(tester);
    expect(find.byType(SkeletonBox), findsOneWidget);
    expect(find.text('Avis clients (9)'), findsOneWidget);
    expect(find.text('3.5/5'), findsOneWidget);
    completer.complete(reviewPage([]));
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonBox), findsNothing);
  });

  testWidgets('succès : résumé, cartes, « Voir tout » ouvre tous les avis', (
    tester,
  ) async {
    stubPreview(
      reviewPage(
        [review(id: 1), review(id: 2, author: 'Nassim H.')],
        summary: const RatingSummary(
          average: 4.5,
          count: 12,
          distribution: {5: 12},
        ),
      ),
    );
    await pumpSection(tester);
    await tester.pumpAndSettle();
    expect(find.text('Avis clients (12)'), findsOneWidget);
    expect(find.text('4.5/5'), findsOneWidget);
    expect(find.byType(ReviewCard), findsNWidgets(2));
    expect(find.text('Nassim H.'), findsOneWidget);
    await tester.tap(find.text('Voir tout'));
    await tester.pumpAndSettle();
    expect(find.text('ALL'), findsOneWidget);
    expect(visited, ['all:p1:Robe']);
  });

  testWidgets('aucun avis : message vide, pas de « Voir tout »', (
    tester,
  ) async {
    stubPreview(reviewPage([], summary: const RatingSummary()));
    await pumpSection(tester);
    await tester.pumpAndSettle();
    expect(find.text('Aucun avis pour le moment.'), findsOneWidget);
    expect(find.text('Voir tout'), findsNothing);
    expect(find.text('Donner mon avis'), findsNothing);
  });

  testWidgets('erreur : message discret', (tester) async {
    when(
      () => repo.reviews(any(), limit: any(named: 'limit')),
    ).thenThrow(Exception('boom'));
    await pumpSection(tester);
    await tester.pumpAndSettle();
    expect(find.text('Impossible de charger les avis.'), findsOneWidget);
  });

  testWidgets('can_review : « Donner mon avis » ouvre l\'écran de rédaction', (
    tester,
  ) async {
    stubPreview(reviewPage([review()], canReview: true));
    await pumpSection(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Donner mon avis'));
    await tester.pumpAndSettle();
    expect(find.text('WRITE'), findsOneWidget);
    expect(visited, ['write:p1']);
  });

  testWidgets('avis en attente : bandeau « en cours de validation »', (
    tester,
  ) async {
    stubPreview(
      reviewPage([
        review(),
      ], mine: review(id: 5, isMine: true, status: ReviewStatus.pending)),
    );
    await pumpSection(tester);
    await tester.pumpAndSettle();
    expect(find.text('Votre avis est en cours de validation'), findsOneWidget);
    expect(find.text('Donner mon avis'), findsNothing);
    expect(find.text('Modifier mon avis'), findsNothing);
  });

  testWidgets('avis refusé : motif affiché, tap ouvre la modification', (
    tester,
  ) async {
    stubPreview(
      reviewPage(
        [],
        mine: review(
          id: 5,
          isMine: true,
          status: ReviewStatus.rejected,
          rejectionReason: 'Hors sujet',
        ),
      ),
    );
    await pumpSection(tester);
    await tester.pumpAndSettle();
    expect(find.text('Votre avis n’a pas été publié'), findsOneWidget);
    expect(find.textContaining('Hors sujet'), findsOneWidget);
    await tester.tap(find.text('Votre avis n’a pas été publié'));
    await tester.pumpAndSettle();
    expect(visited, ['write:p1']);
  });

  testWidgets('avis approuvé : « Modifier mon avis »', (tester) async {
    stubPreview(
      reviewPage([
        review(id: 5, isMine: true),
      ], mine: review(id: 5, isMine: true, status: ReviewStatus.approved)),
    );
    await pumpSection(tester);
    await tester.pumpAndSettle();
    expect(find.text('Votre avis est en cours de validation'), findsNothing);
    await tester.tap(find.text('Modifier mon avis'));
    await tester.pumpAndSettle();
    expect(visited, ['write:p1']);
  });
}
