import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/reviews/data/reviews_repository_impl.dart';
import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:ecomm/features/reviews/domain/reviews_repository.dart';
import 'package:ecomm/features/reviews/presentation/screens/write_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class MockReviewsRepository extends Mock implements ReviewsRepository {}

class FakePhotoPicker implements ReviewPhotoPicker {
  FakePhotoPicker(this.photos);

  final List<ReviewPhoto> photos;
  final limits = <int>[];

  @override
  Future<List<ReviewPhoto>> pick({required int limit}) async {
    limits.add(limit);
    return photos.take(limit).toList();
  }
}

class FakeReviewQuery extends Fake implements ReviewQuery {}

class FakeReviewDraft extends Fake implements ReviewDraft {}

void registerReviewFallbacks() {
  registerFallbackValue(FakeReviewQuery());
  registerFallbackValue(FakeReviewDraft());
}

Map<String, dynamic> reviewJson({
  int id = 1,
  int rating = 5,
  String title = 'Parfait',
  String comment = 'Très bon produit',
  List<String> images = const [],
  String authorName = 'Amira K.',
  bool verified = true,
  bool isMine = false,
  String? status,
  String rejectionReason = '',
}) => {
  'id': id,
  'rating': rating,
  'title': title,
  'comment': comment,
  'images': images,
  'author_name': authorName,
  'verified_purchase': verified,
  'is_mine': isMine,
  'created_at': '2024-12-12T10:00:00Z',
  'updated_at': '2024-12-12T10:00:00Z',
  'status': ?status,
  'rejection_reason': rejectionReason,
};

Map<String, dynamic> pageJsonOf({
  List<Map<String, dynamic>>? rows,
  int page = 1,
  int total = 2,
  Map<String, dynamic>? summary,
  Map<String, dynamic>? mine,
  bool canReview = false,
}) => {
  'data': rows ?? [reviewJson(id: 1), reviewJson(id: 2, rating: 4)],
  'meta': {
    'page': page,
    'limit': 20,
    'total': total,
    'summary':
        summary ??
        {
          'average': 4.5,
          'count': 2,
          'distribution': {'1': 0, '2': 0, '3': 0, '4': 1, '5': 1},
        },
    'mine': mine,
    'can_review': canReview,
  },
};

Review review({
  int id = 1,
  int rating = 5,
  String title = 'Parfait',
  String comment = 'Très bon produit',
  List<String> images = const [],
  String author = 'Amira K.',
  bool isMine = false,
  ReviewStatus? status,
  String rejectionReason = '',
}) => Review(
  id: id,
  rating: rating,
  title: title,
  comment: comment,
  images: images,
  authorName: author,
  verifiedPurchase: true,
  isMine: isMine,
  createdAt: DateTime.utc(2024, 12, 12),
  status: status,
  rejectionReason: rejectionReason,
);

ReviewPage reviewPage(
  List<Review> items, {
  int page = 1,
  int? total,
  Review? mine,
  bool canReview = false,
  RatingSummary summary = const RatingSummary(
    average: 4.5,
    count: 2,
    distribution: {5: 1, 4: 1},
  ),
}) => ReviewPage(
  items: items,
  page: page,
  total: total ?? items.length,
  summary: summary,
  mine: mine,
  canReview: canReview,
);

Future<void> pumpReviews(
  WidgetTester tester,
  Widget child, {
  required MockReviewsRepository repo,
  List<Override> overrides = const [],
  Size size = const Size(440, 2000),
}) async {
  await initializeDateFormatting('fr');
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reviewsRepositoryProvider.overrideWithValue(repo),
        ...overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pump();
}

/// Écran plein (avec son propre Scaffold).
Future<void> pumpReviewScreen(
  WidgetTester tester,
  Widget screen, {
  required MockReviewsRepository repo,
  List<Override> overrides = const [],
}) async {
  await initializeDateFormatting('fr');
  tester.view.physicalSize = const Size(440, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reviewsRepositoryProvider.overrideWithValue(repo),
        ...overrides,
      ],
      child: MaterialApp(theme: AppTheme.light, home: screen),
    ),
  );
  await tester.pump();
}
