import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:ecomm/features/notifications/data/notifications_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../notifications_fixtures.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient api;
  late RemoteNotificationsRepository repo;

  setUp(() {
    api = MockApiClient();
    repo = RemoteNotificationsRepository(NotificationsRemoteDataSource(api));
  });

  test('notifications : GET avec page et limit', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.notifications,
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) async => notificationsPageJson(unread: 4));
    final page = await repo.notifications(page: 2, limit: 10);
    expect(page.unread, 4);
    final query =
        verify(
              () => api.get<Map<String, dynamic>>(
                ApiEndpoints.notifications,
                query: captureAny(named: 'query'),
              ),
            ).captured.single
            as Map<String, dynamic>;
    expect(query, {'page': 2, 'limit': 10});
  });

  test('unreadCount : GET unread-count', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.notificationsUnreadCount,
      ),
    ).thenAnswer((_) async => {'unread': 7});
    expect(await repo.unreadCount(), 7);
  });

  test('unreadCount : reponse sans champ -> 0', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.notificationsUnreadCount,
      ),
    ).thenAnswer((_) async => <String, dynamic>{});
    expect(await repo.unreadCount(), 0);
  });

  test('markRead : POST /notifications/<id>/read', () async {
    when(
      () => api.post<Map<String, dynamic>>(ApiEndpoints.notificationRead(3)),
    ).thenAnswer(
      (_) async => notificationJson(id: 3, readAt: '2026-09-01T11:00:00Z'),
    );
    final n = await repo.markRead(3);
    expect(n.id, 3);
    expect(n.isRead, isTrue);
  });

  test('markAllRead : retourne updated', () async {
    when(
      () => api.post<Map<String, dynamic>>(ApiEndpoints.notificationsReadAll),
    ).thenAnswer((_) async => {'updated': 5});
    expect(await repo.markAllRead(), 5);
  });

  test('registerDevice : POST /devices {token, platform}', () async {
    when(
      () => api.post<Map<String, dynamic>>(
        ApiEndpoints.devices,
        data: any(named: 'data'),
      ),
    ).thenAnswer((_) async => {'token': 'a', 'platform': 'ios'});
    await repo.registerDevice(token: 'a:b', platform: 'ios');
    verify(
      () => api.post<Map<String, dynamic>>(
        ApiEndpoints.devices,
        data: {'token': 'a:b', 'platform': 'ios'},
      ),
    ).called(1);
  });

  test('unregisterDevice : DELETE avec jeton encode', () async {
    when(() => api.delete<void>(any())).thenAnswer((_) async {});
    await repo.unregisterDevice('proj:abc/def');
    verify(
      () => api.delete<void>('/api/devices/proj%3Aabc%2Fdef'),
    ).called(1);
  });

  test('les Failure remontent', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.notifications,
        query: any(named: 'query'),
      ),
    ).thenThrow(const NetworkFailure());
    expect(repo.notifications(), throwsA(isA<NetworkFailure>()));
  });
}
