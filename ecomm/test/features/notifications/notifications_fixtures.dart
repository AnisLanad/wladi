import 'dart:async';

import 'package:ecomm/features/notifications/domain/notification_entities.dart';
import 'package:ecomm/features/notifications/domain/notifications_repository.dart';
import 'package:ecomm/features/notifications/domain/push_service.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationsRepository extends Mock
    implements NotificationsRepository {}

/// Service push de test : flux pilotés par les tests, appels enregistrés.
class FakePushService implements PushService {
  FakePushService({
    this.available = true,
    this.tokenValue = 'tok-1',
    this.platformValue = 'android',
    this.initial,
  });

  final bool available;
  String? tokenValue;
  final String platformValue;
  PushMessage? initial;

  int initializeCalls = 0;
  int permissionCalls = 0;
  int deleteTokenCalls = 0;

  final refresh = StreamController<String>.broadcast();
  final foreground = StreamController<PushMessage>.broadcast();
  final opened = StreamController<PushMessage>.broadcast();

  @override
  Future<bool> initialize() async {
    initializeCalls++;
    return available;
  }

  @override
  Future<bool> requestPermission() async {
    permissionCalls++;
    return true;
  }

  @override
  Future<String?> token() async => tokenValue;

  @override
  Future<void> deleteToken() async => deleteTokenCalls++;

  @override
  String get platform => platformValue;

  @override
  Stream<String> get onTokenRefresh => refresh.stream;

  @override
  Stream<PushMessage> get onForegroundMessage => foreground.stream;

  @override
  Stream<PushMessage> get onMessageOpened => opened.stream;

  @override
  Future<PushMessage?> initialMessage() async => initial;
}

Map<String, dynamic> notificationJson({
  int id = 1,
  String type = 'order',
  String title = 'Commande confirmée',
  String body = 'Merci',
  Map<String, dynamic>? data,
  String createdAt = '2026-09-01T10:00:00Z',
  String? readAt,
}) => {
  'id': id,
  'type': type,
  'title': title,
  'body': body,
  'data': data ?? {'type': 'order', 'order_id': 'o1'},
  'is_read': readAt != null,
  'read_at': readAt,
  'created_at': createdAt,
};

Map<String, dynamic> notificationsPageJson({
  List<Map<String, dynamic>>? rows,
  int page = 1,
  int total = 1,
  int unread = 1,
}) => {
  'data': rows ?? [notificationJson()],
  'meta': {'page': page, 'limit': 20, 'total': total, 'unread': unread},
};

AppNotification appNotification({
  int id = 1,
  NotificationKind kind = NotificationKind.order,
  String title = 'Commande confirmée',
  String body = 'Merci',
  Map<String, dynamic> data = const {'type': 'order', 'order_id': 'o1'},
  DateTime? createdAt,
  DateTime? readAt,
}) => AppNotification(
  id: id,
  kind: kind,
  title: title,
  body: body,
  data: data,
  createdAt: createdAt ?? DateTime.now().subtract(const Duration(minutes: 5)),
  readAt: readAt,
);

NotificationPage notificationPage(
  List<AppNotification> items, {
  int page = 1,
  int? total,
  int unread = 0,
}) => NotificationPage(
  items: items,
  page: page,
  total: total ?? items.length,
  unread: unread,
);
