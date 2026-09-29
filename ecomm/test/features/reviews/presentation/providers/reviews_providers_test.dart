import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/reviews/data/reviews_repository_impl.dart';
import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:ecomm/features/reviews/presentation/providers/reviews_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../reviews_fixtures.dart';

const query = ReviewQuery(productId: 'p1');

void main() {
  late MockReviewsRepository repo;

  setUpAll(registerReviewFallbacks);

  setUp(() => repo = MockReviewsRepository());

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [reviewsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    return c;
  }

  group('productReviewsPreviewProvider', () {
    test('charge 3 avis maximum', () async {
      when(
        () => repo.reviews(any(), limit: any(named: 'limit')),
      ).thenAnswer((_) async => reviewPage([review(id: 1)]));
      final c = container();
      c.listen(productReviewsPreviewProvider('p1'), (_, _) {});
      final page = await c.read(productReviewsPreviewProvider('p1').future);
      expect(page.items, hasLength(1));
      verify(() => repo.reviews(query, limit: 3)).called(1);
    });

    test('erreur -> AsyncError', () async {
      when(
        () => repo.reviews(any(), limit: any(named: 'limit')),
      ).thenThrow(const NetworkFailure());
      final c = container();
      c.listen(productReviewsPreviewProvider('p1'), (_, _) {});
      await expectLater(
        c.read(productReviewsPreviewProvider('p1').future),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('ReviewsListNotifier', () {
    ProviderContainer listContainer() {
      final c = container();
      c.listen(reviewsListProvider(query), (_, _) {});
      return c;
    }

    /// Stub unique : le résultat dépend du numéro de page demandé (1 par défaut).
    void stubPages(FutureOr<ReviewPage> Function(int page) answer) =>
        when(
          () => repo.reviews(
            any(),
            page: any(named: 'page'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (inv) async => answer((inv.namedArguments[#page] as int?) ?? 1),
        );

    int calls() => verify(
      () => repo.reviews(
        any(),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).callCount;

    test('build : première page de 20', () async {
      stubPages((_) => reviewPage([review(id: 1), review(id: 2)]));
      final c = listContainer();
      final state = await c.read(reviewsListProvider(query).future);
      expect(state.items.map((r) => r.id), [1, 2]);
      expect(state.hasMore, isFalse);
      expect(state.isLoadingMore, isFalse);
      verify(() => repo.reviews(query, limit: 20)).called(1);
    });

    test('build : erreur', () async {
      when(
        () => repo.reviews(any(), limit: any(named: 'limit')),
      ).thenThrow(const ServerFailure());
      final c = listContainer();
      await expectLater(
        c.read(reviewsListProvider(query).future),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('loadMore : ajoute la page suivante sans doublon', () async {
      stubPages(
        (page) => page == 1
            ? reviewPage([review(id: 1), review(id: 2)], total: 4)
            : reviewPage(
                [review(id: 2), review(id: 3), review(id: 4)],
                page: 2,
                total: 4,
              ),
      );
      final c = listContainer();
      await c.read(reviewsListProvider(query).future);
      await c.read(reviewsListProvider(query).notifier).loadMore();
      final state = c.read(reviewsListProvider(query)).requireValue;
      expect(state.items.map((r) => r.id), [1, 2, 3, 4]);
      expect(state.page.page, 2);
      expect(state.hasMore, isFalse);
      expect(state.isLoadingMore, isFalse);
      verify(() => repo.reviews(query, page: 2, limit: 20)).called(1);
    });

    test('loadMore : sans page suivante, aucun appel', () async {
      stubPages((_) => reviewPage([review(id: 1)]));
      final c = listContainer();
      await c.read(reviewsListProvider(query).future);
      await c.read(reviewsListProvider(query).notifier).loadMore();
      verifyNever(
        () => repo.reviews(any(), page: 2, limit: any(named: 'limit')),
      );
    });

    test(
      'loadMore : erreur conservée, liste intacte, puis nouvel essai',
      () async {
        var fail = true;
        stubPages((page) {
          if (page == 1) return reviewPage([review(id: 1)], total: 2);
          if (fail) throw const NetworkFailure();
          return reviewPage([review(id: 5)], page: 2, total: 2);
        });
        final c = listContainer();
        await c.read(reviewsListProvider(query).future);
        final notifier = c.read(reviewsListProvider(query).notifier);
        await notifier.loadMore();
        var state = c.read(reviewsListProvider(query)).requireValue;
        expect(state.items, hasLength(1));
        expect(state.loadMoreError, isA<NetworkFailure>());
        expect(state.isLoadingMore, isFalse);

        fail = false;
        await notifier.loadMore();
        state = c.read(reviewsListProvider(query)).requireValue;
        expect(state.items.map((r) => r.id), [1, 5]);
        expect(state.loadMoreError, isNull);
      },
    );

    test('loadMore : page vide -> liste considérée complète', () async {
      stubPages(
        (page) => page == 1
            ? reviewPage([review(id: 1)], total: 5)
            : reviewPage([], page: 2, total: 5),
      );
      final c = listContainer();
      await c.read(reviewsListProvider(query).future);
      await c.read(reviewsListProvider(query).notifier).loadMore();
      expect(c.read(reviewsListProvider(query)).requireValue.hasMore, isFalse);
    });

    test('loadMore : un appel simultané est ignoré', () async {
      final completer = Completer<ReviewPage>();
      stubPages(
        (page) => page == 1
            ? reviewPage([review(id: 1)], total: 3)
            : completer.future,
      );
      final c = listContainer();
      await c.read(reviewsListProvider(query).future);
      final notifier = c.read(reviewsListProvider(query).notifier);
      final first = notifier.loadMore();
      await Future<void>.delayed(Duration.zero);
      expect(
        c.read(reviewsListProvider(query)).requireValue.isLoadingMore,
        isTrue,
      );
      await notifier.loadMore();
      completer.complete(reviewPage([review(id: 2)], page: 2, total: 3));
      await first;
      expect(calls(), 2); // page 1 + une seule page 2
    });

    test('refresh : recharge depuis la première page', () async {
      var n = 0;
      stubPages((_) => reviewPage([review(id: ++n)]));
      final c = listContainer();
      await c.read(reviewsListProvider(query).future);
      await c.read(reviewsListProvider(query).notifier).refresh();
      expect(
        c.read(reviewsListProvider(query)).requireValue.items.single.id,
        2,
      );
    });
  });

  group('ReviewEditorNotifier', () {
    ProviderContainer editorContainer() {
      final c = container();
      c.listen(reviewEditorProvider('p1'), (_, _) {});
      return c;
    }

    void stubEditorLoad({Review? mine, bool canReview = false}) => when(
      () => repo.reviews(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) async => reviewPage([], mine: mine, canReview: canReview));

    test('build : lit mine et can_review (limit 1)', () async {
      stubEditorLoad(canReview: true);
      final c = editorContainer();
      final s = await c.read(reviewEditorProvider('p1').future);
      expect(s.existing, isNull);
      expect(s.canReview, isTrue);
      expect(s.isEditing, isFalse);
      expect(s.canSubmit, isTrue);
      verify(() => repo.reviews(query, limit: 1)).called(1);
    });

    test(
      'build : avis existant -> édition possible même sans can_review',
      () async {
        stubEditorLoad(mine: review(id: 9, status: ReviewStatus.approved));
        final s = await editorContainer().read(
          reviewEditorProvider('p1').future,
        );
        expect(s.isEditing, isTrue);
        expect(s.canSubmit, isTrue);
      },
    );

    test('build : ni avis ni droit -> canSubmit faux', () async {
      stubEditorLoad();
      final s = await editorContainer().read(reviewEditorProvider('p1').future);
      expect(s.canSubmit, isFalse);
    });

    test('submit sans avis existant -> create, invalide l\'aperçu', () async {
      stubEditorLoad(canReview: true);
      final created = review(id: 10, status: ReviewStatus.pending);
      when(() => repo.create('p1', any())).thenAnswer((_) async => created);
      final c = editorContainer();
      var previewLoads = 0;
      when(() => repo.reviews(any(), limit: 3)).thenAnswer((_) async {
        previewLoads++;
        return reviewPage([]);
      });
      c.listen(productReviewsPreviewProvider('p1'), (_, _) {});
      await c.read(productReviewsPreviewProvider('p1').future);
      await c.read(reviewEditorProvider('p1').future);
      expect(previewLoads, 1);

      final result = await c
          .read(reviewEditorProvider('p1').notifier)
          .submit(const ReviewDraft(rating: 4));
      expect(result.id, 10);
      verify(() => repo.create('p1', any())).called(1);
      verifyNever(() => repo.update(any(), any()));
      final s = c.read(reviewEditorProvider('p1')).requireValue;
      expect(s.existing!.id, 10);
      expect(s.isEditing, isTrue);
      await c.read(productReviewsPreviewProvider('p1').future);
      expect(previewLoads, 2);
    });

    test('submit avec avis existant -> update', () async {
      stubEditorLoad(mine: review(id: 9, status: ReviewStatus.approved));
      when(() => repo.update(9, any())).thenAnswer(
        (_) async => review(id: 9, rating: 2, status: ReviewStatus.pending),
      );
      final c = editorContainer();
      await c.read(reviewEditorProvider('p1').future);
      await c
          .read(reviewEditorProvider('p1').notifier)
          .submit(const ReviewDraft(rating: 2));
      verify(() => repo.update(9, any())).called(1);
      verifyNever(() => repo.create(any(), any()));
      expect(
        c.read(reviewEditorProvider('p1')).requireValue.existing!.status,
        ReviewStatus.pending,
      );
    });

    test('submit : erreur relancée, état inchangé', () async {
      stubEditorLoad(canReview: true);
      when(
        () => repo.create('p1', any()),
      ).thenThrow(const ConflictFailure('Déjà', code: 'ALREADY_REVIEWED'));
      final c = editorContainer();
      await c.read(reviewEditorProvider('p1').future);
      await expectLater(
        c
            .read(reviewEditorProvider('p1').notifier)
            .submit(const ReviewDraft(rating: 4)),
        throwsA(isA<ConflictFailure>()),
      );
      final s = c.read(reviewEditorProvider('p1')).requireValue;
      expect(s.existing, isNull);
      expect(s.canReview, isTrue);
    });

    test(
      'delete : supprime, repasse en mode création, invalide l\'aperçu',
      () async {
        stubEditorLoad(mine: review(id: 9, status: ReviewStatus.approved));
        when(() => repo.delete(9)).thenAnswer((_) async {});
        final c = editorContainer();
        await c.read(reviewEditorProvider('p1').future);
        await c.read(reviewEditorProvider('p1').notifier).delete();
        verify(() => repo.delete(9)).called(1);
        final s = c.read(reviewEditorProvider('p1')).requireValue;
        expect(s.existing, isNull);
        expect(s.canReview, isTrue);
      },
    );

    test('delete : erreur relancée, avis conservé', () async {
      stubEditorLoad(mine: review(id: 9, status: ReviewStatus.approved));
      when(() => repo.delete(9)).thenThrow(const NetworkFailure());
      final c = editorContainer();
      await c.read(reviewEditorProvider('p1').future);
      await expectLater(
        c.read(reviewEditorProvider('p1').notifier).delete(),
        throwsA(isA<NetworkFailure>()),
      );
      expect(c.read(reviewEditorProvider('p1')).requireValue.existing!.id, 9);
    });

    test('delete sans avis : sans effet', () async {
      stubEditorLoad(canReview: true);
      final c = editorContainer();
      await c.read(reviewEditorProvider('p1').future);
      await c.read(reviewEditorProvider('p1').notifier).delete();
      verifyNever(() => repo.delete(any()));
    });
  });

  group('reviewFiltersProvider', () {
    test('par défaut : plus récents, sans filtre ; modifiable par produit', () {
      final c = container();
      expect(
        c.read(reviewFiltersProvider('p1')),
        const ReviewQuery(productId: 'p1'),
      );
      c.read(reviewFiltersProvider('p1').notifier).state = const ReviewQuery(
        productId: 'p1',
        rating: 3,
        withPhotos: true,
      );
      expect(c.read(reviewFiltersProvider('p1')).rating, 3);
      expect(c.read(reviewFiltersProvider('p2')).rating, isNull);
    });
  });
}
