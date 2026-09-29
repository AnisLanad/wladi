import '../../../../core/utils/formatters.dart';
import '../../../catalog/data/models/catalog_models.dart';
import '../../domain/promotion_entities.dart';

/// `GET /api/promotions` : `{data: [promotion], coupons: [coupon], meta}`.
OffersFeed offersFeedFromJson(Map<String, dynamic> json) => OffersFeed(
  promotions: [
    for (final item in (json['data'] as List? ?? const []))
      if (item is Map<String, dynamic>) promotionOfferFromJson(item),
  ],
  coupons: [
    for (final item in (json['coupons'] as List? ?? const []))
      if (item is Map<String, dynamic>) publicCouponFromJson(item),
  ],
);

PromotionOffer promotionOfferFromJson(Map<String, dynamic> json) =>
    PromotionOffer(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      label: json['label'] as String? ?? '',
      endsAt: DateTime.tryParse(json['ends_at'] as String? ?? ''),
      productCount: (json['product_count'] as num?)?.toInt() ?? 0,
      products: [
        for (final product in (json['products'] as List? ?? const []))
          if (product is Map<String, dynamic>)
            ProductCardModel.fromJson(product).toEntity(),
      ],
    );

PublicCoupon publicCouponFromJson(Map<String, dynamic> json) {
  double? amount(String key) =>
      json[key] == null ? null : Formatters.parseAmount(json[key]);
  return PublicCoupon(
    code: json['code'] as String? ?? '',
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
    type: CouponType.fromApi(json['type'] as String?),
    value: amount('value') ?? 0,
    maxDiscount: amount('max_discount'),
    minOrderAmount: amount('min_order_amount'),
    endsAt: DateTime.tryParse(json['ends_at'] as String? ?? ''),
  );
}
