import 'notification_entities.dart';

/// Boîte de réception et appareils (`/api/notifications`, `/api/devices`).
/// Les méthodes lèvent une `Failure`.
abstract interface class NotificationsRepository {
  Future<NotificationPage> notifications({int page = 1, int limit = 20});

  Future<int> unreadCount();

  Future<AppNotification> markRead(int id);

  /// Retourne le nombre de notifications marquées comme lues.
  Future<int> markAllRead();

  Future<void> registerDevice({
    required String token,
    required String platform,
  });

  Future<void> unregisterDevice(String token);
}
