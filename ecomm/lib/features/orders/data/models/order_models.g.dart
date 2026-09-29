// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderSummaryModel _$OrderSummaryModelFromJson(Map<String, dynamic> json) =>
    _OrderSummaryModel(
      id: json['id'] as String,
      number: json['number'] as String,
      status: json['status'] as String,
      total: _money(json['total']),
      currency: json['currency'] as String? ?? 'DZD',
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      thumbnail: json['thumbnail'] as String?,
      itemNames:
          (json['item_names'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      trackingNumber: json['tracking_number'] as String? ?? '',
    );

Map<String, dynamic> _$OrderSummaryModelToJson(_OrderSummaryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'status': instance.status,
      'total': instance.total,
      'currency': instance.currency,
      'item_count': instance.itemCount,
      'created_at': instance.createdAt.toIso8601String(),
      'thumbnail': instance.thumbnail,
      'item_names': instance.itemNames,
      'tracking_number': instance.trackingNumber,
    };

_TimelineStepModel _$TimelineStepModelFromJson(Map<String, dynamic> json) =>
    _TimelineStepModel(
      status: json['status'] as String,
      label: json['label'] as String? ?? '',
      at: json['at'] == null ? null : DateTime.parse(json['at'] as String),
      done: json['done'] as bool? ?? false,
    );

Map<String, dynamic> _$TimelineStepModelToJson(_TimelineStepModel instance) =>
    <String, dynamic>{
      'status': instance.status,
      'label': instance.label,
      'at': instance.at?.toIso8601String(),
      'done': instance.done,
    };

_OrderLineModel _$OrderLineModelFromJson(Map<String, dynamic> json) =>
    _OrderLineModel(
      productId: json['product_id'] as String?,
      productSlug: json['product_slug'] as String? ?? '',
      name: json['name'] as String,
      category: json['category'] as String? ?? '',
      image: json['image'] as String?,
      size: json['size'] as String?,
      color: json['color'] as String?,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: _money(json['unit_price']),
      lineTotal: _money(json['line_total']),
      reviewStatus: json['review_status'] as String?,
      canReview: json['can_review'] as bool? ?? false,
    );

Map<String, dynamic> _$OrderLineModelToJson(_OrderLineModel instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'product_slug': instance.productSlug,
      'name': instance.name,
      'category': instance.category,
      'image': instance.image,
      'size': instance.size,
      'color': instance.color,
      'quantity': instance.quantity,
      'unit_price': instance.unitPrice,
      'line_total': instance.lineTotal,
      'review_status': instance.reviewStatus,
      'can_review': instance.canReview,
    };

_OrderDetailModel _$OrderDetailModelFromJson(Map<String, dynamic> json) =>
    _OrderDetailModel(
      id: json['id'] as String,
      number: json['number'] as String,
      status: json['status'] as String,
      statusLabel: json['status_label'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      paymentMethodLabel: json['payment_method_label'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? '',
      subtotal: _money(json['subtotal']),
      shippingFee: _money(json['shipping_fee']),
      discount: json['discount'] == null ? 0 : _money(json['discount']),
      discountLabel: json['discount_label'] as String? ?? '',
      couponCode: json['coupon_code'] as String? ?? '',
      total: _money(json['total']),
      currency: json['currency'] as String? ?? 'DZD',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => OrderLineModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      shipping: json['shipping'] as Map<String, dynamic>?,
      timeline:
          (json['timeline'] as List<dynamic>?)
              ?.map(
                (e) => TimelineStepModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      trackingNumber: json['tracking_number'] as String? ?? '',
      trackingUrl: json['tracking_url'] as String?,
      carrierStatus: json['carrier_status'] as String? ?? '',
      awaitingCall: json['awaiting_call'] as bool? ?? false,
      callbackAt: json['callback_at'] == null
          ? null
          : DateTime.parse(json['callback_at'] as String),
      canCancel: json['can_cancel'] as bool? ?? false,
      canReorder: json['can_reorder'] as bool? ?? false,
      canReview: json['can_review'] as bool? ?? false,
      canSubmitReceipt: json['can_submit_receipt'] as bool? ?? false,
      cancelReasonLabel: json['cancel_reason_label'] as String? ?? '',
    );

Map<String, dynamic> _$OrderDetailModelToJson(_OrderDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'status': instance.status,
      'status_label': instance.statusLabel,
      'created_at': instance.createdAt.toIso8601String(),
      'payment_method_label': instance.paymentMethodLabel,
      'payment_status': instance.paymentStatus,
      'subtotal': instance.subtotal,
      'shipping_fee': instance.shippingFee,
      'discount': instance.discount,
      'discount_label': instance.discountLabel,
      'coupon_code': instance.couponCode,
      'total': instance.total,
      'currency': instance.currency,
      'items': instance.items,
      'shipping': instance.shipping,
      'timeline': instance.timeline,
      'tracking_number': instance.trackingNumber,
      'tracking_url': instance.trackingUrl,
      'carrier_status': instance.carrierStatus,
      'awaiting_call': instance.awaitingCall,
      'callback_at': instance.callbackAt?.toIso8601String(),
      'can_cancel': instance.canCancel,
      'can_reorder': instance.canReorder,
      'can_review': instance.canReview,
      'can_submit_receipt': instance.canSubmitReceipt,
      'cancel_reason_label': instance.cancelReasonLabel,
    };
