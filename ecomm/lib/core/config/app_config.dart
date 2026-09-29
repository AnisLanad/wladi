/// Configuration injectée à la compilation :
/// `flutter run --dart-define-from-file=env/dev.json`
/// (ou `--dart-define=APP_ENV=... --dart-define=API_BASE_URL=...`).
enum AppEnv { dev, prod }

abstract final class AppConfig {
  static const _env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  static AppEnv get env =>
      AppEnv.values.firstWhere((e) => e.name == _env, orElse: () => AppEnv.dev);

  static bool get isProd => env == AppEnv.prod;

  /// URL racine de l'API Django (sans `/api`). Sur émulateur Android :
  /// `http://10.0.2.2:3000`.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  /// Racine des liens partagés (« Partager » du détail produit). À remplacer
  /// par le domaine public quand il sera connu.
  static const shareBaseUrl = String.fromEnvironment(
    'SHARE_BASE_URL',
    defaultValue: apiBaseUrl,
  );

  /// Version affichée dans les paramètres (`--dart-define=APP_VERSION=...`),
  /// alignée sur `version:` de `pubspec.yaml`.
  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );

  /// Firebase Cloud Messaging (Module 10) : options du projet Firebase
  /// (console Firebase › Paramètres du projet). Sans `FIREBASE_PROJECT_ID`,
  /// les notifications push sont désactivées (boîte de réception seule).
  static const firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const firebaseAndroidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const firebaseIosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');

  static bool get pushEnabled =>
      firebaseProjectId.isNotEmpty && firebaseApiKey.isNotEmpty;

  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 20);
}
