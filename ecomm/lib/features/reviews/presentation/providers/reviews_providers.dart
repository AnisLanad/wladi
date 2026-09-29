import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../data/reviews_repository_impl.dart';
import '../../domain/review_entities.dart';

/// Nombre d'avis affichés dans la section du détail produit (Figma 22).
const reviewsPreviewSize = 3;

/// Aperçu (3 derniers avis + résumé + avis du client) du détail produit.
final productReviewsPreviewProvider = FutureProvider.autoDispose
    .family<ReviewPage, String>(
      (ref, productId) => ref
          .watch(reviewsRepositoryProvider)
          .reviews(
            ReviewQuery(productId: productId),
            limit: reviewsPreviewSize,
          ),
    );

/// Écran « Tous les avis » (pages cumulées).
class ReviewsListState {
  const ReviewsListState({
    required this.page,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final ReviewPage page;
  final bool isLoadingMore;
  final Failure? loadMoreError;

  List<Review> get items => page.items;

  bool get hasMore => page.hasMore;

  ReviewsListState copyWith({
    ReviewPage? page,
    bool? isLoadingMore,
    Failure? loadMoreError,
    bool clearError = false,
  }) => ReviewsListState(
    page: page ?? this.page,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
  );
}

class ReviewsListNotifier
    extends AutoDisposeFamilyAsyncNotifier<ReviewsListState, ReviewQuery> {
  static const pageSize = 20;

  @override
  Future<ReviewsListState> build(ReviewQuery arg) async {
    final page = await ref
        .watch(reviewsRepositoryProvider)
        .reviews(arg, limit: pageSize);
    return ReviewsListState(page: page);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        state.isLoading) {
      return;
    }
    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));
    try {
      final next = await ref
          .read(reviewsRepositoryProvider)
          .reviews(arg, page: current.page.page + 1, limit: pageSize);
      final known = {for (final item in current.items) item.id};
      state = AsyncData(
        current.copyWith(
          page: next.copyWith(
            items: [
              ...current.items,
              ...next.items.where((item) => !known.contains(item.id)),
            ],
            // Sans nouvel élément, on considère la liste complète.
            total: next.items.isEmpty ? current.items.length : next.total,
          ),
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: mapToFailure(error),
        ),
      );
    }
  }
}

final reviewsListProvider = AsyncNotifierProvider.autoDispose
    .family<ReviewsListNotifier, ReviewsListState, ReviewQuery>(
      ReviewsListNotifier.new,
    );

/// Écran « Rédiger un avis » : avis existant du client (modification) et
/// droit de noter le produit.
class ReviewEditorState {
  const ReviewEditorState({this.existing, this.canReview = false});

  final Review? existing;
  final bool canReview;

  bool get isEditing => existing != null;

  /// Le formulaire est utilisable (création autorisée ou modification).
  bool get canSubmit => isEditing || canReview;
}

class ReviewEditorNotifier
    extends AutoDisposeFamilyAsyncNotifier<ReviewEditorState, String> {
  @override
  Future<ReviewEditorState> build(String arg) async {
    final page = await ref
        .watch(reviewsRepositoryProvider)
        .reviews(ReviewQuery(productId: arg), limit: 1);
    return ReviewEditorState(existing: page.mine, canReview: page.canReview);
  }

  /// Crée ou modifie l'avis ; relance la `Failure` pour l'afficher.
  Future<Review> submit(ReviewDraft draft) async {
    final repository = ref.read(reviewsRepositoryProvider);
    final existing = state.valueOrNull?.existing;
    final review = existing == null
        ? await repository.create(arg, draft)
        : await repository.update(existing.id, draft);
    _refreshProduct();
    state = AsyncData(ReviewEditorState(existing: review));
    return review;
  }

  /// Supprime l'avis du client ; relance la `Failure`.
  Future<void> delete() async {
    final existing = state.valueOrNull?.existing;
    if (existing == null) return;
    await ref.read(reviewsRepositoryProvider).delete(existing.id);
    _refreshProduct();
    state = const AsyncData(ReviewEditorState(canReview: true));
  }

  void _refreshProduct() => ref.invalidate(productReviewsPreviewProvider(arg));
}

final reviewEditorProvider = AsyncNotifierProvider.autoDispose
    .family<ReviewEditorNotifier, ReviewEditorState, String>(
      ReviewEditorNotifier.new,
    );

/// Filtres de l'écran « Tous les avis » d'un produit (tri, note, photos).
final reviewFiltersProvider = StateProvider.autoDispose
    .family<ReviewQuery, String>(
      (ref, productId) => ReviewQuery(productId: productId),
    );
