import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_entities.freezed.dart';

/// État d'une ligne, calculé par le serveur à chaque lecture.
enum CartLineStatus {
  available,

  /// Produit dépublié / archivé.
  unavailable,
  outOfStock,

  /// Quantité supérieure au stock (ou au maximum par article).
  insufficientStock;

  static CartLineStatus fromApi(String? value) => switch (value) {
    'unavailable' => CartLineStatus.unavailable,
    'out_of_stock' => CartLineStatus.outOfStock,
    'insufficient_stock' => CartLineStatus.insufficientStock,
    _ => CartLineStatus.available,
  };
}

/// Ligne du panier (component set `cart cards`).
@freezed
abstract class CartLine with _$CartLine {
  const factory CartLine({
    /// Identifiant serveur ; `null` pour le panier local d'un invité.
    String? id,
    required String productId,
    required String slug,
    required String name,
    String? categoryName,
    String? thumbnailUrl,
    double? compareAtPrice,
    int? variantId,
    String? size,
    String? color,
    required int quantity,
    @Default(true) bool selected,
    required double unitPrice,
    required double lineTotal,
    @Default(false) bool priceChanged,
    double? previousPrice,
    @Default(CartLineStatus.available) CartLineStatus status,

    /// `null` : pas de limite de stock (précommande).
    int? availableStock,
    required int maxQuantity,
    @Default(false) bool isBackorder,
    int? backorderLeadTime,

    /// Type de pièce pour l'essayage virtuel (`top`, `bottom`...), `null` si
    /// l'article ne peut pas être essayé sur le mannequin (Module 15).
    String? tryonSlot,
  }) = _CartLine;

  const CartLine._();

  /// Clé d'une ligne indépendante du serveur (produit + variante).
  String get key => lineKey(productId, variantId);

  bool get isOrderable => status == CartLineStatus.available;

  bool get canIncrement => isOrderable && quantity < maxQuantity;

  /// Essayable sur le mannequin (produit encore publié).
  bool get canTryOn => tryonSlot != null && status != CartLineStatus.unavailable;

  static String lineKey(String productId, int? variantId) =>
      '$productId:${variantId ?? '-'}';
}

@freezed
abstract class CartSummary with _$CartSummary {
  const factory CartSummary({
    /// Nombre de lignes (« Panier (n) », badge de la bottom nav).
    @Default(0) int count,
    @Default(0) int quantity,

    /// Lignes cochées (« Commander (n) »).
    @Default(0) int selectedCount,
    @Default(0) double subtotal,
    @Default(0) double savings,
    @Default(0) double discount,
    @Default(0) double total,
    @Default('DZD') String currency,
    @Default(10) int maxQtyPerOrder,
    @Default(false) bool hasIssues,
    @Default(false) bool canCheckout,
  }) = _CartSummary;
}

@freezed
abstract class Cart with _$Cart {
  const factory Cart({
    @Default(<CartLine>[]) List<CartLine> items,
    @Default(CartSummary()) CartSummary summary,
  }) = _Cart;

  const Cart._();

  static const empty = Cart();

  bool get isEmpty => items.isEmpty;

  bool get allSelected => items.isNotEmpty && items.every((l) => l.selected);

  /// Lignes cochées mais non commandables : bloquent le checkout.
  List<CartLine> get blockingLines =>
      items.where((l) => l.selected && !l.isOrderable).toList();

  CartLine? lineFor(String productId, int? variantId) {
    final key = CartLine.lineKey(productId, variantId);
    for (final line in items) {
      if (line.key == key) return line;
    }
    return null;
  }

  /// Remplace des lignes puis recalcule les totaux côté client (mise à jour
  /// optimiste, en attendant la réponse du serveur qui fait foi).
  Cart withItems(List<CartLine> lines) {
    final updated = [
      for (final line in lines)
        line.copyWith(
          lineTotal: line.unitPrice * line.quantity,
          status: _statusFor(line),
        ),
    ];
    final selected = updated.where((l) => l.selected).toList();
    final orderable = selected.where((l) => l.isOrderable).toList();
    final subtotal = orderable.fold<double>(0, (sum, l) => sum + l.lineTotal);
    final savings = orderable.fold<double>(0, (sum, l) {
      final compare = l.compareAtPrice;
      return compare != null && compare > l.unitPrice
          ? sum + (compare - l.unitPrice) * l.quantity
          : sum;
    });
    return Cart(
      items: updated,
      summary: summary.copyWith(
        count: updated.length,
        quantity: updated.fold(0, (sum, l) => sum + l.quantity),
        selectedCount: selected.length,
        subtotal: subtotal,
        savings: savings,
        total: subtotal - summary.discount,
        hasIssues: updated.any((l) => !l.isOrderable),
        canCheckout: selected.isNotEmpty && orderable.length == selected.length,
      ),
    );
  }

  static CartLineStatus _statusFor(CartLine line) => switch (line.status) {
    CartLineStatus.available || CartLineStatus.insufficientStock =>
      line.quantity > line.maxQuantity
          ? CartLineStatus.insufficientStock
          : CartLineStatus.available,
    final other => other,
  };
}

/// Ligne du panier local d'un invité (`shared_preferences`).
@freezed
abstract class GuestCartEntry with _$GuestCartEntry {
  const factory GuestCartEntry({
    required String productId,
    int? variantId,
    required int quantity,
    @Default(true) bool selected,
  }) = _GuestCartEntry;

  const GuestCartEntry._();

  String get key => CartLine.lineKey(productId, variantId);

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'variant_id': variantId,
    'quantity': quantity,
    'selected': selected,
  };

  static GuestCartEntry? tryParse(Object? json) {
    if (json is! Map) return null;
    final productId = json['product_id'];
    final quantity = json['quantity'];
    if (productId is! String || quantity is! num || quantity < 1) return null;
    final variantId = json['variant_id'];
    return GuestCartEntry(
      productId: productId,
      variantId: variantId is num ? variantId.toInt() : null,
      quantity: quantity.toInt(),
      selected: json['selected'] != false,
    );
  }
}
