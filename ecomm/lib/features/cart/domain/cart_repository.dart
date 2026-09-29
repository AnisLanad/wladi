import '../../catalog/domain/catalog_entities.dart';
import 'cart_entities.dart';

/// Contrat du panier. Toutes les méthodes lèvent une `Failure` et renvoient
/// le panier tel que recalculé par le serveur (prix, stock, totaux).
///
/// Deux implémentations : compte connecté (panier serveur) et invité (lignes
/// en `shared_preferences`, évaluées par `POST /api/cart/preview`), choisies
/// par `cartRepositoryProvider`.
abstract interface class CartRepository {
  Future<Cart> fetch();

  /// Ajoute [quantity] exemplaires ; sans [variantId], le serveur choisit la
  /// variante par défaut (ajout rapide du « + » des cartes produit).
  Future<Cart> add({
    required String productId,
    int? variantId,
    int quantity = 1,
  });

  Future<Cart> updateQuantity(CartLine line, int quantity);

  Future<Cart> setSelected(CartLine line, bool selected);

  Future<Cart> selectAll(bool selected);

  Future<Cart> remove(CartLine line);

  Future<Cart> clear();

  /// Reprend le panier invité dans le compte qui vient de se connecter, puis
  /// vide le stockage local.
  Future<Cart> mergeGuestCart();

  /// « Vous aimerez aussi » d'après les produits du panier.
  Future<List<Product>> recommendations(List<String> productIds);
}
