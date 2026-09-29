// Les annotations `@JsonKey` sur les paramètres d'une factory freezed sont
// correctes (reportées sur les champs générés).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/order_entities.dart';

part 'order_models.freezed.dart';
part 'order_models.g.dart';

// Montants : chaînes « 600.00 » côté API.
double _money(Object? value) => Formatters.parseAmount(value);

/// Ligne de `GET /api/orders`.
@freezed
abstract class OrderSummaryModel with _$OrderSummaryModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory OrderSummaryModel({
    required String id,
    required String number,
    required String status,
    @JsonKey(fromJson: _money) required double total,
    @Default('DZD') String currency,
    @Default(0) int itemCount,
    required DateTime createdAt,
    String? thumbnail,
    @Default([]) List<String> itemNames,
    @Default('') String trackingNumber,
  }) = _OrderSummaryModel;

  const OrderSummaryModel._();

  factory OrderSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$OrderSummaryModelFromJson(json);

  OrderSummary toEntity() => OrderSummary(
    id: id,
    number: number,
    status: OrderStatus.fromApi(status),
    total: total,
    currency: currency,
    itemCount: itemCount,
    createdAt: createdAt,
    thumbnail: thumbnail,
    itemNames: itemNames,
    trackingNumber: trackingNumber,
  );
}

/// `{ data: [...], meta: { page, limit, total, counts } }`.
OrderPage orderPageFromJson(Map<String, dynamic> json) {
  final meta = json['meta'] as Map<String, dynamic>? ?? const {};
  final counts = meta['counts'] as Map<String, dynamic>? ?? const {};
  return OrderPage(
    items: [
      for (final row in json['data'] as List? ?? const [])
        OrderSummaryModel.fromJson(row as Map<String, dynamic>).toEntity(),
    ],
    page: (meta['page'] as num?)?.toInt() ?? 1,
    total: (meta['total'] as num?)?.toInt() ?? 0,
    counts: {
      for (final tab in OrdersTab.values)
        if (counts[tab.apiValue] is num)
          tab: (counts[tab.apiValue] as num).toInt(),
    },
  );
}

@freezed
abstract class TimelineStepModel with _$TimelineStepModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TimelineStepModel({
    required String status,
    @Default('') String label,
    DateTime? at,
    @Default(false) bool done,
  }) = _TimelineStepModel;

  const TimelineStepModel._();

  factory TimelineStepModel.fromJson(Map<String, dynamic> json) =>
      _$TimelineStepModelFromJson(json);

  TimelineStep toEntity() {
    final parsed = OrderStatus.fromApi(status);
    return TimelineStep(
      status: parsed,
      // Libellés de la maquette (« Expédiée via Yalidine »).
      label: parsed.timelineLabel,
      at: at,
      done: done,
    );
  }
}

@freezed
abstract class OrderLineModel with _$OrderLineModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory OrderLineModel({
    String? productId,
    @Default('') String productSlug,
    required String name,
    @Default('') String category,
    String? image,
    String? size,
    String? color,
    required int quantity,
    @JsonKey(fromJson: _money) required double unitPrice,
    @JsonKey(fromJson: _money) required double lineTotal,
    String? reviewStatus,
    @Default(false) bool canReview,
  }) = _OrderLineModel;

  const OrderLineModel._();

  factory OrderLineModel.fromJson(Map<String, dynamic> json) =>
      _$OrderLineModelFromJson(json);

  OrderLine toEntity() => OrderLine(
    productId: productId,
    productSlug: productSlug,
    name: name,
    category: category,
    image: image,
    size: size,
    color: color,
    quantity: quantity,
    unitPrice: unitPrice,
    lineTotal: lineTotal,
    reviewStatus: reviewStatus,
    canReview: canReview,
  );
}

/// Instantané `shipping` de la commande (JSON libre côté API).
OrderShipping orderShippingFromJson(Map<String, dynamic>? json) {
  if (json == null) return const OrderShipping();
  String name(Object? value) =>
      value is Map ? (value['name'] as String? ?? '') : '';
  final stopdesk = json['stopdesk'];
  return OrderShipping(
    fullName: [
      json['first_name'],
      json['last_name'],
    ].whereType<String>().where((s) => s.isNotEmpty).join(' '),
    phone: json['phone'] as String? ?? '',
    line: [
      json['street'] as String?,
      name(json['commune']),
      name(json['wilaya']),
    ].whereType<String>().where((s) => s.isNotEmpty).join(', '),
    modeLabel: json['mode_label'] as String? ?? '',
    stopdeskName: stopdesk is Map ? stopdesk['name'] as String? : null,
  );
}

/// `GET /api/orders/<id>` (champs du suivi).
@freezed
abstract class OrderDetailModel with _$OrderDetailModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory OrderDetailModel({
    required String id,
    required String number,
    required String status,
    @Default('') String statusLabel,
    required DateTime createdAt,
    @Default('') String paymentMethodLabel,
    @Default('') String paymentStatus,
    @JsonKey(fromJson: _money) required double subtotal,
    @JsonKey(fromJson: _money) required double shippingFee,
    @JsonKey(fromJson: _money) @Default(0) double discount,
    @Default('') String discountLabel,
    @Default('') String couponCode,
    @JsonKey(fromJson: _money) required double total,
    @Default('DZD') String currency,
    @Default([]) List<OrderLineModel> items,
    Map<String, dynamic>? shipping,
    @Default([]) List<TimelineStepModel> timeline,
    @Default('') String trackingNumber,
    String? trackingUrl,
    @Default('') String carrierStatus,
    @Default(false) bool awaitingCall,
    DateTime? callbackAt,
    @Default(false) bool canCancel,
    @Default(false) bool canReorder,
    @Default(false) bool canReview,
    @Default(false) bool canSubmitReceipt,
    @Default('') String cancelReasonLabel,
  }) = _OrderDetailModel;

  const OrderDetailModel._();

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) =>
      _$OrderDetailModelFromJson(json);

  OrderDetail toEntity() => OrderDetail(
    id: id,
    number: number,
    status: OrderStatus.fromApi(status),
    statusLabel: statusLabel,
    createdAt: createdAt,
    paymentMethodLabel: paymentMethodLabel,
    paymentStatus: paymentStatus,
    subtotal: subtotal,
    shippingFee: shippingFee,
    discount: discount,
    discountLabel: discountLabel,
    couponCode: couponCode,
    total: total,
    currency: currency,
    items: [for (final item in items) item.toEntity()],
    shipping: orderShippingFromJson(shipping),
    timeline: [for (final step in timeline) step.toEntity()],
    trackingNumber: trackingNumber,
    trackingUrl: trackingUrl,
    carrierStatus: carrierStatus,
    awaitingCall: awaitingCall,
    callbackAt: callbackAt,
    canCancel: canCancel,
    canReorder: canReorder,
    canReview: canReview,
    canSubmitReceipt: canSubmitReceipt,
    cancelReasonLabel: cancelReasonLabel,
  );
}

/// `{ added: [...], skipped: [{name, reason}] }`.
ReorderResult reorderResultFromJson(Map<String, dynamic> json) => ReorderResult(
  addedCount: (json['added'] as List? ?? const []).length,
  skipped: [
    for (final row in json['skipped'] as List? ?? const [])
      if (row is Map && row['name'] is String) row['name'] as String,
  ],
);
