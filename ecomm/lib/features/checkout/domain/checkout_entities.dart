import 'package:freezed_annotation/freezed_annotation.dart';

import '../../addresses/domain/shipping_entities.dart';

part 'checkout_entities.freezed.dart';

/// Moyen de paiement (Figma 29 « Payment methods »).
enum PaymentMethod {
  cod('cod'),
  bankTransfer('bank_transfer');

  const PaymentMethod(this.apiValue);

  final String apiValue;

  static PaymentMethod fromApi(String? value) =>
      value == 'bank_transfer' ? PaymentMethod.bankTransfer : PaymentMethod.cod;

  /// Libellé court du récapitulatif (Figma 30, ligne « Paiement »).
  String get summaryLabel => switch (this) {
    PaymentMethod.cod => 'À la livraison (espèces)',
    PaymentMethod.bankTransfer => 'Par reçu (validation manuelle)',
  };
}

/// Coordonnées de virement affichées au client (saisies dans l'admin).
@freezed
abstract class BankDetails with _$BankDetails {
  const factory BankDetails({
    @Default('') String bankName,
    @Default('') String ccpAccount,
    @Default('') String rib,
    @Default('') String accountHolder,
  }) = _BankDetails;

  const BankDetails._();

  bool get isEmpty =>
      bankName.isEmpty &&
      ccpAccount.isEmpty &&
      rib.isEmpty &&
      accountHolder.isEmpty;
}

@freezed
abstract class PaymentMethodOption with _$PaymentMethodOption {
  const factory PaymentMethodOption({
    required PaymentMethod method,
    required String label,
    @Default('') String description,
    @Default(true) bool enabled,
  }) = _PaymentMethodOption;
}

/// `GET /api/payment-methods`.
@freezed
abstract class PaymentOptions with _$PaymentOptions {
  const factory PaymentOptions({
    required List<PaymentMethodOption> methods,
    @Default(BankDetails()) BankDetails bankDetails,
    @Default(24) int receiptValidationHours,
  }) = _PaymentOptions;

  const PaymentOptions._();

  List<PaymentMethod> get enabled => [
    for (final option in methods)
      if (option.enabled) option.method,
  ];

  bool isEnabled(PaymentMethod method) => enabled.contains(method);

  /// Moyen retenu : [preferred] s'il est actif, sinon le premier actif.
  PaymentMethod? resolve(PaymentMethod? preferred) =>
      preferred != null && isEnabled(preferred)
      ? preferred
      : enabled.firstOrNull;
}

/// Paramètres d'un checkout (aperçu `POST /api/orders/preview` et création).
@freezed
abstract class CheckoutRequest with _$CheckoutRequest {
  const factory CheckoutRequest({
    required String addressId,
    @Default(DeliveryMode.home) DeliveryMode mode,
    int? stopdeskId,
    String? stopdeskName,
    PaymentMethod? paymentMethod,
    String? couponCode,
  }) = _CheckoutRequest;

  const CheckoutRequest._();

  Map<String, dynamic> toJson() => {
    'address_id': addressId,
    'delivery_mode': mode.apiValue,
    if (mode == DeliveryMode.stopdesk && stopdeskId != null)
      'stopdesk': {'id': '$stopdeskId', 'name': stopdeskName ?? ''},
    if (paymentMethod != null) 'payment_method': paymentMethod!.apiValue,
    if (couponCode != null && couponCode!.isNotEmpty) 'coupon_code': couponCode,
  };
}

/// Ligne « Items list » du récapitulatif (component « cart cards »).
@freezed
abstract class CheckoutLine with _$CheckoutLine {
  const factory CheckoutLine({
    required String productName,
    @Default('') String categoryName,
    String? thumbnail,
    String? size,
    String? color,
    required int quantity,
    required double unitPrice,
    required double lineTotal,
  }) = _CheckoutLine;
}

/// Adresse de livraison résumée (nom, téléphone, ligne d'adresse).
@freezed
abstract class CheckoutAddress with _$CheckoutAddress {
  const factory CheckoutAddress({
    required String id,
    required String fullName,
    required String phone,
    required String line,
  }) = _CheckoutAddress;
}

/// « Order summary » (Figma 30).
@freezed
abstract class CheckoutSummary with _$CheckoutSummary {
  const factory CheckoutSummary({
    required int itemCount,
    required double subtotal,
    required double shippingFee,
    @Default(0) double tax,
    @Default(0) double discount,
    @Default('') String discountLabel,
    @Default('') String couponCode,

    /// Code « livraison offerte » : la remise couvre les frais de livraison.
    @Default(false) bool couponFreeShipping,
    required double total,
    @Default('DZD') String currency,
  }) = _CheckoutSummary;
}

@freezed
abstract class CheckoutPreview with _$CheckoutPreview {
  const factory CheckoutPreview({
    required List<CheckoutLine> lines,
    required CheckoutAddress address,
    required DeliveryMode mode,
    @Default(false) bool freeShipping,
    @Default('') String deliveryDays,
    String? stopdeskName,
    PaymentMethod? paymentMethod,
    required CheckoutSummary summary,
    required PaymentOptions payment,
  }) = _CheckoutPreview;
}

enum ReceiptStatus {
  pending,
  approved,
  rejected;

  static ReceiptStatus fromApi(String? value) => switch (value) {
    'approved' => ReceiptStatus.approved,
    'rejected' => ReceiptStatus.rejected,
    _ => ReceiptStatus.pending,
  };
}

/// Dernier reçu de paiement envoyé.
@freezed
abstract class OrderReceipt with _$OrderReceipt {
  const factory OrderReceipt({
    required ReceiptStatus status,
    @Default('') String contentType,
    DateTime? submittedAt,
    @Default('') String rejectionReason,
  }) = _OrderReceipt;
}

/// Commande créée (écran « Commande passée », envoi du reçu, annulation).
///
/// Le suivi détaillé (timeline, lignes) est porté par la feature `orders`
/// au Module 8.
@freezed
abstract class PlacedOrder with _$PlacedOrder {
  const factory PlacedOrder({
    required String id,
    required String number,
    required String status,
    @Default('') String statusLabel,
    required PaymentMethod paymentMethod,
    required String paymentStatus,
    required double total,
    @Default('DZD') String currency,
    @Default(false) bool canCancel,
    @Default(false) bool canSubmitReceipt,
    @Default(24) int receiptValidationHours,
    BankDetails? bankDetails,
    OrderReceipt? receipt,
  }) = _PlacedOrder;

  const PlacedOrder._();

  bool get isCancelled => status == 'cancelled';

  bool get isPaidByReceipt => paymentMethod == PaymentMethod.bankTransfer;

  bool get receiptApproved =>
      paymentStatus == 'approved' || paymentStatus == 'paid';
}

/// Motifs proposés dans la pop-up « Annuler la commande » (codes de l'API).
const cancelReasons = <String, String>{
  'changed_mind': 'J’ai changé d’avis',
  'ordered_by_mistake': 'Commande passée par erreur',
  'found_cheaper': 'J’ai trouvé moins cher ailleurs',
  'delivery_too_long': 'Délai de livraison trop long',
  'change_order': 'Je veux modifier ma commande',
  'other': 'Autre raison',
};
