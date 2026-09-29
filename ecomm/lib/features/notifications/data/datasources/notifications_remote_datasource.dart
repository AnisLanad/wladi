import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/notification_entities.dart';
import '../models/notification_models.dart';

/// Appels HTTP des notifications (lèvent une `Failure`).
class NotificationsRemoteDataSource {
  NotificationsRemoteDataSource(this._api);

  final ApiClient _api;

  Future<NotificationPage> notifications({
    int page = 1,
    int limit = 20,
  }) async => notificationPageFromJson(
    await _api.get<Map<String, dynamic>>(
      ApiEndpoints.notifications,
      query: {'page': page, 'limit': limit},
    ),
  );

  Future<int> unreadCount() async {
    final json = await _api.get<Map<String, dynamic>>(
      ApiEndpoints.notificationsUnreadCount,
    );
    return (json['unread'] as num?)?.toInt() ?? 0;
  }

  Future<AppNotification> markRead(int id) async => NotificationModel.fromJson(
    await _api.post<Map<String, dynamic>>(ApiEndpoints.notificationRead(id)),
  ).toEntity();

  Future<int> markAllRead() async {
    final json = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.notificationsReadAll,
    );
    return (json['updated'] as num?)?.toInt() ?? 0;
  }

  Future<void> registerDevice({
    required String token,
    required String platform,
  }) => _api.post<Map<String, dynamic>>(
    ApiEndpoints.devices,
    data: {'token': token, 'platform': platform},
  );

  Future<void> unregisterDevice(String token) =>
      _api.delete<void>(ApiEndpoints.device(token));
}

final notificationsRemoteDataSourceProvider =
    Provider<NotificationsRemoteDataSource>(
      (ref) => NotificationsRemoteDataSource(ref.watch(apiClientProvider)),
    );
