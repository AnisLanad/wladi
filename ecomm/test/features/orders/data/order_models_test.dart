import 'package:ecomm/features/orders/data/models/order_models.dart';
import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../orders_fixtures.dart';

void main() {
  group('OrderStatus', () {
    test('fromApi mappe les 7 statuts et retombe sur received', () {
      for (final s in OrderStatus.values) {
        expect(OrderStatus.fromApi(s.apiValue), s);
      }
      expect(OrderStatus.fromApi('???'), OrderStatus.received);
      expect(OrderStatus.fromApi(null), OrderStatus.received);
    });

    test('timelineLabel : « Expédiée via Yalidine »', () {
      expect(OrderStatus.shipped.timelineLabel, 'Expédiée via Yalidine');
      expect(OrderStatus.confirmed.timelineLabel, 'Confirmée par téléphone');
    });

    test('isInProgress', () {
      expect(OrderStatus.shipped.isInProgress, isTrue);
      expect(OrderStatus.delivered.isInProgress, isFalse);
      expect(OrderStatus.cancelled.isInProgress, isFalse);
    });
  });

  group('orderPageFromJson', () {
    test('lignes, méta et compteurs des onglets', () {
      final page = orderPageFromJson(
        pageJson(
          rows: [
            summaryJson(),
            summaryJson(id: 'o2', total: '150.5'),
          ],
          total: 5,
          counts: {'in_progress': 3, 'completed': 1, 'cancelled': 1},
        ),
      );
      expect(page.items.length, 2);
      expect(page.items[1].total, 150.5);
      expect(page.total, 5);
      expect(page.hasMore, isTrue);
      expect(page.counts[OrdersTab.inProgress], 3);
      expect(page.counts[OrdersTab.cancelled], 1);
    });

    test('méta absente : valeurs par défaut', () {
      final page = orderPageFromJson({'data': []});
      expect(page.items, isEmpty);
      expect(page.page, 1);
      expect(page.total, 0);
      expect(page.counts, isEmpty);
      expect(page.hasMore, isFalse);
    });

    test('compteur manquant ou non numérique ignoré', () {
      final page = orderPageFromJson(pageJson(counts: {'in_progress': 2}));
      expect(page.counts.containsKey(OrdersTab.completed), isFalse);
    });

    test('OrderSummaryModel : champs de la ligne', () {
      final s = OrderSummaryModel.fromJson(
        summaryJson(status: 'shipped'),
      ).toEntity();
      expect(s.status, OrderStatus.shipped);
      expect(s.itemCount, 2);
      expect(s.itemNames, ['Tee', 'Jean']);
      expect(s.createdAt.isUtc, isTrue);
    });
  });

  group('OrderDetailModel', () {
    test('mappe totaux, lignes, adresse, indicateurs', () {
      final d = OrderDetailModel.fromJson(
        detailJson(
          trackingNumber: 'yal-1',
          trackingUrl: 'https://y.test/?t=yal-1',
          carrierStatus: 'Centre de tri',
          callbackAt: '2026-09-05T09:20:00Z',
          canReview: true,
        ),
      ).toEntity();
      expect(d.subtotal, 2000);
      expect(d.shippingFee, 600);
      expect(d.total, 2600);
      expect(d.items.single.lineTotal, 2000);
      expect(d.items.single.size, 'M');
      expect(d.awaitingCall, isTrue);
      expect(d.callbackAt, isNotNull);
      expect(d.trackingUrl, 'https://y.test/?t=yal-1');
      expect(d.carrierStatus, 'Centre de tri');
      expect(d.canReview, isTrue);
      expect(d.canReorder, isFalse);
      expect(d.isCancelled, isFalse);
    });

    test('la timeline utilise les libellés de la maquette', () {
      final d = OrderDetailModel.fromJson(detailJson()).toEntity();
      expect(d.timeline.map((s) => s.label), [
        'Commande reçue',
        'Confirmée par téléphone',
        'Expédiée via Yalidine',
      ]);
      expect(d.timeline.first.done, isTrue);
      expect(d.timeline.last.at, isNull);
    });

    test('statut annulé', () {
      final d = OrderDetailModel.fromJson(
        detailJson(
          status: 'cancelled',
          cancelReasonLabel: 'Client injoignable',
        ),
      ).toEntity();
      expect(d.isCancelled, isTrue);
      expect(d.cancelReasonLabel, 'Client injoignable');
    });

    test('champs optionnels absents : valeurs par défaut', () {
      final json = detailJson()
        ..remove('tracking_url')
        ..remove('callback_at')
        ..remove('shipping')
        ..remove('discount');
      final d = OrderDetailModel.fromJson(json).toEntity();
      expect(d.trackingUrl, isNull);
      expect(d.callbackAt, isNull);
      expect(d.discount, 0);
      expect(d.shipping.fullName, '');
    });
  });

  group('orderShippingFromJson', () {
    test('null : adresse vide', () {
      expect(orderShippingFromJson(null), const OrderShipping());
    });

    test('nom, ligne d\'adresse et bureau stop-desk', () {
      final s = orderShippingFromJson({
        'first_name': 'Amine',
        'last_name': '',
        'phone': '0550',
        'street': '12 rue X',
        'commune': {'name': 'Bab Ezzouar'},
        'wilaya': {'name': 'Alger'},
        'mode_label': 'Stop desk',
        'stopdesk': {'name': 'Bureau Alger'},
      });
      expect(s.fullName, 'Amine');
      expect(s.line, '12 rue X, Bab Ezzouar, Alger');
      expect(s.stopdeskName, 'Bureau Alger');
      expect(s.modeLabel, 'Stop desk');
    });

    test('commune / wilaya absentes ignorées', () {
      final s = orderShippingFromJson({'street': 'Rue 1'});
      expect(s.line, 'Rue 1');
      expect(s.stopdeskName, isNull);
    });
  });

  group('reorderResultFromJson', () {
    test('compte les ajoutés et liste les noms indisponibles', () {
      final r = reorderResultFromJson({
        'added': [{}, {}],
        'skipped': [
          {'name': 'Gone', 'reason': 'unavailable'},
          {'reason': 'x'},
        ],
      });
      expect(r.addedCount, 2);
      expect(r.skipped, ['Gone']);
    });

    test('réponse vide', () {
      final r = reorderResultFromJson({});
      expect(r.addedCount, 0);
      expect(r.skipped, isEmpty);
    });
  });

  test('détail : discount_label et coupon_code lus (Module 12)', () {
    final order = OrderDetailModel.fromJson(
      detailJson()
        ..['discount'] = '200.00'
        ..['discount_label'] = 'Back to school'
        ..['coupon_code'] = 'BACK2SCHOOL',
    ).toEntity();
    expect(order.discount, 200);
    expect(order.discountLabel, 'Back to school');
    expect(order.couponCode, 'BACK2SCHOOL');
    final plain = OrderDetailModel.fromJson(detailJson()).toEntity();
    expect(plain.discountLabel, '');
    expect(plain.couponCode, '');
  });
}
