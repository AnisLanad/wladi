import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../auth/domain/auth_status.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../catalog/domain/catalog_entities.dart';
import '../domain/cart_entities.dart';
import '../domain/cart_repository.dart';
import 'cart_local_storage.dart';
import 'datasources/cart_remote_datasource.dart';

/// Panier d'un compte : tout passe par l'API.
class RemoteCartRepository implements CartRepository {
  RemoteCartRepository(this._remote, this._local);

  final CartRemoteDataSource _remote;
  final CartLocalStorage _local;

  @override
  Future<Cart> fetch() => _remote.fetch();

  @override
  Future<Cart> add({
    required String productId,
    int? variantId,
    int quantity = 1,
  }) => _remote.add(
    productId: productId,
    variantId: variantId,
    quantity: quantity,
  );

  @override
  Future<Cart> updateQuantity(CartLine line, int quantity) =>
      _remote.updateItem(line.id!, quantity: quantity);

  @override
  Future<Cart> setSelected(CartLine line, bool selected) =>
      _remote.updateItem(line.id!, selected: selected);

  @override
  Future<Cart> selectAll(bool selected) => _remote.selectAll(selected);

  @override
  Future<Cart> remove(CartLine line) => _remote.removeItem(line.id!);

  @override
  Future<Cart> clear() async {
    await _remote.clear();
    return Cart.empty;
  }

  @override
  Future<Cart> mergeGuestCart() async {
    final entries = _local.read();
    if (entries.isEmpty) return _remote.fetch();
    final merged = await _remote.merge(entries);
    await _local.clear();
    return merged;
  }

  @override
  Future<List<Product>> recommendations(List<String> productIds) =>
      _remote.recommendations(productIds);
}

/// Panier d'un invité : lignes en `shared_preferences`, prix / stock / totaux
/// calculés par le serveur (`POST /api/cart/preview`).
class GuestCartRepository implements CartRepository {
  GuestCartRepository(this._remote, this._local);

  final CartRemoteDataSource _remote;
  final CartLocalStorage _local;

  @override
  Future<Cart> fetch() async {
    final entries = _local.read();
    final cart = await _remote.preview(entries);
    await _sync(entries, cart);
    return cart;
  }

  @override
  Future<Cart> add({
    required String productId,
    int? variantId,
    int quantity = 1,
  }) async {
    // Le serveur résout la variante par défaut et donne les bornes de stock.
    final resolved = await _remote.preview([
      GuestCartEntry(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      ),
    ]);
    if (resolved.items.isEmpty) {
      throw const NotFoundFailure("Ce produit n'est plus disponible.");
    }
    final line = resolved.items.first;
    final entries = _local.read();
    final index = entries.indexWhere((e) => e.key == line.key);
    final total = quantity + (index >= 0 ? entries[index].quantity : 0);
    _ensureOrderable(line, total);
    if (index >= 0) entries.removeAt(index);
    await _local.write([
      GuestCartEntry(
        productId: line.productId,
        variantId: line.variantId,
        quantity: total,
      ),
      ...entries,
    ]);
    return fetch();
  }

  @override
  Future<Cart> updateQuantity(CartLine line, int quantity) async {
    if (quantity > line.quantity) _ensureOrderable(line, quantity);
    return _update(line, (e) => e.copyWith(quantity: quantity));
  }

  @override
  Future<Cart> setSelected(CartLine line, bool selected) =>
      _update(line, (e) => e.copyWith(selected: selected));

  @override
  Future<Cart> selectAll(bool selected) async {
    await _local.write([
      for (final entry in _local.read()) entry.copyWith(selected: selected),
    ]);
    return fetch();
  }

  @override
  Future<Cart> remove(CartLine line) async {
    await _local.write(_local.read()..removeWhere((e) => e.key == line.key));
    return fetch();
  }

  @override
  Future<Cart> clear() async {
    await _local.clear();
    return Cart.empty;
  }

  @override
  Future<Cart> mergeGuestCart() => fetch();

  @override
  Future<List<Product>> recommendations(List<String> productIds) =>
      _remote.recommendations(productIds);

  Future<Cart> _update(
    CartLine line,
    GuestCartEntry Function(GuestCartEntry) change,
  ) async {
    await _local.write([
      for (final entry in _local.read())
        entry.key == line.key ? change(entry) : entry,
    ]);
    return fetch();
  }

  /// Mêmes règles que le serveur (`services.check_quantity`).
  void _ensureOrderable(CartLine line, int quantity) {
    switch (line.status) {
      case CartLineStatus.unavailable:
        throw const BusinessFailure(
          "Ce produit n'est plus disponible.",
          code: 'PRODUCT_UNAVAILABLE',
        );
      case CartLineStatus.outOfStock:
        throw const BusinessFailure(
          'Ce produit est en rupture de stock.',
          code: 'OUT_OF_STOCK',
        );
      case CartLineStatus.available || CartLineStatus.insufficientStock:
        if (quantity <= line.maxQuantity) return;
        // `maxQuantity` = min(stock, maximum par article) : on nomme la
        // contrainte la plus stricte.
        final stock = line.availableStock;
        if (stock != null && stock <= line.maxQuantity) {
          throw BusinessFailure(
            'Stock insuffisant : $stock disponible(s).',
            code: 'INSUFFICIENT_STOCK',
          );
        }
        throw BusinessFailure(
          'Quantité maximale par article : ${line.maxQuantity}.',
          code: 'MAX_QUANTITY_EXCEEDED',
        );
    }
  }

  /// Retire du stockage local les produits disparus et mémorise la variante
  /// résolue par le serveur.
  Future<void> _sync(List<GuestCartEntry> entries, Cart cart) async {
    final byProduct = <String, List<CartLine>>{};
    for (final line in cart.items) {
      byProduct.putIfAbsent(line.productId, () => []).add(line);
    }
    final synced = <GuestCartEntry>[];
    for (final entry in entries) {
      final lines = byProduct[entry.productId] ?? const [];
      final exact = lines.where((l) => l.variantId == entry.variantId);
      final match = exact.isNotEmpty
          ? exact.first
          : (entry.variantId == null && lines.isNotEmpty ? lines.first : null);
      if (match == null) continue;
      synced.add(entry.copyWith(variantId: match.variantId));
    }
    if (synced.length != entries.length || !_sameEntries(synced, entries)) {
      await _local.write(synced);
    }
  }

  bool _sameEntries(List<GuestCartEntry> a, List<GuestCartEntry> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Implémentation choisie d'après la session courante.
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final remote = ref.watch(cartRemoteDataSourceProvider);
  final local = ref.watch(cartLocalStorageProvider);
  return ref.watch(authStatusProvider) == AuthStatus.authenticated
      ? RemoteCartRepository(remote, local)
      : GuestCartRepository(remote, local);
});
