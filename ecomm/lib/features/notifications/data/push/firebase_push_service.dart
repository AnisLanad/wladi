import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../firebase_options.dart';
import '../../domain/notification_entities.dart';
import '../../domain/push_service.dart';

/// Messages reçus application en arrière-plan / terminée : le système affiche
/// la notification (charge `notification`) ; rien à faire côté Dart.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {}

PushMessage _toPushMessage(RemoteMessage message) => PushMessage(
  title: message.notification?.title,
  body: message.notification?.body,
  data: Map<String, dynamic>.from(message.data),
);

/// Implémentation Firebase Cloud Messaging de [PushService].
///
/// Projet Firebase `laajouzi-c3faa` : options générées par
/// `flutterfire configure` dans `lib/firebase_options.dart` (Android, iOS, web).
class FirebasePushService implements PushService {
  bool _ready = false;

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<bool> initialize() async {
    if (_ready) return true;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // Web : les messages en arrière-plan passent par
      // `web/firebase-messaging-sw.js`.
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
      }
      // iOS : la notification reste affichée au premier plan.
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      _ready = true;
    } catch (error) {
      debugPrint('Firebase indisponible : $error');
    }
    return _ready;
  }

  @override
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> token() async {
    if (!_ready) return null;
    try {
      return await _messaging.getToken();
    } catch (error) {
      // iOS sans APNs configuré, services Google absents...
      debugPrint('Jeton FCM indisponible : $error');
      return null;
    }
  }

  @override
  Future<void> deleteToken() async {
    if (_ready) await _messaging.deleteToken();
  }

  @override
  String get platform => switch (defaultTargetPlatform) {
    _ when kIsWeb => 'web',
    TargetPlatform.iOS => 'ios',
    _ => 'android',
  };

  @override
  Stream<String> get onTokenRefresh =>
      _ready ? _messaging.onTokenRefresh : const Stream.empty();

  @override
  Stream<PushMessage> get onForegroundMessage => _ready
      ? FirebaseMessaging.onMessage.map(_toPushMessage)
      : const Stream.empty();

  @override
  Stream<PushMessage> get onMessageOpened => _ready
      ? FirebaseMessaging.onMessageOpenedApp.map(_toPushMessage)
      : const Stream.empty();

  @override
  Future<PushMessage?> initialMessage() async {
    if (!_ready) return null;
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _toPushMessage(message);
  }
}

final pushServiceProvider = Provider<PushService>(
  (ref) => FirebasePushService(),
);
