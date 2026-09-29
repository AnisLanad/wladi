import 'checkout_entities.dart';

/// Checkout, commande créée et reçu de paiement. Toutes les méthodes lèvent
/// une `Failure` (422 `CART_NOT_ORDERABLE`, `WILAYA_NOT_DELIVERED`,
/// `PAYMENT_METHOD_DISABLED`, `INVALID_COUPON`...).
abstract interface class CheckoutRepository {
  Future<PaymentOptions> paymentOptions();

  Future<CheckoutPreview> preview(CheckoutRequest request);

  /// `paymentMethod` requis.
  Future<PlacedOrder> placeOrder(CheckoutRequest request);

  Future<PlacedOrder> order(String id);

  /// Image (JPG / PNG / WebP) ou PDF, 5 Mo max.
  Future<PlacedOrder> submitReceipt(
    String orderId, {
    required List<int> bytes,
    required String filename,
  });

  Future<PlacedOrder> cancel(
    String orderId, {
    required String reason,
    String note = '',
  });
}
