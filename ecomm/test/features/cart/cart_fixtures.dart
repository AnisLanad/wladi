import 'package:ecomm/features/cart/domain/cart_entities.dart';

/// Ligne de test (valeurs par défaut : 2 x 1000 DZD, stock 5, max 10).
CartLine line(
  String productId, {
  String? id,
  int? variantId,
  int quantity = 1,
  bool selected = true,
  double unitPrice = 1000,
  double? compareAtPrice,
  CartLineStatus status = CartLineStatus.available,
  int? availableStock = 5,
  int maxQuantity = 5,
  String? size,
  String? color,
  bool isBackorder = false,
  int? backorderLeadTime,
  bool priceChanged = false,
  double? previousPrice,
  String? name,
  String? tryonSlot,
}) => CartLine(
  id: id ?? 'id-$productId-${variantId ?? 0}',
  productId: productId,
  slug: 'slug-$productId',
  name: name ?? 'Produit $productId',
  categoryName: 'Catégorie',
  variantId: variantId,
  size: size,
  color: color,
  quantity: quantity,
  selected: selected,
  unitPrice: unitPrice,
  lineTotal: unitPrice * quantity,
  compareAtPrice: compareAtPrice,
  status: status,
  availableStock: availableStock,
  maxQuantity: maxQuantity,
  isBackorder: isBackorder,
  backorderLeadTime: backorderLeadTime,
  priceChanged: priceChanged,
  previousPrice: previousPrice,
  tryonSlot: tryonSlot,
);

/// Panier cohérent (totaux recalculés par `withItems`).
Cart cartOf(List<CartLine> lines) => Cart.empty.withItems(lines);

Map<String, dynamic> lineJson(
  String productId, {
  String? id = 'line-1',
  int? variantId,
  int quantity = 1,
  String status = 'available',
  String unitPrice = '1000.00',
  String? compareAt,
  String? tryonSlot,
}) => {
  'id': id,
  'product': {
    'id': productId,
    'slug': 'slug-$productId',
    'name': 'Produit $productId',
    'category': {'id': 1, 'name': 'Chaussures', 'slug': 'chaussures'},
    'brand': null,
    'thumbnail': null,
    'compare_at_price': compareAt,
    'tryon_slot': tryonSlot,
  },
  'variant_id': variantId,
  'options': {'size': 'M', 'color': 'Noir'},
  'size': 'M',
  'color': 'Noir',
  'quantity': quantity,
  'selected': true,
  'unit_price': unitPrice,
  'line_total': '2000.00',
  'price_changed': false,
  'previous_price': null,
  'status': status,
  'available_stock': 5,
  'max_quantity': 5,
  'is_backorder': false,
  'backorder_lead_time': null,
};

Map<String, dynamic> cartJson(List<Map<String, dynamic>> items) => {
  'items': items,
  'summary': {
    'count': items.length,
    'quantity': items.length,
    'selected_count': items.length,
    'subtotal': '2000.00',
    'savings': '500.00',
    'discount': '0.00',
    'total': '2000.00',
    'currency': 'DZD',
    'max_qty_per_order': 10,
    'has_issues': false,
    'can_checkout': items.isNotEmpty,
  },
};
