import 'notification_entities.dart';

/// Réception des notifications push (Firebase Cloud Messaging), abstraite pour
/// les tests et pour fonctionner sans configuration Firebase.
abstract interface class PushService {
  /// Initialise le SDK ; `false` si le push est indisponible (non configuré,
  /// plateforme non prise en charge, erreur).
  Future<bool> initialize();

  /// Demande l'autorisation d'afficher des notifications (iOS, Android 13+).
  Future<bool> requestPermission();

  /// Jeton de l'appareil, ou `null` s'il n'est pas disponible.
  Future<String?> token();

  /// Invalide le jeton local (déconnexion) : l'API ne pourra plus l'utiliser.
  Future<void> deleteToken();

  /// `android` ou `ios` (valeur `platform` de `POST /api/devices`).
  String get platform;

  Stream<String> get onTokenRefresh;

  /// Messages reçus application au premier plan.
  Stream<PushMessage> get onForegroundMessage;

  /// Notification touchée alors que l'application était en arrière-plan.
  Stream<PushMessage> get onMessageOpened;

  /// Notification qui a lancé l'application (état terminé).
  Future<PushMessage?> initialMessage();
}
