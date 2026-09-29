import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/review_entities.dart';
import '../domain/reviews_repository.dart';
import 'datasources/reviews_remote_datasource.dart';

class RemoteReviewsRepository implements ReviewsRepository {
  RemoteReviewsRepository(this._remote);

  final ReviewsRemoteDataSource _remote;

  @override
  Future<ReviewPage> reviews(
    ReviewQuery query, {
    int page = 1,
    int limit = 20,
  }) => _remote.reviews(query, page: page, limit: limit);

  @override
  Future<Review> create(String productId, ReviewDraft draft) =>
      _remote.create(productId, draft);

  @override
  Future<Review> update(int reviewId, ReviewDraft draft) =>
      _remote.update(reviewId, draft);

  @override
  Future<void> delete(int reviewId) => _remote.delete(reviewId);
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => RemoteReviewsRepository(ref.watch(reviewsRemoteDataSourceProvider)),
);
