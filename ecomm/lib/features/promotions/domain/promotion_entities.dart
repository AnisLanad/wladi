import 'package:freezed_annotation/freezed_annotation.dart';

import '../../catalog/domain/catalog_entities.dart';

part 'promotion_entities.freezed.dart';

/// Type de remise d'un code promo.
enum CouponType {
  percent('percent'),
  fixed('fixed'),
  freeShipping('free_shipping');

  const CouponType(this.apiValue);

  final String apiValue;

  static CouponType fromApi(String? value) => values.firstWhere(
    (type) => type.apiValue == value,
    orElse: () => CouponType.percent,
  );
}

/// Promotion produit en cours (`GET /api/promotions`).
@freezed
abstract class PromotionOffer with _$PromotionOffer {
  const factory PromotionOffer({
    required int id,
    required String name,
    @Default('') String description,

    /// Remise lisible : « -30% » ou « -500.00 DZD ».
    @Default('') String label,
    DateTime? endsAt,
    @Default(0) int productCount,
    @Default(<Product>[]) List<Product> products,
  }) = _PromotionOffer;
}

/// Code promo public, à copier puis saisir au récapitulatif de commande.
@freezed
abstract class PublicCoupon with _$PublicCoupon {
  const factory PublicCoupon({
    required String code,
    required String name,
    @Default('') String description,
    @Default(CouponType.percent) CouponType type,
    @Default(0) double value,
    double? maxDiscount,
    double? minOrderAmount,
    DateTime? endsAt,
  }) = _PublicCoupon;
}

/// Écran « Offres » : promotions en cours et codes promo publics.
@freezed
abstract class OffersFeed with _$OffersFeed {
  const factory OffersFeed({
    @Default(<PromotionOffer>[]) List<PromotionOffer> promotions,
    @Default(<PublicCoupon>[]) List<PublicCoupon> coupons,
  }) = _OffersFeed;

  const OffersFeed._();

  bool get isEmpty => promotions.isEmpty && coupons.isEmpty;
}
