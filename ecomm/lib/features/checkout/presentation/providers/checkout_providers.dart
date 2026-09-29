import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/checkout_repository_impl.dart';
import '../../domain/checkout_entities.dart';

part 'checkout_providers.freezed.dart';

/// Moyens de paiement actifs et coordonnées de virement.
final paymentOptionsProvider = FutureProvider.autoDispose<PaymentOptions>(
  (ref) => ref.watch(checkoutRepositoryProvider).paymentOptions(),
);

/// Choix propres au checkout (la livraison vient de l'étape 29 du Module 6) :
/// moyen de paiement et code promo appliqué.
@freezed
abstract class CheckoutState with _$CheckoutState {
  const factory CheckoutState({
    PaymentMethod? paymentMethod,
    String? couponCode,
  }) = _CheckoutState;
}

class CheckoutNotifier extends Notifier<CheckoutState> {
  @override
  CheckoutState build() => const CheckoutState();

  void selectPayment(PaymentMethod method) =>
      state = state.copyWith(paymentMethod: method);

  /// Vérifie le code auprès du serveur (aperçu) avant de le conserver ;
  /// lève la `Failure` (422 `INVALID_COUPON`) sinon.
  Future<CheckoutPreview> applyCoupon(
    CheckoutRequest request,
    String code,
  ) async {
    final trimmed = code.trim();
    final preview = await ref
        .read(checkoutRepositoryProvider)
        .preview(request.copyWith(couponCode: trimmed));
    state = state.copyWith(couponCode: trimmed.isEmpty ? null : trimmed);
    return preview;
  }

  void clearCoupon() => state = state.copyWith(couponCode: null);

  Future<PlacedOrder> placeOrder(CheckoutRequest request) => ref
      .read(checkoutRepositoryProvider)
      .placeOrder(
        request.copyWith(
          paymentMethod: request.paymentMethod ?? state.paymentMethod,
          couponCode: request.couponCode ?? state.couponCode,
        ),
      );

  void reset() => state = const CheckoutState();
}

final checkoutProvider = NotifierProvider<CheckoutNotifier, CheckoutState>(
  CheckoutNotifier.new,
);

/// Récapitulatif recalculé par le serveur (Figma 30).
final checkoutPreviewProvider = FutureProvider.autoDispose
    .family<CheckoutPreview, CheckoutRequest>(
      (ref, request) => ref.watch(checkoutRepositoryProvider).preview(request),
    );

/// Commande créée (écrans « Commande passée » et reçu).
final placedOrderProvider = FutureProvider.autoDispose
    .family<PlacedOrder, String>(
      (ref, id) => ref.watch(checkoutRepositoryProvider).order(id),
    );

/// Actions sur une commande créée ; rafraîchissent [placedOrderProvider].
class OrderActions {
  OrderActions(this._ref);

  final Ref _ref;

  Future<PlacedOrder> submitReceipt(
    String orderId, {
    required List<int> bytes,
    required String filename,
  }) async {
    final order = await _ref
        .read(checkoutRepositoryProvider)
        .submitReceipt(orderId, bytes: bytes, filename: filename);
    _ref.invalidate(placedOrderProvider(orderId));
    return order;
  }

  Future<PlacedOrder> cancel(
    String orderId, {
    required String reason,
    String note = '',
  }) async {
    final order = await _ref
        .read(checkoutRepositoryProvider)
        .cancel(orderId, reason: reason, note: note);
    _ref.invalidate(placedOrderProvider(orderId));
    return order;
  }
}

final orderActionsProvider = Provider<OrderActions>(OrderActions.new);
