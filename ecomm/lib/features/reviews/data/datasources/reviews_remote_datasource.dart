import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/review_entities.dart';
import '../models/review_models.dart';

/// Appels HTTP des avis produits (lèvent une `Failure`).
class ReviewsRemoteDataSource {
  ReviewsRemoteDataSource(this._api);

  final ApiClient _api;

  Future<ReviewPage> reviews(
    ReviewQuery query, {
    int page = 1,
    int limit = 20,
  }) async => reviewPageFromJson(
    await _api.get<Map<String, dynamic>>(
      ApiEndpoints.productReviews(query.productId),
      query: {
        'page': page,
        'limit': limit,
        'sort': query.sort.apiValue,
        if (query.rating != null) 'rating': query.rating,
        if (query.withPhotos) 'with_photos': 'true',
      },
    ),
  );

  Future<Review> create(String productId, ReviewDraft draft) async =>
      ReviewModel.fromJson(
        await _api.multipart<Map<String, dynamic>>(
          ApiEndpoints.productReviews(productId),
          fields: {..._fields(draft), 'order_id': draft.orderId},
          files: _files(draft),
        ),
      ).toEntity();

  Future<Review> update(int reviewId, ReviewDraft draft) async =>
      ReviewModel.fromJson(
        await _api.multipart<Map<String, dynamic>>(
          ApiEndpoints.review(reviewId),
          method: 'PATCH',
          fields: {
            ..._fields(draft),
            if (draft.removePhotos && draft.photos.isEmpty)
              'remove_images': 'true',
          },
          files: _files(draft),
        ),
      ).toEntity();

  Future<void> delete(int reviewId) =>
      _api.delete<void>(ApiEndpoints.review(reviewId));

  Map<String, Object?> _fields(ReviewDraft draft) => {
    'rating': draft.rating,
    'title': draft.title.trim(),
    'comment': draft.comment.trim(),
  };

  Map<String, List<UploadFile>> _files(ReviewDraft draft) => {
    if (draft.photos.isNotEmpty)
      'images': [
        for (final photo in draft.photos)
          UploadFile(bytes: photo.bytes, filename: photo.filename),
      ],
  };
}

final reviewsRemoteDataSourceProvider = Provider<ReviewsRemoteDataSource>(
  (ref) => ReviewsRemoteDataSource(ref.watch(apiClientProvider)),
);
