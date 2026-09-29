// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BankDetailsModel _$BankDetailsModelFromJson(Map<String, dynamic> json) =>
    _BankDetailsModel(
      bankName: json['bank_name'] as String? ?? '',
      ccpAccount: json['ccp_account'] as String? ?? '',
      rib: json['rib'] as String? ?? '',
      accountHolder: json['account_holder'] as String? ?? '',
    );

Map<String, dynamic> _$BankDetailsModelToJson(_BankDetailsModel instance) =>
    <String, dynamic>{
      'bank_name': instance.bankName,
      'ccp_account': instance.ccpAccount,
      'rib': instance.rib,
      'account_holder': instance.accountHolder,
    };

_PaymentMethodModel _$PaymentMethodModelFromJson(Map<String, dynamic> json) =>
    _PaymentMethodModel(
      code: json['code'] as String,
      label: json['label'] as String,
      description: json['description'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? true,
    );

Map<String, dynamic> _$PaymentMethodModelToJson(_PaymentMethodModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'label': instance.label,
      'description': instance.description,
      'enabled': instance.enabled,
    };

_PaymentOptionsModel _$PaymentOptionsModelFromJson(
  Map<String, dynamic> json,
) => _PaymentOptionsModel(
  methods:
      (json['methods'] as List<dynamic>?)
          ?.map((e) => PaymentMethodModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  bankDetails: json['bank_details'] == null
      ? const BankDetailsModel()
      : BankDetailsModel.fromJson(json['bank_details'] as Map<String, dynamic>),
  receiptValidationHours:
      (json['receipt_validation_hours'] as num?)?.toInt() ?? 24,
);

Map<String, dynamic> _$PaymentOptionsModelToJson(
  _PaymentOptionsModel instance,
) => <String, dynamic>{
  'methods': instance.methods,
  'bank_details': instance.bankDetails,
  'receipt_validation_hours': instance.receiptValidationHours,
};

_CheckoutLineModel _$CheckoutLineModelFromJson(Map<String, dynamic> json) =>
    _CheckoutLineModel(
      product: json['product'] as Map<String, dynamic>,
      size: json['size'] as String?,
      color: json['color'] as String?,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: _money(json['unit_price']),
      lineTotal: _money(json['line_total']),
    );

Map<String, dynamic> _$CheckoutLineModelToJson(_CheckoutLineModel instance) =>
    <String, dynamic>{
      'product': instance.product,
      'size': instance.size,
      'color': instance.color,
      'quantity': instance.quantity,
      'unit_price': instance.unitPrice,
      'line_total': instance.lineTotal,
    };

_CheckoutSummaryModel _$CheckoutSummaryModelFromJson(
  Map<String, dynamic> json,
) => _CheckoutSummaryModel(
  itemCount: (json['item_count'] as num).toInt(),
  subtotal: _money(json['subtotal']),
  shippingFee: _money(json['shipping_fee']),
  tax: json['tax'] == null ? 0 : _money(json['tax']),
  discount: json['discount'] == null ? 0 : _money(json['discount']),
  discountLabel: json['discount_label'] as String? ?? '',
  couponCode: json['coupon_code'] as String? ?? '',
  coupon: json['coupon'] as Map<String, dynamic>?,
  total: _money(json['total']),
  currency: json['currency'] as String? ?? 'DZD',
);

Map<String, dynamic> _$CheckoutSummaryModelToJson(
  _CheckoutSummaryModel instance,
) => <String, dynamic>{
  'item_count': instance.itemCount,
  'subtotal': instance.subtotal,
  'shipping_fee': instance.shippingFee,
  'tax': instance.tax,
  'discount': instance.discount,
  'discount_label': instance.discountLabel,
  'coupon_code': instance.couponCode,
  'coupon': instance.coupon,
  'total': instance.total,
  'currency': instance.currency,
};

_CheckoutPreviewModel _$CheckoutPreviewModelFromJson(
  Map<String, dynamic> json,
) => _CheckoutPreviewModel(
  items: (json['items'] as List<dynamic>)
      .map((e) => CheckoutLineModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  address: json['address'] as Map<String, dynamic>,
  delivery: json['delivery'] as Map<String, dynamic>,
  paymentMethod: json['payment_method'] as String?,
  summary: CheckoutSummaryModel.fromJson(
    json['summary'] as Map<String, dynamic>,
  ),
  payment: PaymentOptionsModel.fromJson(
    json['payment'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$CheckoutPreviewModelToJson(
  _CheckoutPreviewModel instance,
) => <String, dynamic>{
  'items': instance.items,
  'address': instance.address,
  'delivery': instance.delivery,
  'payment_method': instance.paymentMethod,
  'summary': instance.summary,
  'payment': instance.payment,
};

_OrderReceiptModel _$OrderReceiptModelFromJson(Map<String, dynamic> json) =>
    _OrderReceiptModel(
      status: json['status'] as String,
      contentType: json['content_type'] as String? ?? '',
      submittedAt: json['submitted_at'] == null
          ? null
          : DateTime.parse(json['submitted_at'] as String),
      rejectionReason: json['rejection_reason'] as String? ?? '',
    );

Map<String, dynamic> _$OrderReceiptModelToJson(_OrderReceiptModel instance) =>
    <String, dynamic>{
      'status': instance.status,
      'content_type': instance.contentType,
      'submitted_at': instance.submittedAt?.toIso8601String(),
      'rejection_reason': instance.rejectionReason,
    };

_PlacedOrderModel _$PlacedOrderModelFromJson(Map<String, dynamic> json) =>
    _PlacedOrderModel(
      id: json['id'] as String,
      number: json['number'] as String,
      status: json['status'] as String,
      statusLabel: json['status_label'] as String? ?? '',
      paymentMethod: json['payment_method'] as String,
      paymentStatus: json['payment_status'] as String,
      total: _money(json['total']),
      currency: json['currency'] as String? ?? 'DZD',
      canCancel: json['can_cancel'] as bool? ?? false,
      canSubmitReceipt: json['can_submit_receipt'] as bool? ?? false,
      receiptValidationHours:
          (json['receipt_validation_hours'] as num?)?.toInt() ?? 24,
      bankDetails: json['bank_details'] == null
          ? null
          : BankDetailsModel.fromJson(
              json['bank_details'] as Map<String, dynamic>,
            ),
      receipt: json['receipt'] == null
          ? null
          : OrderReceiptModel.fromJson(json['receipt'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PlacedOrderModelToJson(_PlacedOrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'status': instance.status,
      'status_label': instance.statusLabel,
      'payment_method': instance.paymentMethod,
      'payment_status': instance.paymentStatus,
      'total': instance.total,
      'currency': instance.currency,
      'can_cancel': instance.canCancel,
      'can_submit_receipt': instance.canSubmitReceipt,
      'receipt_validation_hours': instance.receiptValidationHours,
      'bank_details': instance.bankDetails,
      'receipt': instance.receipt,
    };
