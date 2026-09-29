import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_entities.freezed.dart';

/// Type d'une notification (`type` de l'API).
enum NotificationKind {
  order('order'),
  promo('promo'),
  product('product'),
  system('system');

  const NotificationKind(this.apiValue);

  final String apiValue;

  static NotificationKind fromApi(String? value) => NotificationKind.values
      .firstWhere((kind) => kind.apiValue == value, orElse: () => system);
}

/// Destination d'un deep-link (données de la notification / du push).
sealed class NotificationTarget {
  const NotificationTarget();

  /// Lit `{"type": "order", "order_id": ...}`, `{"type": "product", "slug": ...}`,
  /// `{"type": "category", "category_id": ...}` ou `{"type": "promo"}`.
  static NotificationTarget? fromData(Map<String, dynamic> data) {
    String? text(String key) {
      final value = data[key];
      return value == null || '$value'.isEmpty ? null : '$value';
    }

    return switch (text('type')) {
      'order' when text('order_id') != null => OrderTarget(text('order_id')!),
      'product' when text('slug') != null => ProductTarget(text('slug')!),
      'category' => const CategoryTarget(),
      'promo' => const OffersTarget(),
      _ => null,
    };
  }
}

/// Suivi d'une commande (Figma 32).
final class OrderTarget extends NotificationTarget {
  const OrderTarget(this.orderId);

  final String orderId;

  @override
  bool operator ==(Object other) =>
      other is OrderTarget && other.orderId == orderId;

  @override
  int get hashCode => orderId.hashCode;
}

/// Détail d'un produit.
final class ProductTarget extends NotificationTarget {
  const ProductTarget(this.slug);

  final String slug;

  @override
  bool operator ==(Object other) =>
      other is ProductTarget && other.slug == slug;

  @override
  int get hashCode => slug.hashCode;
}

/// Onglet Catégories.
final class CategoryTarget extends NotificationTarget {
  const CategoryTarget();

  @override
  bool operator ==(Object other) => other is CategoryTarget;

  @override
  int get hashCode => 1;
}

/// Accueil (campagnes promotionnelles).
final class HomeTarget extends NotificationTarget {
  const HomeTarget();

  @override
  bool operator ==(Object other) => other is HomeTarget;

  @override
  int get hashCode => 2;
}

/// Écran « Offres » (campagnes promotionnelles, Module 12).
final class OffersTarget extends NotificationTarget {
  const OffersTarget();

  @override
  bool operator ==(Object other) => other is OffersTarget;

  @override
  int get hashCode => 3;
}

/// Notification de la boîte de réception (`GET /api/notifications`).
@freezed
abstract class AppNotification with _$AppNotification {
  const AppNotification._();

  const factory AppNotification({
    required int id,
    required NotificationKind kind,
    required String title,
    @Default('') String body,
    @Default({}) Map<String, dynamic> data,
    required DateTime createdAt,
    DateTime? readAt,
  }) = _AppNotification;

  bool get isRead => readAt != null;

  NotificationTarget? get target => NotificationTarget.fromData(data);
}

/// Page de la boîte de réception.
@freezed
abstract class NotificationPage with _$NotificationPage {
  const NotificationPage._();

  const factory NotificationPage({
    required List<AppNotification> items,
    required int page,
    required int total,
    @Default(0) int unread,
  }) = _NotificationPage;

  bool get hasMore => items.length < total;
}

/// Message push reçu (premier plan ou ouverture depuis la barre système).
class PushMessage {
  const PushMessage({this.title, this.body, this.data = const {}});

  final String? title;
  final String? body;
  final Map<String, dynamic> data;

  NotificationTarget? get target => NotificationTarget.fromData(data);
}
