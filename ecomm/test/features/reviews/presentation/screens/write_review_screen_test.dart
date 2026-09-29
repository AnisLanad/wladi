import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:ecomm/features/reviews/presentation/screens/write_review_screen.dart';
import 'package:ecomm/shared/widgets/loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../reviews_fixtures.dart';

void main() {
  late MockReviewsRepository repo;
  late FakePhotoPicker picker;
  var done = 0;

  setUpAll(registerReviewFallbacks);

  setUp(() {
    repo = MockReviewsRepository();
    picker = FakePhotoPicker([
      const ReviewPhoto(bytes: [1, 2, 3], filename: 'a.jpg'),
      const ReviewPhoto(bytes: [4, 5, 6], filename: 'b.jpg'),
    ]);
    done = 0;
  });

  void stubLoad({Review? mine, bool canReview = true}) => when(
    () => repo.reviews(any(), limit: any(named: 'limit')),
  ).thenAnswer((_) async => reviewPage([], mine: mine, canReview: canReview));

  Future<void> pump(WidgetTester tester, {String? orderId}) async {
    await pumpReviewScreen(
      tester,
      WriteReviewScreen(
        productId: 'p1',
        productName: 'Robe rouge',
        orderId: orderId,
        onDone: () => done++,
      ),
      repo: repo,
      overrides: [reviewPhotoPickerProvider.overrideWithValue(picker)],
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapStar(WidgetTester tester, int stars) async {
    await tester.tap(
      find
          .descendant(
            of: find.byKey(const Key('review-rating-input')),
            matching: find.byType(InkResponse),
          )
          .at(stars - 1),
    );
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('review-submit')));
    await tester.tap(find.byKey(const Key('review-submit')));
    // pas de pumpAndSettle : le bouton garde son spinner tant que l'écran
    // n'est pas fermé par onDone.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  ReviewDraft capturedDraft(String method) {
    final args = method == 'create'
        ? verify(() => repo.create('p1', captureAny())).captured
        : verify(() => repo.update(9, captureAny())).captured;
    return args.single as ReviewDraft;
  }

  testWidgets('chargement : loader', (tester) async {
    final completer = Completer<ReviewPage>();
    when(
      () => repo.reviews(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) => completer.future);
    await pumpReviewScreen(
      tester,
      const WriteReviewScreen(productId: 'p1'),
      repo: repo,
    );
    expect(find.byType(Loader), findsOneWidget);
    completer.complete(reviewPage([], canReview: true));
    await tester.pumpAndSettle();
    expect(find.byType(Loader), findsNothing);
  });

  testWidgets('erreur de chargement : message et réessayer', (tester) async {
    var fail = true;
    when(() => repo.reviews(any(), limit: any(named: 'limit'))).thenAnswer((
      _,
    ) async {
      if (fail) throw const NetworkFailure();
      return reviewPage([], canReview: true);
    });
    await pump(tester);
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('review-submit')), findsOneWidget);
  });

  testWidgets('non éligible : « Avis indisponible », pas de formulaire', (
    tester,
  ) async {
    stubLoad(canReview: false);
    await pump(tester);
    expect(find.text('Avis indisponible'), findsOneWidget);
    expect(find.byKey(const Key('review-submit')), findsNothing);
  });

  testWidgets('création : formulaire vide, titre « Donner mon avis »', (
    tester,
  ) async {
    stubLoad();
    await pump(tester);
    expect(find.text('Donner mon avis'), findsOneWidget);
    expect(find.text('Robe rouge'), findsOneWidget);
    expect(find.text('Publier mon avis'), findsOneWidget);
    expect(find.byKey(const Key('review-delete')), findsNothing);
    expect(find.text('Touchez les étoiles pour noter'), findsOneWidget);
    expect(find.text('Photos (0/4)'), findsOneWidget);
  });

  testWidgets('note obligatoire : message et aucun appel', (tester) async {
    stubLoad();
    await pump(tester);
    expect(find.text('Choisissez une note de 1 à 5 étoiles.'), findsNothing);
    await submit(tester);
    expect(find.text('Choisissez une note de 1 à 5 étoiles.'), findsOneWidget);
    verifyNever(() => repo.create(any(), any()));
    expect(done, 0);
    // Choisir une note fait disparaître le message.
    await tapStar(tester, 4);
    expect(find.text('Choisissez une note de 1 à 5 étoiles.'), findsNothing);
    expect(find.text('Bien'), findsOneWidget);
  });

  testWidgets('titre > 120 et commentaire > 2000 refusés côté client', (
    tester,
  ) async {
    stubLoad();
    await pump(tester);
    await tapStar(tester, 5);
    await tester.enterText(find.byKey(const Key('review-title')), 't' * 121);
    await tester.enterText(find.byKey(const Key('review-comment')), 'c' * 2001);
    await submit(tester);
    expect(find.text('120 caractères maximum.'), findsOneWidget);
    expect(find.text('2000 caractères maximum.'), findsOneWidget);
    verifyNever(() => repo.create(any(), any()));
  });

  testWidgets('création réussie : draft envoyé, snackbar, onDone', (
    tester,
  ) async {
    stubLoad();
    when(() => repo.create('p1', any())).thenAnswer(
      (_) async => review(id: 3, isMine: true, status: ReviewStatus.pending),
    );
    await pump(tester, orderId: 'o1');
    await tapStar(tester, 4);
    await tester.enterText(find.byKey(const Key('review-title')), 'Joli');
    await tester.enterText(find.byKey(const Key('review-comment')), 'Top');
    await submit(tester);
    final draft = capturedDraft('create');
    expect(draft.rating, 4);
    expect(draft.title, 'Joli');
    expect(draft.comment, 'Top');
    expect(draft.orderId, 'o1');
    expect(draft.photos, isEmpty);
    expect(
      find.text('Merci ! Votre avis sera publié après validation.'),
      findsOneWidget,
    );
    expect(done, 1);
  });

  testWidgets('création auto-approuvée : « Votre avis est publié »', (
    tester,
  ) async {
    stubLoad();
    when(() => repo.create('p1', any())).thenAnswer(
      (_) async => review(id: 3, isMine: true, status: ReviewStatus.approved),
    );
    await pump(tester);
    await tapStar(tester, 5);
    await submit(tester);
    expect(find.text('Merci ! Votre avis est publié.'), findsOneWidget);
  });

  testWidgets('erreur serveur : message affiché, formulaire conservé', (
    tester,
  ) async {
    stubLoad();
    when(
      () => repo.create('p1', any()),
    ).thenThrow(const ConflictFailure('Vous avez déjà donné votre avis.'));
    await pump(tester);
    await tapStar(tester, 2);
    await tester.enterText(find.byKey(const Key('review-comment')), 'Bof');
    await submit(tester);
    expect(find.text('Vous avez déjà donné votre avis.'), findsOneWidget);
    expect(done, 0);
    expect(find.text('Bof'), findsOneWidget);
    // Le bouton est de nouveau actif : un second essai part.
    when(() => repo.create('p1', any())).thenAnswer(
      (_) async => review(id: 3, isMine: true, status: ReviewStatus.pending),
    );
    await submit(tester);
    verify(() => repo.create('p1', any())).called(2);
    expect(done, 1);
  });

  testWidgets('photos : ajout via le sélecteur, limite restante, retrait', (
    tester,
  ) async {
    stubLoad();
    when(() => repo.create('p1', any())).thenAnswer(
      (_) async => review(id: 3, isMine: true, status: ReviewStatus.pending),
    );
    await pump(tester);
    await tester.ensureVisible(find.byKey(const Key('review-add-photo')));
    await tester.tap(find.byKey(const Key('review-add-photo')));
    await tester.pumpAndSettle();
    expect(picker.limits, [4]);
    expect(find.text('Photos (2/4)'), findsOneWidget);
    // Retire la première photo (croix).
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    expect(find.text('Photos (1/4)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('review-add-photo')));
    await tester.pumpAndSettle();
    expect(picker.limits, [4, 3]);
    expect(find.text('Photos (3/4)'), findsOneWidget);
    await tapStar(tester, 5);
    await submit(tester);
    expect(capturedDraft('create').photos.map((p) => p.filename), [
      'b.jpg',
      'a.jpg',
      'b.jpg',
    ]);
  });

  testWidgets('photos : le bouton d\'ajout disparaît à 4 photos', (
    tester,
  ) async {
    picker = FakePhotoPicker([
      for (var i = 0; i < 4; i++)
        ReviewPhoto(bytes: const [1], filename: '$i.jpg'),
    ]);
    stubLoad();
    await pump(tester);
    await tester.ensureVisible(find.byKey(const Key('review-add-photo')));
    await tester.tap(find.byKey(const Key('review-add-photo')));
    await tester.pumpAndSettle();
    expect(find.text('Photos (4/4)'), findsOneWidget);
    expect(find.byKey(const Key('review-add-photo')), findsNothing);
  });

  testWidgets('photos : échec du sélecteur -> snackbar', (tester) async {
    stubLoad();
    await pumpReviewScreen(
      tester,
      const WriteReviewScreen(productId: 'p1'),
      repo: repo,
      overrides: [
        reviewPhotoPickerProvider.overrideWithValue(_ThrowingPicker()),
      ],
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('review-add-photo')));
    await tester.tap(find.byKey(const Key('review-add-photo')));
    await tester.pumpAndSettle();
    expect(find.text('Impossible d’ajouter la photo.'), findsOneWidget);
    expect(find.text('Photos (0/4)'), findsOneWidget);
  });

  group('modification', () {
    Review mine({
      ReviewStatus status = ReviewStatus.approved,
      String rejection = '',
    }) => review(
      id: 9,
      rating: 3,
      title: 'Correct',
      comment: 'Sans plus',
      isMine: true,
      status: status,
      rejectionReason: rejection,
    );

    testWidgets('préremplie, « Enregistrer », avertissement, suppression', (
      tester,
    ) async {
      stubLoad(mine: mine(), canReview: false);
      await pump(tester);
      expect(find.text('Modifier mon avis'), findsOneWidget);
      expect(find.text('Enregistrer'), findsOneWidget);
      expect(find.text('Correct'), findsWidgets);
      expect(find.text('Sans plus'), findsOneWidget);
      expect(find.text('Correcte'), findsNothing);
      expect(find.byKey(const Key('review-delete')), findsOneWidget);
      expect(find.textContaining('sera de nouveau vérifié'), findsOneWidget);
    });

    testWidgets('avis refusé : motif affiché', (tester) async {
      stubLoad(
        mine: mine(status: ReviewStatus.rejected, rejection: 'Hors sujet'),
        canReview: false,
      );
      await pump(tester);
      expect(find.text('Votre avis n’a pas été publié'), findsOneWidget);
      expect(find.text('Hors sujet'), findsOneWidget);
    });

    testWidgets(
      'enregistrer sans toucher à la note : update avec la note existante',
      (tester) async {
        stubLoad(mine: mine(), canReview: false);
        when(() => repo.update(9, any())).thenAnswer(
          (_) async =>
              review(id: 9, isMine: true, status: ReviewStatus.pending),
        );
        await pump(tester);
        await tester.enterText(
          find.byKey(const Key('review-comment')),
          'Finalement mieux',
        );
        await submit(tester);
        final draft = capturedDraft('update');
        expect(draft.rating, 3);
        expect(draft.comment, 'Finalement mieux');
        expect(draft.removePhotos, isFalse);
        verifyNever(() => repo.create(any(), any()));
        expect(done, 1);
      },
    );

    testWidgets('suppression : confirmation puis appel et onDone', (
      tester,
    ) async {
      stubLoad(mine: mine(), canReview: false);
      when(() => repo.delete(9)).thenAnswer((_) async {});
      await pump(tester);
      await tester.ensureVisible(find.byKey(const Key('review-delete')));
      await tester.tap(find.byKey(const Key('review-delete')));
      await tester.pumpAndSettle();
      expect(find.text('Supprimer mon avis ?'), findsOneWidget);
      verifyNever(() => repo.delete(any()));
      await tester.tap(find.byKey(const Key('review-delete-confirm')));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      verify(() => repo.delete(9)).called(1);
      expect(find.text('Votre avis a été supprimé.'), findsOneWidget);
      expect(done, 1);
    });

    testWidgets('suppression annulée : aucun appel', (tester) async {
      stubLoad(mine: mine(), canReview: false);
      await pump(tester);
      await tester.ensureVisible(find.byKey(const Key('review-delete')));
      await tester.tap(find.byKey(const Key('review-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      verifyNever(() => repo.delete(any()));
      expect(done, 0);
    });

    testWidgets('suppression en erreur : message affiché', (tester) async {
      stubLoad(mine: mine(), canReview: false);
      when(() => repo.delete(9)).thenThrow(const NetworkFailure());
      await pump(tester);
      await tester.ensureVisible(find.byKey(const Key('review-delete')));
      await tester.tap(find.byKey(const Key('review-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('review-delete-confirm')));
      await tester.pumpAndSettle();
      expect(
        find.text('Connexion impossible. Vérifiez votre accès à internet.'),
        findsOneWidget,
      );
      expect(done, 0);
    });
  });

  test('ratingLabel : libellés 0 à 5', () {
    expect(ratingLabel(0), 'Touchez les étoiles pour noter');
    expect(ratingLabel(1), 'Très décevant');
    expect(ratingLabel(3), 'Correct');
    expect(ratingLabel(5), 'Excellent');
  });
}

class _ThrowingPicker implements ReviewPhotoPicker {
  @override
  Future<List<ReviewPhoto>> pick({required int limit}) =>
      Future.error(Exception('denied'));
}
