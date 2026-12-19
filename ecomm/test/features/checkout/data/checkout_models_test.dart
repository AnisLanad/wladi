import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:ecomm/features/checkout/data/models/checkout_models.dart';
import 'package:ecomm/features/checkout/domain/checkout_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../checkout_fixtures.dart';

void main() {
  group('PaymentOptionsModel', () {
    test('parse moyens, coordonnées et délai', () {
      final options = PaymentOptionsModel.fromJson(
        paymentJson(hours: 48),
      ).toEntity();
      expect(options.methods.map((m) => m.method), [
        PaymentMethod.cod,
        PaymentMethod.bankTransfer,
      ]);
      expect(options.bankDetails.ccpAccount, '0012345');
      expect(options.bankDetails.accountHolder, 'SARL Lajouzi');
      expect(options.receiptValidationHours, 48);
      expect(options.methods.first.description, contains('cash'));
    });

    test('valeurs par défaut si champs absents', () {
      final options = PaymentOptionsModel.fromJson({}).toEntity();
      expect(options.methods, isEmpty);
      expect(options.bankDetails.isEmpty, isTrue);
      expect(options.receiptValidationHours, 24);
    });

    test('un code inconnu retombe sur cod', () {
      expect(PaymentMethod.fromApi('bitcoin'), PaymentMethod.cod);
      expect(PaymentMethod.fromApi(null), PaymentMethod.cod);
      expect(
        PaymentMethod.fromApi('bank_transfer'),
        PaymentMethod.bankTransfer,
      );
    });
  });

  group('PaymentOptions', () {
    test('enabled / isEnabled ignorent les moyens désactivés', () {
      final options = paymentOptions(cod: false);
      expect(options.enabled, [PaymentMethod.bankTransfer]);
      expect(options.isEnabled(PaymentMethod.cod), isFalse);
    });

    test('resolve : préférence active conservée', () {
      final options = paymentOptions();
      expect(
        options.resolve(PaymentMethod.bankTransfer),
        PaymentMethod.bankTransfer,
      );
    });

    test('resolve : sans préférence, premier moyen actif', () {
      expect(paymentOptions().resolve(null), PaymentMethod.cod);
      expect(
        paymentOptions(cod: false).resolve(null),
        PaymentMethod.bankTransfer,
      );
    });

    test('resolve : préférence désactivée remplacée par le premier actif', () {
      expect(
        paymentOptions(cod: false).resolve(PaymentMethod.cod),
        PaymentMethod.bankTransfer,
      );
    });

    test('resolve : aucun moyen actif → null', () {
      expect(paymentOptions(cod: false, bank: false).resolve(null), isNull);
      expect(
        paymentOptions(cod: false, bank: false).resolve(PaymentMethod.cod),
        isNull,
      );
    });
  });

  group('CheckoutPreviewModel', () {
    test('montants en chaînes convertis en double', () {
      final preview = CheckoutPreviewModel.fromJson(previewJson()).toEntity();
      expect(preview.summary.subtotal, 2000.0);
      expect(preview.summary.shippingFee, 600.0);
      expect(preview.summary.total, 2600.0);
      expect(preview.summary.tax, 0.0);
      expect(preview.summary.itemCount, 2);
      expect(preview.summary.currency, 'DZD');
      expect(preview.lines.single.unitPrice, 1000.0);
      expect(preview.lines.single.lineTotal, 2000.0);
    });

    test('ligne : nom, catégorie, taille, couleur', () {
      final line = CheckoutPreviewModel.fromJson(
        previewJson(),
      ).toEntity().lines.single;
      expect(line.productName, 'T-shirt');
      expect(line.categoryName, 'Homme');
      expect(line.size, 'M');
      expect(line.color, 'Noir');
      expect(line.quantity, 2);
    });

    test('adresse résumée : nom, téléphone, ligne rue / commune / wilaya', () {
      final address = CheckoutPreviewModel.fromJson(
        previewJson(),
      ).toEntity().address;
      expect(address.id, 'addr-1');
      expect(address.fullName, 'Amine Benali');
      expect(address.line, '12 rue Didouche, Alger Centre, Alger');
    });

    test('livraison offerte, mode et bureau stop-desk', () {
      final preview = CheckoutPreviewModel.fromJson(
        previewJson(
          free: true,
          mode: 'stopdesk',
          stopdesk: {'id': '16001', 'name': 'Bureau Hydra'},
          paymentMethod: 'bank_transfer',
        ),
      ).toEntity();
      expect(preview.freeShipping, isTrue);
      expect(preview.mode, DeliveryMode.stopdesk);
      expect(preview.stopdeskName, 'Bureau Hydra');
      expect(preview.paymentMethod, PaymentMethod.bankTransfer);
      expect(preview.deliveryDays, '2-4');
    });

    test('sans moyen choisi : paymentMethod null ; remise parsée', () {
      final json = previewJson();
      (json['summary'] as Map<String, dynamic>)
        ..['discount'] = '150.00'
        ..['discount_label'] = 'Back to school';
      final preview = CheckoutPreviewModel.fromJson(json).toEntity();
      expect(preview.paymentMethod, isNull);
      expect(preview.summary.discount, 150.0);
      expect(preview.summary.discountLabel, 'Back to school');
      expect(preview.stopdeskName, isNull);
    });

    test('coupon : code lu, free_shipping lu depuis summary.coupon', () {
      final free = CheckoutPreviewModel.fromJson(
        previewJson(
          couponCode: 'SHIP',
          coupon: {'code': 'SHIP', 'free_shipping': true, 'valid': true},
        ),
      ).toEntity();
      expect(free.summary.couponCode, 'SHIP');
      expect(free.summary.couponFreeShipping, isTrue);
      final percent = CheckoutPreviewModel.fromJson(
        previewJson(
          couponCode: 'P10',
          coupon: {'code': 'P10', 'free_shipping': false},
        ),
      ).toEntity();
      expect(percent.summary.couponFreeShipping, isFalse);
      final none = CheckoutPreviewModel.fromJson(previewJson()).toEntity();
      expect(none.summary.couponCode, '');
      expect(none.summary.couponFreeShipping, isFalse);
    });

    test('montant illisible → 0', () {
      final json = previewJson();
      (json['summary'] as Map<String, dynamic>)['tax'] = 'abc';
      expect(CheckoutPreviewModel.fromJson(json).toEntity().summary.tax, 0.0);
    });
  });

  group('PlacedOrderModel', () {
    test('commande COD sans reçu ni coordonnées', () {
      final order = PlacedOrderModel.fromJson(orderJson()).toEntity();
      expect(order.id, 'o1');
      expect(order.number, 'CMD-2026-000001');
      expect(order.total, 2600.0);
      expect(order.paymentMethod, PaymentMethod.cod);
      expect(order.isPaidByReceipt, isFalse);
      expect(order.canCancel, isTrue);
      expect(order.bankDetails, isNull);
      expect(order.receipt, isNull);
      expect(order.isCancelled, isFalse);
    });

    test('commande par reçu avec coordonnées et reçu rejeté', () {
      final order = PlacedOrderModel.fromJson(
        orderJson(
          method: 'bank_transfer',
          paymentStatus: 'rejected',
          canSubmitReceipt: true,
          bankDetails: {'bank_name': 'CPA', 'ccp_account': '0012'},
          receipt: {
            'status': 'rejected',
            'content_type': 'image/png',
            'submitted_at': '2026-09-29T10:00:00Z',
            'rejection_reason': 'Illisible',
          },
        ),
      ).toEntity();
      expect(order.isPaidByReceipt, isTrue);
      expect(order.canSubmitReceipt, isTrue);
      expect(order.bankDetails!.bankName, 'CPA');
      expect(order.bankDetails!.rib, '');
      expect(order.receipt!.status, ReceiptStatus.rejected);
      expect(order.receipt!.rejectionReason, 'Illisible');
      expect(order.receipt!.submittedAt, DateTime.utc(2026, 9, 29, 10));
      expect(order.receiptApproved, isFalse);
    });

    test('receiptApproved : approved et paid', () {
      expect(placedOrder(paymentStatus: 'approved').receiptApproved, isTrue);
      expect(placedOrder(paymentStatus: 'paid').receiptApproved, isTrue);
      expect(placedOrder(paymentStatus: 'pending').receiptApproved, isFalse);
    });

    test('isCancelled', () {
      expect(placedOrder(status: 'cancelled').isCancelled, isTrue);
    });
  });

  group('OrderReceiptModel / ReceiptStatus', () {
    test('statuts', () {
      expect(ReceiptStatus.fromApi('approved'), ReceiptStatus.approved);
      expect(ReceiptStatus.fromApi('rejected'), ReceiptStatus.rejected);
      expect(ReceiptStatus.fromApi('pending'), ReceiptStatus.pending);
      expect(ReceiptStatus.fromApi(null), ReceiptStatus.pending);
    });

    test('parse un reçu en attente', () {
      final receipt = OrderReceiptModel.fromJson({
        'status': 'pending',
        'content_type': 'application/pdf',
      }).toEntity();
      expect(receipt.status, ReceiptStatus.pending);
      expect(receipt.contentType, 'application/pdf');
      expect(receipt.submittedAt, isNull);
      expect(receipt.rejectionReason, '');
    });
  });

  group('CheckoutRequest.toJson', () {
    test('minimal : adresse et mode domicile uniquement', () {
      expect(request.toJson(), {
        'address_id': 'addr-1',
        'delivery_mode': 'home',
      });
    });

    test('stop-desk transmis seulement en mode stopdesk', () {
      final json = request
          .copyWith(
            mode: DeliveryMode.stopdesk,
            stopdeskId: 16001,
            stopdeskName: 'Bureau Hydra',
          )
          .toJson();
      expect(json['delivery_mode'], 'stopdesk');
      expect(json['stopdesk'], {'id': '16001', 'name': 'Bureau Hydra'});
    });

    test('stop-desk ignoré en mode domicile', () {
      final json = request
          .copyWith(stopdeskId: 16001, stopdeskName: 'Bureau')
          .toJson();
      expect(json.containsKey('stopdesk'), isFalse);
    });

    test('mode stopdesk sans bureau : pas de clé stopdesk', () {
      final json = request.copyWith(mode: DeliveryMode.stopdesk).toJson();
      expect(json.containsKey('stopdesk'), isFalse);
    });

    test('nom de bureau absent → chaîne vide', () {
      final json = request
          .copyWith(mode: DeliveryMode.stopdesk, stopdeskId: 3)
          .toJson();
      expect(json['stopdesk'], {'id': '3', 'name': ''});
    });

    test('paiement et coupon optionnels', () {
      final json = request
          .copyWith(
            paymentMethod: PaymentMethod.bankTransfer,
            couponCode: 'PROMO',
          )
          .toJson();
      expect(json['payment_method'], 'bank_transfer');
      expect(json['coupon_code'], 'PROMO');
      expect(request.toJson().containsKey('payment_method'), isFalse);
      expect(request.toJson().containsKey('coupon_code'), isFalse);
    });

    test('coupon vide omis', () {
      expect(
        request.copyWith(couponCode: '').toJson().containsKey('coupon_code'),
        isFalse,
      );
    });
  });

  test('cancelReasons reprend les six codes de l\'API', () {
    expect(cancelReasons.keys, [
      'changed_mind',
      'ordered_by_mistake',
      'found_cheaper',
      'delivery_too_long',
      'change_order',
      'other',
    ]);
  });

  test('BankDetails.isEmpty', () {
    expect(const BankDetails().isEmpty, isTrue);
    expect(const BankDetails(rib: '1').isEmpty, isFalse);
  });

  test('PaymentMethod.summaryLabel', () {
    expect(PaymentMethod.cod.summaryLabel, contains('livraison'));
    expect(PaymentMethod.bankTransfer.summaryLabel, contains('reçu'));
  });
}
