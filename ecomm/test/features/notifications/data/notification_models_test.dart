import 'package:ecomm/features/notifications/data/models/notification_models.dart';
import 'package:ecomm/features/notifications/domain/notification_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../notifications_fixtures.dart';

void main() {
  group('NotificationKind.fromApi', () {
    test('valeurs connues', () {
      expect(NotificationKind.fromApi('order'), NotificationKind.order);
      expect(NotificationKind.fromApi('promo'), NotificationKind.promo);
      expect(NotificationKind.fromApi('product'), NotificationKind.product);
      expect(NotificationKind.fromApi('system'), NotificationKind.system);
    });

    test('inconnu ou null -> system', () {
      expect(NotificationKind.fromApi('autre'), NotificationKind.system);
      expect(NotificationKind.fromApi(null), NotificationKind.system);
    });
  });

  group('NotificationTarget.fromData', () {
    test('commande', () {
      final t = NotificationTarget.fromData({
        'type': 'order',
        'order_id': 'o1',
      });
      expect(t, const OrderTarget('o1'));
    });

    test('commande avec identifiant numerique', () {
      expect(
        NotificationTarget.fromData({'type': 'order', 'order_id': 12}),
        const OrderTarget('12'),
      );
    });

    test('commande sans order_id -> null', () {
      expect(NotificationTarget.fromData({'type': 'order'}), isNull);
      expect(
        NotificationTarget.fromData({'type': 'order', 'order_id': ''}),
        isNull,
      );
    });

    test('produit', () {
      expect(
        NotificationTarget.fromData({'type': 'product', 'slug': 'tee'}),
        const ProductTarget('tee'),
      );
      expect(NotificationTarget.fromData({'type': 'product'}), isNull);
    });

    test('categorie et promo', () {
      expect(
        NotificationTarget.fromData({'type': 'category', 'category_id': 3}),
        const CategoryTarget(),
      );
      expect(
        NotificationTarget.fromData({'type': 'promo', 'campaign_id': 4}),
        const OffersTarget(),
      );
    });

    test('vide ou inconnu -> null', () {
      expect(NotificationTarget.fromData({}), isNull);
      expect(NotificationTarget.fromData({'type': 'zzz'}), isNull);
    });
  });

  group('NotificationModel', () {
    test('fromJson + toEntity', () {
      final n = NotificationModel.fromJson(
        notificationJson(readAt: '2026-09-01T11:00:00Z'),
      ).toEntity();
      expect(n.id, 1);
      expect(n.kind, NotificationKind.order);
      expect(n.title, 'Commande confirmée');
      expect(n.isRead, isTrue);
      expect(n.createdAt.toUtc(), DateTime.utc(2026, 9, 1, 10));
      expect(n.target, const OrderTarget('o1'));
    });

    test('non lue, body et data absents -> valeurs par defaut', () {
      final n = NotificationModel.fromJson({
        'id': 2,
        'type': 'promo',
        'title': 'Soldes',
        'created_at': '2026-09-01T10:00:00Z',
      }).toEntity();
      expect(n.isRead, isFalse);
      expect(n.body, '');
      expect(n.data, isEmpty);
      expect(n.target, isNull);
    });
  });

  group('notificationPageFromJson', () {
    test('lit data et meta', () {
      final page = notificationPageFromJson(
        notificationsPageJson(
          rows: [notificationJson(id: 1), notificationJson(id: 2)],
          page: 2,
          total: 5,
          unread: 3,
        ),
      );
      expect(page.items.map((n) => n.id), [1, 2]);
      expect(page.page, 2);
      expect(page.total, 5);
      expect(page.unread, 3);
      expect(page.hasMore, isTrue);
    });

    test('meta absente -> defauts, pas de page suivante', () {
      final page = notificationPageFromJson({'data': []});
      expect(page.items, isEmpty);
      expect(page.page, 1);
      expect(page.total, 0);
      expect(page.unread, 0);
      expect(page.hasMore, isFalse);
    });

    test('hasMore faux quand tout est charge', () {
      final page = notificationPageFromJson(notificationsPageJson(total: 1));
      expect(page.hasMore, isFalse);
    });
  });

  test('PushMessage.target lit les donnees', () {
    const message = PushMessage(data: {'type': 'order', 'order_id': 'o9'});
    expect(message.target, const OrderTarget('o9'));
    expect(const PushMessage().target, isNull);
  });
}
