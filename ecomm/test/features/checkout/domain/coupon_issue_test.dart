import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/utils/formatters.dart';
import 'package:ecomm/features/checkout/domain/coupon_issue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CouponIssue.fromCode', () {
    test('mappe chaque code de l\'API', () {
      for (final issue in CouponIssue.values) {
        expect(CouponIssue.fromCode(issue.apiCode), issue);
      }
      expect(CouponIssue.values, hasLength(6));
    });

    test('code inconnu ou nul : null', () {
      expect(CouponIssue.fromCode('OTHER'), isNull);
      expect(CouponIssue.fromCode(null), isNull);
      expect(CouponIssue.fromCode(''), isNull);
    });
  });

  group('CouponIssue.fromFailure', () {
    test('Failure avec code coupon', () {
      expect(
        CouponIssue.fromFailure(
          const BusinessFailure('x', code: 'COUPON_EXPIRED'),
        ),
        CouponIssue.expired,
      );
    });

    test('autre Failure ou objet quelconque : null', () {
      expect(
        CouponIssue.fromFailure(
          const BusinessFailure('x', code: 'INSUFFICIENT_STOCK'),
        ),
        isNull,
      );
      expect(CouponIssue.fromFailure(Exception('boom')), isNull);
    });
  });

  group('couponIssueMessage', () {
    String message(String code, {Map<String, dynamic>? details}) {
      final failure = BusinessFailure(
        'Message API',
        code: code,
        details: details ?? const {},
      );
      return couponIssueMessage(CouponIssue.fromCode(code)!, failure);
    }

    test('messages fixes par code', () {
      expect(
        message('INVALID_COUPON'),
        'Ce code promo n’existe pas ou n’est plus actif.',
      );
      expect(
        message('COUPON_NOT_STARTED'),
        'Ce code promo n’est pas encore actif.',
      );
      expect(message('COUPON_EXPIRED'), 'Ce code promo a expiré.');
      expect(
        message('COUPON_USAGE_LIMIT_REACHED'),
        'Ce code promo a atteint sa limite d’utilisation.',
      );
      expect(
        message('COUPON_ALREADY_USED'),
        'Vous avez déjà utilisé ce code promo.',
      );
    });

    test('seuil non atteint : montants formatés depuis details', () {
      expect(
        message(
          'COUPON_MIN_ORDER_NOT_REACHED',
          details: {'min_order_amount': '3000.00', 'missing': '500.50'},
        ),
        'Encore ${Formatters.price(500.5)} d’achat pour utiliser ce code '
        '(minimum ${Formatters.price(3000)}).',
      );
    });

    test('seuil non atteint sans details exploitables : message de l\'API', () {
      expect(message('COUPON_MIN_ORDER_NOT_REACHED'), 'Message API');
      expect(
        message(
          'COUPON_MIN_ORDER_NOT_REACHED',
          details: {'missing': 'abc', 'min_order_amount': '10'},
        ),
        'Message API',
      );
    });

    test('Failure non métier : details vides, pas d\'exception', () {
      expect(
        couponIssueMessage(
          CouponIssue.minOrderNotReached,
          const NetworkFailure(),
        ),
        const NetworkFailure().message,
      );
    });
  });
}
