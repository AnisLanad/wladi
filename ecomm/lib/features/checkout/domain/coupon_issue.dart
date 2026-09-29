import '../../../core/errors/failure.dart';
import '../../../core/utils/formatters.dart';

/// Raison pour laquelle un code promo est refusé (422 de l'API, Module 12).
enum CouponIssue {
  invalid('INVALID_COUPON'),
  notStarted('COUPON_NOT_STARTED'),
  expired('COUPON_EXPIRED'),
  minOrderNotReached('COUPON_MIN_ORDER_NOT_REACHED'),
  usageLimitReached('COUPON_USAGE_LIMIT_REACHED'),
  alreadyUsed('COUPON_ALREADY_USED');

  const CouponIssue(this.apiCode);

  final String apiCode;

  static CouponIssue? fromCode(String? code) {
    for (final issue in values) {
      if (issue.apiCode == code) return issue;
    }
    return null;
  }

  /// `null` si l'erreur ne concerne pas le code promo.
  static CouponIssue? fromFailure(Object error) =>
      error is Failure ? fromCode(error.code) : null;
}

/// Message affiché sous le champ « Code promo » pour [failure].
String couponIssueMessage(CouponIssue issue, Failure failure) {
  final details = failure is BusinessFailure
      ? failure.details
      : const <String, dynamic>{};
  double? amount(String key) => double.tryParse('${details[key] ?? ''}');
  return switch (issue) {
    CouponIssue.invalid => 'Ce code promo n’existe pas ou n’est plus actif.',
    CouponIssue.notStarted => 'Ce code promo n’est pas encore actif.',
    CouponIssue.expired => 'Ce code promo a expiré.',
    CouponIssue.minOrderNotReached => switch ((
      amount('missing'),
      amount('min_order_amount'),
    )) {
      (final missing?, final minimum?) =>
        'Encore ${Formatters.price(missing)} d’achat pour utiliser ce code '
            '(minimum ${Formatters.price(minimum)}).',
      _ => failure.message,
    },
    CouponIssue.usageLimitReached =>
      'Ce code promo a atteint sa limite d’utilisation.',
    CouponIssue.alreadyUsed => 'Vous avez déjà utilisé ce code promo.',
  };
}
