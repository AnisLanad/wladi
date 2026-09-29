// Les annotations `@JsonKey` sur les paramètres d'une factory freezed sont
// correctes (reportées sur les champs générés).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/formatters.dart';
import '../../../addresses/domain/shipping_entities.dart';
import '../../domain/checkout_entities.dart';

part 'checkout_models.freezed.dart';
part 'checkout_models.g.dart';

// Montants : chaînes « 600.00 » côté API.
double _money(Object? value) => Formatters.parseAmount(value);

@freezed
abstract class BankDetailsModel with _$BankDetailsModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory BankDetailsModel({
    @Default('') String bankName,
    @Default('') String ccpAccount,
    @Default('') String rib,
    @Default('') String accountHolder,
  }) = _BankDetailsModel;

  const BankDetailsModel._();

  factory BankDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$BankDetailsModelFromJson(json);

  BankDetails toEntity() => BankDetails(
    bankName: bankName,
    ccpAccount: ccpAccount,
    rib: rib,
    accountHolder: accountHolder,
  );
}

@freezed
abstract class PaymentMethodModel with _$PaymentMethodModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PaymentMethodModel({
    required String code,
    required String label,
    @Default('') String description,
    @Default(true) bool enabled,
  }) = _PaymentMethodModel;

  const PaymentMethodModel._();

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodModelFromJson(json);

  PaymentMethodOption toEntity() => PaymentMethodOption(
    method: PaymentMethod.fromApi(code),
    label: label,
    description: description,
    enabled: enabled,
  );
}

/// `GET /api/payment-methods` (et bloc `payment` de l'aperçu).
@freezed
abstract class PaymentOptionsModel with _$PaymentOptionsModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PaymentOptionsModel({
    @Default([]) List<PaymentMethodModel> methods,
    @Default(BankDetailsModel()) BankDetailsModel bankDetails,
    @Default(24) int receiptValidationHours,
  }) = _PaymentOptionsModel;

  const PaymentOptionsModel._();

  factory PaymentOptionsModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentOptionsModelFromJson(json);

  PaymentOptions toEntity() => PaymentOptions(
    methods: [for (final m in methods) m.toEntity()],
    bankDetails: bankDetails.toEntity(),
    receiptValidationHours: receiptValidationHours,
  );
}

/// Ligne de l'aperçu (même format que les lignes du panier).
@freezed
abstract class CheckoutLineModel with _$CheckoutLineModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CheckoutLineModel({
    required Map<String, dynamic> product,
    String? size,
    String? color,
    required int quantity,
    @JsonKey(fromJson: _money) required double unitPrice,
    @JsonKey(fromJson: _money) required double lineTotal,
  }) = _CheckoutLineModel;

  const CheckoutLineModel._();

  factory CheckoutLineModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutLineModelFromJson(json);

  CheckoutLine toEntity() {
    final category = product['category'];
    return CheckoutLine(
      productName: product['name'] as String? ?? '',
      categoryName: category is Map ? category['name'] as String? ?? '' : '',
      thumbnail: product['thumbnail'] as String?,
      size: size,
      color: color,
      quantity: quantity,
      unitPrice: unitPrice,
      lineTotal: lineTotal,
    );
  }
}

@freezed
abstract class CheckoutSummaryModel with _$CheckoutSummaryModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CheckoutSummaryModel({
    required int itemCount,
    @JsonKey(fromJson: _money) required double subtotal,
    @JsonKey(fromJson: _money) required double shippingFee,
    @JsonKey(fromJson: _money) @Default(0) double tax,
    @JsonKey(fromJson: _money) @Default(0) double discount,
    @Default('') String discountLabel,
    @Default('') String couponCode,
    Map<String, dynamic>? coupon,
    @JsonKey(fromJson: _money) required double total,
    @Default('DZD') String currency,
  }) = _CheckoutSummaryModel;

  const CheckoutSummaryModel._();

  factory CheckoutSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutSummaryModelFromJson(json);

  CheckoutSummary toEntity() => CheckoutSummary(
    itemCount: itemCount,
    subtotal: subtotal,
    shippingFee: shippingFee,
    tax: tax,
    discount: discount,
    discountLabel: discountLabel,
    couponCode: couponCode,
    couponFreeShipping: coupon?['free_shipping'] == true,
    total: total,
    currency: currency,
  );
}

