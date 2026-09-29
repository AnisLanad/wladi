import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/reviews/data/datasources/reviews_remote_datasource.dart';
import 'package:ecomm/features/reviews/data/reviews_repository_impl.dart';
import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../reviews_fixtures.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient api;
  late RemoteReviewsRepository repo;

  setUp(() {
    api = MockApiClient();
    repo = RemoteReviewsRepository(ReviewsRemoteDataSource(api));
  });

  void stubMultipart() => when(
    () => api.multipart<Map<String, dynamic>>(
      any(),
      method: any(named: 'method'),
      fields: any(named: 'fields'),
      files: any(named: 'files'),
    ),
  ).thenAnswer((_) async => reviewJson(id: 7, isMine: true, status: 'pending'));

  ({
    String path,
    String method,
    Map<String, Object?> fields,
    Map<String, List<UploadFile>> files,
  })
  captured() {
    final c = verify(
      () => api.multipart<Map<String, dynamic>>(
        captureAny(),
        method: captureAny(named: 'method'),
        fields: captureAny(named: 'fields'),
        files: captureAny(named: 'files'),
      ),
    ).captured;
    return (
      path: c[0] as String,
      method: c[1] as String,
      fields: c[2] as Map<String, Object?>,
      files: c[3] as Map<String, List<UploadFile>>,
    );
  }

  Map<String, dynamic> getQuery() =>
      verify(
            () => api.get<Map<String, dynamic>>(
              ApiEndpoints.productReviews('p1'),
              query: captureAny(named: 'query'),
            ),
          ).captured.single
          as Map<String, dynamic>;

  group('reviews (GET)', () {
    setUp(() {
      when(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.productReviews('p1'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => pageJsonOf());
    });

    test('requête par défaut : page, limit, sort=newest', () async {
      final page = await repo.reviews(const ReviewQuery(productId: 'p1'));
      expect(page.items, hasLength(2));
      expect(getQuery(), {'page': 1, 'limit': 20, 'sort': 'newest'});
    });

    test('filtres : sort, rating, with_photos', () async {
      await repo.reviews(
        const ReviewQuery(
          productId: 'p1',
          sort: ReviewSort.ratingDesc,
          rating: 4,
          withPhotos: true,
        ),
        page: 3,
        limit: 5,
      );
      expect(getQuery(), {
        'page': 3,
        'limit': 5,
        'sort': 'rating_desc',
        'rating': 4,
        'with_photos': 'true',
      });
    });

    test('propage les Failure', () {
      when(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.productReviews('p1'),
          query: any(named: 'query'),
        ),
      ).thenThrow(const NotFoundFailure());
      expect(
        repo.reviews(const ReviewQuery(productId: 'p1')),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  group('create (POST multipart)', () {
    test('champs texte, order_id et fichiers images', () async {
      stubMultipart();
      final review = await repo.create(
        'p1',
        const ReviewDraft(
          rating: 4,
          title: '  Bien ',
          comment: ' Top  ',
          orderId: 'o1',
          photos: [
            ReviewPhoto(bytes: [1, 2], filename: 'a.jpg'),
            ReviewPhoto(bytes: [3], filename: 'b.png'),
          ],
        ),
      );
      expect(review.id, 7);
      expect(review.status, ReviewStatus.pending);
      final c = captured();
      expect(c.path, ApiEndpoints.productReviews('p1'));
      expect(c.method, 'POST');
      expect(c.fields, {
        'rating': 4,
        'title': 'Bien',
        'comment': 'Top',
        'order_id': 'o1',
      });
      expect(c.files['images']!.map((f) => f.filename), ['a.jpg', 'b.png']);
    });

    test(
      'order_id nul conservé à null (ignoré par ApiClient), pas de files',
      () async {
        stubMultipart();
        await repo.create('p1', const ReviewDraft(rating: 5));
        final c = captured();
        expect(c.fields['order_id'], isNull);
        expect(c.files, isEmpty);
      },
    );

    test('propage 422 NOT_PURCHASED', () {
      when(
        () => api.multipart<Map<String, dynamic>>(
          any(),
          method: any(named: 'method'),
          fields: any(named: 'fields'),
          files: any(named: 'files'),
        ),
      ).thenThrow(const BusinessFailure('Non', code: 'NOT_PURCHASED'));
      expect(
        repo.create('p1', const ReviewDraft(rating: 5)),
        throwsA(
          isA<BusinessFailure>().having((f) => f.code, 'code', 'NOT_PURCHASED'),
        ),
      );
    });
  });

  group('update (PATCH multipart)', () {
    test('PATCH /api/reviews/<id> sans order_id', () async {
      stubMultipart();
      await repo.update(7, const ReviewDraft(rating: 3, orderId: 'o1'));
      final c = captured();
      expect(c.path, ApiEndpoints.review(7));
      expect(c.method, 'PATCH');
      expect(c.fields, {'rating': 3, 'title': '', 'comment': ''});
      expect(c.files, isEmpty);
    });

    test('removePhotos sans nouvelle photo -> remove_images=true', () async {
      stubMultipart();
      await repo.update(7, const ReviewDraft(rating: 3, removePhotos: true));
      expect(captured().fields['remove_images'], 'true');
    });

    test(
      'removePhotos avec nouvelles photos -> pas de remove_images',
      () async {
        stubMultipart();
        await repo.update(
          7,
          const ReviewDraft(
            rating: 3,
            removePhotos: true,
            photos: [
              ReviewPhoto(bytes: [1], filename: 'n.jpg'),
            ],
          ),
        );
        final c = captured();
        expect(c.fields.containsKey('remove_images'), isFalse);
        expect(c.files['images'], hasLength(1));
      },
    );

    test('sans removePhotos : pas de remove_images', () async {
      stubMultipart();
      await repo.update(7, const ReviewDraft(rating: 3));
      expect(captured().fields.containsKey('remove_images'), isFalse);
    });
  });

  test('delete : DELETE /api/reviews/<id>', () async {
    when(
      () => api.delete<void>(ApiEndpoints.review(7)),
    ).thenAnswer((_) async {});
    await repo.delete(7);
    verify(() => api.delete<void>(ApiEndpoints.review(7))).called(1);
  });

  test('delete : propage 404', () {
    when(
      () => api.delete<void>(ApiEndpoints.review(7)),
    ).thenAnswer((_) => Future<void>.error(const NotFoundFailure()));
    expect(repo.delete(7), throwsA(isA<NotFoundFailure>()));
  });
}
