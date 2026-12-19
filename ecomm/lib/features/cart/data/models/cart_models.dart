// Les annotations `@JsonKey` sur les paramètres d'une factory freezed sont
// correctes (reportées sur les champs générés).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/media_url.dart';
import '../../domain/cart_entities.dart';

part 'cart_models.freezed.dart';
part 'cart_models.g.dart';

// Montants : chaînes « 3500.00 » côté API.
double _money(Object? value) => Formatters.parseAmount(value);
double? _moneyOrNull(Object? value) =>
    value == null ? null : Formatters.parseAmount(value);

@freezed
abstract class CartProductModel with _$CartProductModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CartProductModel({
    required String id,
    required String slug,
    required String name,
    Map<String, dynamic>? category,
    String? thumbnail,
    @JsonKey(fromJson: _moneyOrNull) double? compareAtPrice,
    String? tryonSlot,
  }) = _CartProductModel;

  factory CartProductModel.fromJson(Map<String, dynamic> json) =>
      _$CartProductModelFromJson(json);
}

/// Ligne de `GET /api/cart` (et des autres routes du panier).
@freezed
abstract class CartLineModel with _$CartLineModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CartLineModel({
    String? id,
    required CartProductModel product,
    int? variantId,
    String? size,
    String? color,
    required int quantity,
    @Default(true) bool selected,
    @JsonKey(fromJson: _money) required double unitPrice,
    @JsonKey(fromJson: _money) required double lineTotal,
    @Default(false) bool priceChanged,
    @JsonKey(fromJson: _moneyOrNull) double? previousPrice,
    @Default('available') String status,
    int? availableStock,
    @Default(0) int maxQuantity,
    @Default(false) bool isBackorder,
    int? backorderLeadTime,
  }) = _CartLineModel;

  const CartLineModel._();

  factory CartLineModel.fromJson(Map<String, dynamic> json) =>
      _$CartLineModelFromJson(json);

  CartLine toEntity() => CartLine(
    id: id,
    productId: product.id,
    slug: product.slug,
    name: product.name,
    categoryName: product.category?['name'] as String?,
    thumbnailUrl: resolveMediaUrl(product.thumbnail),
    compareAtPrice: product.compareAtPrice,
    variantId: variantId,
    size: size,
    color: color,
    quantity: quantity,
    selected: selected,
    unitPrice: unitPrice,
    lineTotal: lineTotal,
    priceChanged: priceChanged,
    previousPrice: previousPrice,
    status: CartLineStatus.fromApi(status),
    availableStock: availableStock,
    maxQuantity: maxQuantity,
    isBackorder: isBackorder,
    backorderLeadTime: backorderLeadTime,
    tryonSlot: product.tryonSlot,
  );
}

@freezed
abstract class CartSummaryModel with _$CartSummaryModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CartSummaryModel({
    @Default(0) int count,
    @Default(0) int quantity,
    @Default(0) int selectedCount,
    @JsonKey(fromJson: _money) @Default(0) double subtotal,
    @JsonKey(fromJson: _money) @Default(0) double savings,
    @JsonKey(fromJson: _money) @Default(0) double discount,
    @JsonKey(fromJson: _money) @Default(0) double total,
    @Default('DZD') String currency,
    @Default(10) int maxQtyPerOrder,
    @Default(false) bool hasIssues,
    @Default(false) bool canCheckout,
  }) = _CartSummaryModel;

  const CartSummaryModel._();

  factory CartSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$CartSummaryModelFromJson(json);

  CartSummary toEntity() => CartSummary(
    count: count,
    quantity: quantity,
    selectedCount: selectedCount,
    subtotal: subtotal,
    savings: savings,
    discount: discount,
    total: total,
    currency: currency,
    maxQtyPerOrder: maxQtyPerOrder,
    hasIssues: hasIssues,
    canCheckout: canCheckout,
  );
}

@freezed
abstract class CartModel with _$CartModel {
  const factory CartModel({
    @Default(<CartLineModel>[]) List<CartLineModel> items,
    @Default(CartSummaryModel()) CartSummaryModel summary,
  }) = _CartModel;

  const CartModel._();

  factory CartModel.fromJson(Map<String, dynamic> json) =>
      _$CartModelFromJson(json);

  Cart toEntity() => Cart(
    items: items.map((line) => line.toEntity()).toList(),
    summary: summary.toEntity(),
  );
}
