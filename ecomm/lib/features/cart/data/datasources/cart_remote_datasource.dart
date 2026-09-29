import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../catalog/data/models/catalog_models.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../domain/cart_entities.dart';
import '../models/cart_models.dart';

/// Appels HTTP du panier (lèvent une `Failure`). Toutes les routes
/// d'écriture renvoient le panier recalculé.
class CartRemoteDataSource {
  CartRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Cart> fetch() async =>
      _cart(await _api.get<Map<String, dynamic>>(ApiEndpoints.cart));

  Future<Cart> add({
    required String productId,
    int? variantId,
    required int quantity,
  }) async => _cart(
    await _api.post<Map<String, dynamic>>(
      ApiEndpoints.cartItems,
      data: {
        'product_id': productId,
        'variant_id': ?variantId,
        'quantity': quantity,
      },
    ),
  );

  Future<Cart> updateItem(
    String itemId, {
    int? quantity,
    bool? selected,
  }) async => _cart(
    await _api.patch<Map<String, dynamic>>(
      ApiEndpoints.cartItem(itemId),
      data: {'quantity': ?quantity, 'selected': ?selected},
    ),
  );

  Future<Cart> removeItem(String itemId) async => _cart(
    await _api.delete<Map<String, dynamic>>(ApiEndpoints.cartItem(itemId)),
  );

  Future<Cart> selectAll(bool selected) async => _cart(
    await _api.patch<Map<String, dynamic>>(
      ApiEndpoints.cart,
      data: {'selected': selected},
    ),
  );

  Future<void> clear() => _api.delete<void>(ApiEndpoints.cart);

  Future<Cart> merge(List<GuestCartEntry> entries) async => _cart(
    await _api.post<Map<String, dynamic>>(
      ApiEndpoints.cartMerge,
      data: {'items': entries.map((e) => e.toJson()).toList()},
    ),
  );

  /// Évalue un panier invité sans le stocker (route publique).
  Future<Cart> preview(List<GuestCartEntry> entries) async {
    if (entries.isEmpty) return Cart.empty;
    return _cart(
      await _api.post<Map<String, dynamic>>(
        ApiEndpoints.cartPreview,
        data: {'items': entries.map((e) => e.toJson()).toList()},
      ),
    );
  }

  Future<List<Product>> recommendations(List<String> productIds) async {
    final json = await _api.get<Map<String, dynamic>>(
      ApiEndpoints.cartRecommendations,
      query: {'product_ids': productIds.join(',')},
    );
    final raw = json['data'];
    return raw is List
        ? raw
              .whereType<Map<String, dynamic>>()
              .map((e) => ProductCardModel.fromJson(e).toEntity())
              .toList()
        : const [];
  }

  Cart _cart(Map<String, dynamic> json) => CartModel.fromJson(json).toEntity();
}

final cartRemoteDataSourceProvider = Provider<CartRemoteDataSource>(
  (ref) => CartRemoteDataSource(ref.watch(apiClientProvider)),
);
