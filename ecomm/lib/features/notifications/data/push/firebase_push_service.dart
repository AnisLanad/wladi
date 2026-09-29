import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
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
/// Options lues dans `AppConfig` (`--dart-define-from-file=env/*.json`) : aucun
/// fichier `google-services.json` / `GoogleService-Info.plist` n'est requis.
class FirebasePushService implements PushService {
  bool _ready = false;

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  static FirebaseOptions? get _options {
    if (!AppConfig.pushEnabled || kIsWeb) return null;
    final appId = Platform.isIOS
        ? AppConfig.firebaseIosAppId
        : AppConfig.firebaseAndroidAppId;
    if (appId.isEmpty) return null;
    return FirebaseOptions(
      apiKey: AppConfig.firebaseApiKey,
      appId: appId,
      messagingSenderId: AppConfig.firebaseMessagingSenderId,
      projectId: AppConfig.firebaseProjectId,
    );
  }

  @override
  Future<bool> initialize() async {
    if (_ready) return true;
    final options = _options;
    if (options == null) return false;
    try {
      await Firebase.initializeApp(options: options);
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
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
  String get platform => !kIsWeb && Platform.isIOS ? 'ios' : 'android';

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
