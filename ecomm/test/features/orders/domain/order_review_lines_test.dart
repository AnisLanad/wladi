import 'package:ecomm/features/orders/data/models/order_models.dart';
import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../orders_fixtures.dart';

Map<String, dynamic> line(
  String? productId, {
  String? reviewStatus,
  bool canReview = true,
  String name = 'Tee',
}) => {
  'product_id': productId,
  'product_slug': productId == null ? '' : 'slug-$productId',
  'name': name,
  'category': 'Hauts',
  'image': null,
  'size': 'M',
  'color': 'Noir',
  'quantity': 1,
  'unit_price': '1000.00',
  'line_total': '1000.00',
  'review_status': reviewStatus,
  'can_review': canReview,
};

OrderDetail detailWith(List<Map<String, dynamic>> items) {
  final json = detailJson(status: 'delivered', canReview: true);
  json['items'] = items;
  return OrderDetailModel.fromJson(json).toEntity();
}

void main() {
  test('OrderLine : product_id, slug, review_status, can_review mappés', () {
    final d = detailWith([
      line('p1', reviewStatus: 'pending', canReview: false),
    ]);
    final l = d.items.single;
    expect(l.productId, 'p1');
    expect(l.productSlug, 'slug-p1');
    expect(l.reviewStatus, 'pending');
    expect(l.canReview, isFalse);
  });

  test(
    'ligne sans champs d\'avis (commande non livrée) : valeurs par défaut',
    () {
      final json = detailJson();
      (json['items'] as List).first
        ..remove('review_status')
        ..remove('can_review');
      final l = OrderDetailModel.fromJson(json).toEntity().items.single;
      expect(l.reviewStatus, isNull);
      expect(l.canReview, isFalse);
    },
  );

  group('reviewableLines', () {
    test('exclut les produits retirés du catalogue (productId nul)', () {
      final d = detailWith([line(null), line('p1')]);
      expect(d.reviewableLines.map((l) => l.productId), ['p1']);
    });

    test('dédoublonne par produit (variantes) en gardant la première', () {
      final d = detailWith([
        line('p1', name: 'Tee M'),
        line('p2', name: 'Jean'),
        line('p1', name: 'Tee L'),
      ]);
      expect(d.reviewableLines.map((l) => l.name), ['Tee M', 'Jean']);
    });

    test('liste vide si aucun produit notable', () {
      expect(detailWith([line(null)]).reviewableLines, isEmpty);
    });
  });

  group('hasPendingReviews', () {
    test('vrai si au moins un produit est encore à noter', () {
      final d = detailWith([
        line('p1', reviewStatus: 'approved', canReview: false),
        line('p2'),
      ]);
      expect(d.hasPendingReviews, isTrue);
    });

    test('faux si tous les produits ont un avis', () {
      final d = detailWith([
        line('p1', reviewStatus: 'approved', canReview: false),
        line('p2', reviewStatus: 'rejected', canReview: false),
      ]);
      expect(d.hasPendingReviews, isFalse);
    });

    test('un produit retiré du catalogue ne compte pas', () {
      final d = detailWith([
        line(null),
        line('p1', reviewStatus: 'pending', canReview: false),
      ]);
      expect(d.hasPendingReviews, isFalse);
    });
  });
}
