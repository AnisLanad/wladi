import 'order_entities.dart';

/// Suivi des commandes du client (« Mes achats », Figma 32). Les méthodes
/// lèvent une `Failure` (404, 422 `NOTHING_TO_REORDER`...).
abstract interface class OrdersRepository {
  Future<OrderPage> orders({
    required OrdersTab tab,
    int page = 1,
    int limit = 20,
  });

  Future<OrderDetail> order(String id);

  /// Remet les articles disponibles dans le panier.
  Future<ReorderResult> reorder(String id);
}
