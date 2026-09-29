import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/notification_entities.dart';
import '../domain/notifications_repository.dart';
import 'datasources/notifications_remote_datasource.dart';

class RemoteNotificationsRepository implements NotificationsRepository {
  RemoteNotificationsRepository(this._remote);

  final NotificationsRemoteDataSource _remote;

  @override
  Future<NotificationPage> notifications({int page = 1, int limit = 20}) =>
      _remote.notifications(page: page, limit: limit);

  @override
  Future<int> unreadCount() => _remote.unreadCount();

  @override
  Future<AppNotification> markRead(int id) => _remote.markRead(id);

  @override
  Future<int> markAllRead() => _remote.markAllRead();

  @override
  Future<void> registerDevice({
    required String token,
    required String platform,
  }) => _remote.registerDevice(token: token, platform: platform);

  @override
  Future<void> unregisterDevice(String token) =>
      _remote.unregisterDevice(token);
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => RemoteNotificationsRepository(
    ref.watch(notificationsRemoteDataSourceProvider),
  ),
);