/// `POST /api/orders/preview`.
@freezed
abstract class CheckoutPreviewModel with _$CheckoutPreviewModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CheckoutPreviewModel({
    required List<CheckoutLineModel> items,
    required Map<String, dynamic> address,
    required Map<String, dynamic> delivery,
    String? paymentMethod,
    required CheckoutSummaryModel summary,
    required PaymentOptionsModel payment,
  }) = _CheckoutPreviewModel;

  const CheckoutPreviewModel._();

  factory CheckoutPreviewModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutPreviewModelFromJson(json);

  CheckoutPreview toEntity() {
    final commune = address['commune'];
    final wilaya = address['wilaya'];
    final stopdesk = delivery['stopdesk'];
    return CheckoutPreview(
      lines: [for (final item in items) item.toEntity()],
      address: CheckoutAddress(
        id: address['id'] as String? ?? '',
        fullName: address['full_name'] as String? ?? '',
        phone: address['phone'] as String? ?? '',
        line: [
          address['street'],
          if (commune is Map) commune['name'],
          if (wilaya is Map) wilaya['name'],
        ].whereType<String>().where((s) => s.isNotEmpty).join(', '),
      ),
      mode: DeliveryMode.fromApi(delivery['mode'] as String?),
      freeShipping: delivery['is_free'] == true,
      deliveryDays: delivery['delivery_days'] as String? ?? '',
      stopdeskName: stopdesk is Map ? stopdesk['name'] as String? : null,
      paymentMethod: paymentMethod == null
          ? null
          : PaymentMethod.fromApi(paymentMethod),
      summary: summary.toEntity(),
      payment: payment.toEntity(),
    );
  }
}

@freezed
abstract class OrderReceiptModel with _$OrderReceiptModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory OrderReceiptModel({
    required String status,
    @Default('') String contentType,
    DateTime? submittedAt,
    @Default('') String rejectionReason,
  }) = _OrderReceiptModel;

  const OrderReceiptModel._();

  factory OrderReceiptModel.fromJson(Map<String, dynamic> json) =>
      _$OrderReceiptModelFromJson(json);

  OrderReceipt toEntity() => OrderReceipt(
    status: ReceiptStatus.fromApi(status),
    contentType: contentType,
    submittedAt: submittedAt,
    rejectionReason: rejectionReason,
  );
}

/// `GET /api/orders/<id>` (champs utiles au checkout).
@freezed
abstract class PlacedOrderModel with _$PlacedOrderModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory PlacedOrderModel({
    required String id,
    required String number,
    required String status,
    @Default('') String statusLabel,
    required String paymentMethod,
    required String paymentStatus,
    @JsonKey(fromJson: _money) required double total,
    @Default('DZD') String currency,
    @Default(false) bool canCancel,
    @Default(false) bool canSubmitReceipt,
    @Default(24) int receiptValidationHours,
    BankDetailsModel? bankDetails,
    OrderReceiptModel? receipt,
  }) = _PlacedOrderModel;

  const PlacedOrderModel._();

  factory PlacedOrderModel.fromJson(Map<String, dynamic> json) =>
      _$PlacedOrderModelFromJson(json);

  PlacedOrder toEntity() => PlacedOrder(
    id: id,
    number: number,
    status: status,
    statusLabel: statusLabel,
    paymentMethod: PaymentMethod.fromApi(paymentMethod),
    paymentStatus: paymentStatus,
    total: total,
    currency: currency,
    canCancel: canCancel,
    canSubmitReceipt: canSubmitReceipt,
    receiptValidationHours: receiptValidationHours,
    bankDetails: bankDetails?.toEntity(),
    receipt: receipt?.toEntity(),
  );
}
