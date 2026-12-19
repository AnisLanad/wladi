// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CartProductModel _$CartProductModelFromJson(Map<String, dynamic> json) =>
    _CartProductModel(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      category: json['category'] as Map<String, dynamic>?,
      thumbnail: json['thumbnail'] as String?,
      compareAtPrice: _moneyOrNull(json['compare_at_price']),
      tryonSlot: json['tryon_slot'] as String?,
    );

Map<String, dynamic> _$CartProductModelToJson(_CartProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'category': instance.category,
      'thumbnail': instance.thumbnail,
      'compare_at_price': instance.compareAtPrice,
      'tryon_slot': instance.tryonSlot,
    };

_CartLineModel _$CartLineModelFromJson(Map<String, dynamic> json) =>
    _CartLineModel(
      id: json['id'] as String?,
      product: CartProductModel.fromJson(
        json['product'] as Map<String, dynamic>,
      ),
      variantId: (json['variant_id'] as num?)?.toInt(),
      size: json['size'] as String?,
      color: json['color'] as String?,
      quantity: (json['quantity'] as num).toInt(),
      selected: json['selected'] as bool? ?? true,
      unitPrice: _money(json['unit_price']),
      lineTotal: _money(json['line_total']),
      priceChanged: json['price_changed'] as bool? ?? false,
      previousPrice: _moneyOrNull(json['previous_price']),
      status: json['status'] as String? ?? 'available',
      availableStock: (json['available_stock'] as num?)?.toInt(),
      maxQuantity: (json['max_quantity'] as num?)?.toInt() ?? 0,
      isBackorder: json['is_backorder'] as bool? ?? false,
      backorderLeadTime: (json['backorder_lead_time'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CartLineModelToJson(_CartLineModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product': instance.product,
      'variant_id': instance.variantId,
      'size': instance.size,
      'color': instance.color,
      'quantity': instance.quantity,
      'selected': instance.selected,
      'unit_price': instance.unitPrice,
      'line_total': instance.lineTotal,
      'price_changed': instance.priceChanged,
      'previous_price': instance.previousPrice,
      'status': instance.status,
      'available_stock': instance.availableStock,
      'max_quantity': instance.maxQuantity,
      'is_backorder': instance.isBackorder,
      'backorder_lead_time': instance.backorderLeadTime,
    };

_CartSummaryModel _$CartSummaryModelFromJson(Map<String, dynamic> json) =>
    _CartSummaryModel(
      count: (json['count'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      selectedCount: (json['selected_count'] as num?)?.toInt() ?? 0,
      subtotal: json['subtotal'] == null ? 0 : _money(json['subtotal']),
      savings: json['savings'] == null ? 0 : _money(json['savings']),
      discount: json['discount'] == null ? 0 : _money(json['discount']),
      total: json['total'] == null ? 0 : _money(json['total']),
      currency: json['currency'] as String? ?? 'DZD',
      maxQtyPerOrder: (json['max_qty_per_order'] as num?)?.toInt() ?? 10,
      hasIssues: json['has_issues'] as bool? ?? false,
      canCheckout: json['can_checkout'] as bool? ?? false,
    );

Map<String, dynamic> _$CartSummaryModelToJson(_CartSummaryModel instance) =>
    <String, dynamic>{
      'count': instance.count,
      'quantity': instance.quantity,
      'selected_count': instance.selectedCount,
      'subtotal': instance.subtotal,
      'savings': instance.savings,
      'discount': instance.discount,
      'total': instance.total,
      'currency': instance.currency,
      'max_qty_per_order': instance.maxQtyPerOrder,
      'has_issues': instance.hasIssues,
      'can_checkout': instance.canCheckout,
    };

_CartModel _$CartModelFromJson(Map<String, dynamic> json) => _CartModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => CartLineModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CartLineModel>[],
  summary: json['summary'] == null
      ? const CartSummaryModel()
      : CartSummaryModel.fromJson(json['summary'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CartModelToJson(_CartModel instance) =>
    <String, dynamic>{'items': instance.items, 'summary': instance.summary};
