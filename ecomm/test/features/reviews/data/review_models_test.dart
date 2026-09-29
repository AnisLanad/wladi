import 'package:ecomm/features/reviews/data/models/review_models.dart';
import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../reviews_fixtures.dart';

void main() {
  group('ReviewModel', () {
    test('mappe un avis public (sans statut)', () {
      final r = ReviewModel.fromJson(
        reviewJson(images: ['http://x/a.png']),
      ).toEntity();
      expect(r.id, 1);
      expect(r.rating, 5);
      expect(r.authorName, 'Amira K.');
      expect(r.verifiedPurchase, isTrue);
      expect(r.isMine, isFalse);
      expect(r.images, ['http://x/a.png']);
      expect(r.status, isNull);
      expect(r.createdAt, DateTime.utc(2024, 12, 12, 10));
    });

    test('mappe l\'avis du client avec statut et motif de refus', () {
      final r = ReviewModel.fromJson(
        reviewJson(
          isMine: true,
          status: 'rejected',
          rejectionReason: 'Hors sujet',
        ),
      ).toEntity();
      expect(r.status, ReviewStatus.rejected);
      expect(r.rejectionReason, 'Hors sujet');
      expect(r.isMine, isTrue);
    });

    test('valeurs par défaut : « Client », listes vides', () {
      final r = ReviewModel.fromJson({
        'id': 3,
        'rating': 2,
        'created_at': '2024-01-01T00:00:00Z',
      }).toEntity();
      expect(r.authorName, 'Client');
      expect(r.title, '');
      expect(r.comment, '');
      expect(r.images, isEmpty);
      expect(r.verifiedPurchase, isFalse);
    });

    test('statut inconnu -> null', () {
      expect(ReviewStatus.fromApi('weird'), isNull);
      expect(ReviewStatus.fromApi(null), isNull);
      expect(ReviewStatus.fromApi('pending'), ReviewStatus.pending);
      expect(ReviewStatus.fromApi('approved'), ReviewStatus.approved);
    });
  });

  group('ratingSummaryFromJson', () {
    test('parse moyenne, total et distribution à clés texte', () {
      final s = ratingSummaryFromJson({
        'average': 4.25,
        'count': 4,
        'distribution': {'1': 0, '2': 1, '3': 0, '4': 1, '5': 2},
      });
      expect(s.average, 4.25);
      expect(s.count, 4);
      expect(s.countFor(5), 2);
      expect(s.countFor(2), 1);
      expect(s.distribution.length, 5);
    });

    test('null -> résumé vide', () {
      final s = ratingSummaryFromJson(null);
      expect(s.average, 0);
      expect(s.count, 0);
      expect(s.distribution, isEmpty);
    });

    test('moyenne entière ou texte acceptée, clés non numériques ignorées', () {
      final s = ratingSummaryFromJson({
        'average': 5,
        'count': 1,
        'distribution': {'5': 1, 'x': 3},
      });
      expect(s.average, 5.0);
      expect(s.distribution, {5: 1});
      expect(ratingSummaryFromJson({'average': '3.50'}).average, 3.5);
    });
  });

  group('RatingSummary', () {
    const s = RatingSummary(average: 4, count: 4, distribution: {5: 3, 3: 1});

    test('countFor : 0 si absent', () {
      expect(s.countFor(5), 3);
      expect(s.countFor(1), 0);
    });

    test('shareOf : part 0-1, 0 sans avis', () {
      expect(s.shareOf(5), 0.75);
      expect(s.shareOf(3), 0.25);
      expect(s.shareOf(2), 0);
      expect(const RatingSummary().shareOf(5), 0);
    });
  });

  group('reviewPageFromJson', () {
    test('page complète avec summary, mine et can_review', () {
      final page = reviewPageFromJson(
        pageJsonOf(
          page: 2,
          total: 5,
          mine: reviewJson(id: 9, isMine: true, status: 'pending'),
          canReview: false,
        ),
      );
      expect(page.items.map((r) => r.id), [1, 2]);
      expect(page.page, 2);
      expect(page.total, 5);
      expect(page.summary.average, 4.5);
      expect(page.mine!.id, 9);
      expect(page.mine!.status, ReviewStatus.pending);
      expect(page.canReview, isFalse);
      expect(page.hasMore, isTrue);
    });

    test('mine null, can_review true, dernière page', () {
      final page = reviewPageFromJson(pageJsonOf(canReview: true));
      expect(page.mine, isNull);
      expect(page.canReview, isTrue);
      expect(page.hasMore, isFalse);
    });

    test('réponse vide -> valeurs par défaut', () {
      final page = reviewPageFromJson({});
      expect(page.items, isEmpty);
      expect(page.page, 1);
      expect(page.total, 0);
      expect(page.canReview, isFalse);
      expect(page.hasMore, isFalse);
    });
  });
}
