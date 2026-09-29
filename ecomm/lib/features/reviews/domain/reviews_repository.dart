import 'review_entities.dart';

/// Avis produits (`/api/products/<id>/reviews`, `/api/reviews/<id>`).
/// Les méthodes lèvent une `Failure`.
abstract interface class ReviewsRepository {
  Future<ReviewPage> reviews(ReviewQuery query, {int page = 1, int limit = 20});

  Future<Review> create(String productId, ReviewDraft draft);

  Future<Review> update(int reviewId, ReviewDraft draft);

  Future<void> delete(int reviewId);
}
