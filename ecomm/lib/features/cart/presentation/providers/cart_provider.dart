import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../auth/domain/auth_status.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../data/cart_repository_impl.dart';
import '../../domain/cart_entities.dart';
import '../../domain/cart_repository.dart';

/// Panier courant : serveur (compte) ou local (invité).
///
/// À la connexion, le panier invité est fusionné dans le compte avant d'être
/// exposé. Les écritures sont sérialisées (une à la fois, dans l'ordre des
/// gestes) ; quantité, sélection et retrait sont appliqués de façon optimiste
/// puis remplacés par la réponse du serveur, ou annulés en cas d'échec.
class CartNotifier extends AsyncNotifier<Cart> {
  Future<void> _queue = Future.value();

  @override
  Future<Cart> build() async {
    final status = ref.watch(authStatusProvider);
    // Session en cours de restauration : rien à afficher pour l'instant.
    if (status == AuthStatus.unknown) return Cart.empty;
    final repository = ref.watch(cartRepositoryProvider);
    return status == AuthStatus.authenticated
        ? repository.mergeGuestCart()
        : repository.fetch();
  }

  /// Ajoute au panier. Retourne la ligne ajoutée (bottom-sheet de
  /// confirmation). Lève une `Failure` (stock, maximum, indisponible).
  Future<CartLine?> add({
    required String productId,
    int? variantId,
    int quantity = 1,
  }) => _enqueue(() async {
    final previous = state.valueOrNull;
    final existing = previous?.lineFor(productId, variantId);
    if (previous != null && existing != null) {
      _optimistic(
        previous,
        existing.copyWith(quantity: existing.quantity + quantity),
      );
    }
    final cart = await _write(
      previous,
      (repo) => repo.add(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      ),
    );
    return variantId != null
        ? cart.lineFor(productId, variantId)
        : cart.items.where((l) => l.productId == productId).firstOrNull;
  });

  Future<void> setQuantity(CartLine line, int quantity) => _enqueue(() async {
    final previous = state.valueOrNull;
    final current = previous?.lineFor(line.productId, line.variantId) ?? line;
    if (quantity < 1 || quantity == current.quantity) return;
    if (previous != null) {
      _optimistic(previous, current.copyWith(quantity: quantity));
    }
    await _write(previous, (repo) => repo.updateQuantity(current, quantity));
  });

  Future<void> toggleSelected(CartLine line) => _enqueue(() async {
    final previous = state.valueOrNull;
    final current = previous?.lineFor(line.productId, line.variantId) ?? line;
    final selected = !current.selected;
    if (previous != null) {
      _optimistic(previous, current.copyWith(selected: selected));
    }
    await _write(previous, (repo) => repo.setSelected(current, selected));
  });

  /// Bouton « Tout » : coche tout, ou décoche tout si tout est déjà coché.
  Future<void> toggleAll() => _enqueue(() async {
    final previous = state.valueOrNull;
    if (previous == null || previous.isEmpty) return;
    final selected = !previous.allSelected;
    state = AsyncData(
      previous.withItems([
        for (final line in previous.items) line.copyWith(selected: selected),
      ]),
    );
    await _write(previous, (repo) => repo.selectAll(selected));
  });

  Future<void> remove(CartLine line) => _enqueue(() async {
    final previous = state.valueOrNull;
    final current = previous?.lineFor(line.productId, line.variantId) ?? line;
    if (previous != null) {
      state = AsyncData(
        previous.withItems(
          previous.items.where((l) => l.key != current.key).toList(),
        ),
      );
    }
    await _write(previous, (repo) => repo.remove(current));
  });

  Future<void> clear() => _enqueue(() async {
    final previous = state.valueOrNull;
    state = const AsyncData(Cart.empty);
    await _write(previous, (repo) => repo.clear());
  });

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // L'erreur est exposée par `state` (AsyncError).
    }
  }

  void _optimistic(Cart cart, CartLine line) => state = AsyncData(
    cart.withItems([for (final l in cart.items) l.key == line.key ? line : l]),
  );

  /// Applique l'écriture ; en cas d'échec, restaure [previous] et lève la
  /// `Failure` correspondante.
  Future<Cart> _write(
    Cart? previous,
    Future<Cart> Function(CartRepository repo) call,
  ) async {
    try {
      final cart = await call(ref.read(cartRepositoryProvider));
      state = AsyncData(cart);
      return cart;
    } catch (error) {
      if (previous != null) state = AsyncData(previous);
      throw mapToFailure(error);
    }
  }

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }
}

final cartProvider = AsyncNotifierProvider<CartNotifier, Cart>(
  CartNotifier.new,
);

/// Nombre de lignes, pour le badge de la bottom nav (0 tant que non chargé).
final cartCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).valueOrNull?.summary.count ?? 0,
);

/// Identifiants produits du panier, joints par des virgules : une chaîne
/// (comparée par valeur) ne change pas avec les quantités, ce qui évite de
/// recharger les recommandations à chaque « + ».
final cartProductIdsProvider = Provider<String>((ref) {
  final items = ref.watch(cartProvider).valueOrNull?.items ?? const [];
  return ({
    for (final line in items) line.productId,
  }.toList()..sort()).join(',');
});

/// « Vous aimerez aussi » sous le panier.
final cartRecommendationsProvider = FutureProvider.autoDispose<List<Product>>((
  ref,
) async {
  final ids = ref.watch(cartProductIdsProvider);
  try {
    return await ref
        .watch(cartRepositoryProvider)
        .recommendations(ids.isEmpty ? const [] : ids.split(','));
  } catch (error) {
    throw mapToFailure(error);
  }
});
