import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:ecomm/features/reviews/presentation/screens/product_reviews_screen.dart';
import 'package:ecomm/features/reviews/presentation/widgets/rating_breakdown.dart';
import 'package:ecomm/features/reviews/presentation/widgets/review_card.dart';
import 'package:ecomm/shared/widgets/loader.dart';
import 'package:flutter/material.dart';
import 'package:ecomm/shared/widgets/selectable_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../reviews_fixtures.dart';

void main() {
  late MockReviewsRepository repo;

  setUpAll(registerReviewFallbacks);

  setUp(() => repo = MockReviewsRepository());

  void stub(
    FutureOr<ReviewPage> Function(ReviewQuery query, int page) answer,
  ) =>
      when(
        () => repo.reviews(
          any(),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (inv) async => answer(
          inv.positionalArguments.first as ReviewQuery,
          (inv.namedArguments[#page] as int?) ?? 1,
        ),
      );

  Future<void> pump(WidgetTester tester) => pumpReviewScreen(
    tester,
    const ProductReviewsScreen(productId: 'p1', productName: 'Robe rouge'),
    repo: repo,
  );

  ReviewQuery lastQuery() =>
      verify(
            () => repo.reviews(
              captureAny(),
              page: any(named: 'page'),
              limit: any(named: 'limit'),
            ),
          ).captured.last
          as ReviewQuery;

  testWidgets('chargement : loader', (tester) async {
    final completer = Completer<ReviewPage>();
    stub((_, _) => completer.future);
    await pump(tester);
    expect(find.byType(Loader), findsOneWidget);
    completer.complete(reviewPage([review()]));
    await tester.pumpAndSettle();
    expect(find.byType(Loader), findsNothing);
  });

  testWidgets('succès : nom du produit, répartition, cartes', (tester) async {
    stub(
      (_, _) => reviewPage([review(id: 1), review(id: 2, author: 'Nassim H.')]),
    );
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Avis clients'), findsOneWidget);
    expect(find.text('Robe rouge'), findsOneWidget);
    expect(find.byType(RatingBreakdown), findsOneWidget);
    expect(find.byType(ReviewCard), findsNWidgets(2));
    expect(find.text('Plus récents'), findsOneWidget);
  });

  testWidgets('vide sans filtre : « Aucun avis pour le moment »', (
    tester,
  ) async {
    stub((_, _) => reviewPage([]));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Aucun avis pour le moment'), findsOneWidget);
  });

  testWidgets('vide avec filtre : « Aucun avis pour ce filtre »', (
    tester,
  ) async {
    stub((q, _) => q.rating == 5 ? reviewPage([]) : reviewPage([review()]));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 ★'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun avis pour ce filtre'), findsOneWidget);
    expect(lastQuery().rating, 5);
  });

  testWidgets('erreur : message et « Réessayer » relance le chargement', (
    tester,
  ) async {
    var fail = true;
    stub((_, _) {
      if (fail) throw const NetworkFailure();
      return reviewPage([review()]);
    });
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewCard), findsOneWidget);
  });

  testWidgets('filtre par note : tap puis retap désactive', (tester) async {
    stub((_, _) => reviewPage([review()]));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('4 ★'));
    await tester.pumpAndSettle();
    expect(lastQuery().rating, 4);
    await tester.tap(find.text('4 ★'));
    await tester.pumpAndSettle();
    expect(lastQuery().rating, isNull);
  });

  testWidgets('« Avec photos » puis « Tous » réinitialise', (tester) async {
    stub((_, _) => reviewPage([review()]));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Avec photos'));
    await tester.pump();
    await tester.tap(find.text('Avec photos'));
    await tester.pumpAndSettle();
    expect(lastQuery().withPhotos, isTrue);
    await tester.ensureVisible(find.text('Tous'));
    await tester.pump();
    await tester.tap(find.text('Tous'));
    await tester.pumpAndSettle();
    final tous = tester.widget<SelectableChip>(
      find.ancestor(
        of: find.text('Tous'),
        matching: find.byType(SelectableChip),
      ),
    );
    expect(tous.selected, isTrue);
  });

  testWidgets('tri : le menu change le tri et son libellé', (tester) async {
    stub((_, _) => reviewPage([review()]));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reviews-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meilleures notes'));
    await tester.pumpAndSettle();
    expect(lastQuery().sort, ReviewSort.ratingDesc);
    expect(find.text('Meilleures notes'), findsOneWidget);
  });

  testWidgets('pagination : la fin de liste charge la page suivante', (
    tester,
  ) async {
    stub(
      (_, page) => page == 1
          ? reviewPage([review(id: 1), review(id: 2)], total: 3)
          : reviewPage([review(id: 3)], page: 2, total: 3),
    );
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ReviewCard), findsNWidgets(3));
    verify(() => repo.reviews(any(), page: 2, limit: 20)).called(1);
  });

  testWidgets(
    'erreur de pagination : une seule tentative, puis « Réessayer » manuel',
    (tester) async {
      var attempts = 0;
      var fail = true;
      stub((_, page) {
        if (page == 1) return reviewPage([review(id: 1)], total: 2);
        attempts++;
        if (fail) throw const NetworkFailure();
        return reviewPage([review(id: 2)], page: 2, total: 2);
      });
      await pump(tester);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(ReviewCard), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
      expect(attempts, 1, reason: 'pas de boucle de rechargement en erreur');
      fail = false;
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.byType(ReviewCard), findsNWidgets(2));
    },
  );
}
