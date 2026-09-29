import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/features/promotions/data/datasources/promotions_remote_datasource.dart';
import 'package:ecomm/features/promotions/data/models/promotion_models.dart';
import 'package:ecomm/features/promotions/data/promotions_repository_impl.dart';
import 'package:ecomm/features/promotions/domain/promotion_entities.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> productJson({String id = 'p1', String name = 'Tee'}) => {
  'id': id,
  'slug': 'tee-$id',
  'name': name,
  'price': '700.00',
  'compare_at_price': '1000.00',
  'discount_percent': 30,
};

Map<String, dynamic> promotionJson({
  int id = 3,
  List<Map<String, dynamic>>? products,
}) => {
  'id': id,
  'name': 'Summer sale',
  'description': '30% OFF',
  'label': '-30%',
  'ends_at': '2026-10-01T12:00:00Z',
  'product_count': 12,
  'products': products ?? [productJson()],
};

Map<String, dynamic> couponJson({
  String code = 'BACK2SCHOOL',
  String type = 'percent',
}) => {
  'code': code,
  'name': 'Back to school',
  'description': '10 % dès 3000 DZD',
  'type': type,
  'value': '10.00',
  'max_discount': '500.00',
  'min_order_amount': '3000.00',
  'ends_at': '2026-12-31T00:00:00Z',
};

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.responder);

  final ResponseBody Function(RequestOptions) responder;
  final captured = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured.add(options);
    return responder(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, int status) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  group('CouponType.fromApi', () {
    test('valeurs connues, repli sur percent', () {
      expect(CouponType.fromApi('percent'), CouponType.percent);
      expect(CouponType.fromApi('fixed'), CouponType.fixed);
      expect(CouponType.fromApi('free_shipping'), CouponType.freeShipping);
      expect(CouponType.fromApi('???'), CouponType.percent);
      expect(CouponType.fromApi(null), CouponType.percent);
    });
  });

  group('offersFeedFromJson', () {
    test('promotions (avec produits) et coupons', () {
      final feed = offersFeedFromJson({
        'data': [promotionJson()],
        'coupons': [
          couponJson(),
          couponJson(code: 'SHIP', type: 'free_shipping'),
        ],
        'meta': {'total': 1, 'coupons': 2},
      });
      expect(feed.isEmpty, isFalse);
      final promo = feed.promotions.single;
      expect(promo.id, 3);
      expect(promo.label, '-30%');
      expect(promo.productCount, 12);
      expect(promo.endsAt, DateTime.utc(2026, 10, 1, 12));
      expect(promo.products.single.name, 'Tee');
      expect(promo.products.single.price, 700);
      expect(promo.products.single.compareAtPrice, 1000);
      expect(feed.coupons.map((c) => c.code), ['BACK2SCHOOL', 'SHIP']);
      expect(feed.coupons.last.type, CouponType.freeShipping);
    });

    test('champs du coupon : montants parsés', () {
      final coupon = offersFeedFromJson({
        'data': [],
        'coupons': [couponJson()],
      }).coupons.single;
      expect(coupon.value, 10);
      expect(coupon.maxDiscount, 500);
      expect(coupon.minOrderAmount, 3000);
      expect(coupon.name, 'Back to school');
      expect(coupon.endsAt, DateTime.utc(2026, 12, 31));
    });

    test('champs optionnels absents : valeurs par défaut', () {
      final coupon = publicCouponFromJson({
        'code': 'X',
        'name': 'N',
        'type': 'fixed',
        'value': '500.00',
      });
      expect(coupon.maxDiscount, isNull);
      expect(coupon.minOrderAmount, isNull);
      expect(coupon.endsAt, isNull);
      expect(coupon.description, '');
      final promo = promotionOfferFromJson({'id': 1, 'name': 'P'});
      expect(promo.products, isEmpty);
      expect(promo.productCount, 0);
      expect(promo.endsAt, isNull);
      expect(promo.label, '');
    });

    test('réponse vide ou éléments invalides ignorés', () {
      expect(offersFeedFromJson({}).isEmpty, isTrue);
      final feed = offersFeedFromJson({
        'data': ['x', 3],
        'coupons': [null],
      });
      expect(feed.isEmpty, isTrue);
    });
  });

  group('datasource / repository', () {
    late _StubAdapter adapter;

    RemotePromotionsRepository build(
      ResponseBody Function(RequestOptions) responder,
    ) {
      adapter = _StubAdapter(responder);
      final dio = Dio(BaseOptions(baseUrl: 'http://test'))
        ..httpClientAdapter = adapter;
      return RemotePromotionsRepository(
        PromotionsRemoteDataSource(ApiClient(dio)),
      );
    }

    test('offers appelle GET /api/promotions', () async {
      final repo = build(
        (_) => _json({
          'data': [promotionJson()],
          'coupons': [couponJson()],
        }, 200),
      );
      final feed = await repo.offers();
      expect(adapter.captured.single.path, '/api/promotions');
      expect(adapter.captured.single.method, 'GET');
      expect(feed.promotions, hasLength(1));
      expect(feed.coupons, hasLength(1));
    });

    test('erreur serveur : Failure', () async {
      final repo = build(
        (_) => _json({
          'error': {'code': 'X', 'message': 'boom'},
        }, 500),
      );
      expect(repo.offers(), throwsA(isA<Failure>()));
    });
  });
}
