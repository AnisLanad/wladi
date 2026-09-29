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

  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 20);
}
