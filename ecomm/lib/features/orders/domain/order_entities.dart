import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_entities.freezed.dart';

/// Statut d'une commande (machine à états du back, Module 7).
enum OrderStatus {
  received('received', 'Commande reçue'),
  confirmed('confirmed', 'Confirmée'),
  preparing('preparing', 'En préparation'),
  shipped('shipped', 'Expédiée'),
  outForDelivery('out_for_delivery', 'En cours de livraison'),
  delivered('delivered', 'Livrée'),
  cancelled('cancelled', 'Annulée');

  const OrderStatus(this.apiValue, this.label);

  final String apiValue;

  /// Libellé court (badge « orderStatus »).
  final String label;

  static OrderStatus fromApi(String? value) => OrderStatus.values.firstWhere(
    (status) => status.apiValue == value,
    orElse: () => OrderStatus.received,
  );

  /// Libellé de la timeline (Figma 32).
  String get timelineLabel => switch (this) {
    OrderStatus.received => 'Commande reçue',
    OrderStatus.confirmed => 'Confirmée par téléphone',
    OrderStatus.preparing => 'En préparation',
    OrderStatus.shipped => 'Expédiée via Yalidine',
    OrderStatus.outForDelivery => 'En cours de livraison',
    OrderStatus.delivered => 'Livrée',
    OrderStatus.cancelled => 'Annulée',
  };

  bool get isInProgress =>
      this != OrderStatus.delivered && this != OrderStatus.cancelled;
}

/// Onglets de « Mes achats » (`?tab=` de `GET /api/orders`).
enum OrdersTab {
  inProgress('in_progress', 'En cours'),
  completed('completed', 'Terminées'),
  cancelled('cancelled', 'Annulées');

  const OrdersTab(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// Ligne de « Mes achats ».
@freezed
abstract class OrderSummary with _$OrderSummary {
  const factory OrderSummary({
    required String id,
    required String number,
    required OrderStatus status,
    required double total,
    @Default('DZD') String currency,
    @Default(0) int itemCount,
    required DateTime createdAt,
    String? thumbnail,
    @Default([]) List<String> itemNames,
    @Default('') String trackingNumber,
  }) = _OrderSummary;
}

/// Page de `GET /api/orders` avec les compteurs des onglets.
@freezed
abstract class OrderPage with _$OrderPage {
  const factory OrderPage({
    required List<OrderSummary> items,
    required int page,
    required int total,
    @Default({}) Map<OrdersTab, int> counts,
  }) = _OrderPage;

  const OrderPage._();

  bool get hasMore => items.length < total;
}

/// Étape de la timeline « Progression » (`at` nul = « En attente »).
@freezed
abstract class TimelineStep with _$TimelineStep {
  const factory TimelineStep({
    required OrderStatus status,
    required String label,
    DateTime? at,
    @Default(false) bool done,
  }) = _TimelineStep;
}

/// Article commandé (instantané figé à la commande).
@freezed
abstract class OrderLine with _$OrderLine {
  const factory OrderLine({
    /// Nul si le produit a été retiré du catalogue.
    String? productId,
    @Default('') String productSlug,
    required String name,
    @Default('') String category,
    String? image,
    String? size,
    String? color,
    required int quantity,
    required double unitPrice,
    required double lineTotal,

    /// Avis du client sur ce produit (commande livrée, Module 11) :
    /// `null` (pas d'avis), `pending`, `approved` ou `rejected`.
    String? reviewStatus,
    @Default(false) bool canReview,
  }) = _OrderLine;
}

/// Adresse de livraison (instantané).
@freezed
abstract class OrderShipping with _$OrderShipping {
  const factory OrderShipping({
    @Default('') String fullName,
    @Default('') String phone,
    @Default('') String line,
    @Default('') String modeLabel,
    String? stopdeskName,
  }) = _OrderShipping;
}

/// `GET /api/orders/<id>` : écran « Order tracking » (Figma 32).
@freezed
abstract class OrderDetail with _$OrderDetail {
  const factory OrderDetail({
    required String id,
    required String number,
    required OrderStatus status,
    @Default('') String statusLabel,
    required DateTime createdAt,
    @Default('') String paymentMethodLabel,
    @Default('') String paymentStatus,
    required double subtotal,
    required double shippingFee,
    @Default(0) double discount,
    @Default('') String discountLabel,
    @Default('') String couponCode,
    required double total,
    @Default('DZD') String currency,
    @Default([]) List<OrderLine> items,
    @Default(OrderShipping()) OrderShipping shipping,
    @Default([]) List<TimelineStep> timeline,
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
  }) = _OrderDetail;

  const OrderDetail._();

  bool get isCancelled => status == OrderStatus.cancelled;

  /// Articles pouvant être notés (produit encore au catalogue), un par
  /// produit (plusieurs variantes d'un même produit = un seul avis).
  List<OrderLine> get reviewableLines {
    final seen = <String>{};
    return [
      for (final line in items)
        if (line.productId != null && seen.add(line.productId!)) line,
    ];
  }

  /// Au moins un produit livré n'a pas encore été noté.
  bool get hasPendingReviews => reviewableLines.any((line) => line.canReview);
}

/// Résultat de « Commander à nouveau » (`POST /api/orders/<id>/reorder`).
@freezed
abstract class ReorderResult with _$ReorderResult {
  const factory ReorderResult({
    required int addedCount,
    @Default([]) List<String> skipped,
  }) = _ReorderResult;
}
