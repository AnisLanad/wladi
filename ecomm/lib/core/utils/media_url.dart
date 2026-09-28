import '../config/app_config.dart';

/// Adapte les URLs de médias renvoyées par l'API au client courant.
///
/// En dev, Django construit des URLs absolues avec l'hôte de la requête
/// (`http://localhost:3000/media/...`), inaccessible depuis l'émulateur
/// Android (`10.0.2.2`). Quand l'image pointe vers une adresse locale
/// différente de [baseUrl], on réécrit schéma / hôte / port vers ceux de
/// [baseUrl]. Les URLs publiques (S3, CDN) sont laissées telles quelles, les
/// chemins relatifs (`/media/...`) sont préfixés par [baseUrl].
String? resolveMediaUrl(String? url, {String baseUrl = AppConfig.apiBaseUrl}) {
  if (url == null) return null;
  final trimmed = url.trim();
  if (trimmed.isEmpty) return null;

  final base = Uri.tryParse(baseUrl);
  final media = Uri.tryParse(trimmed);
  if (base == null || media == null || !base.hasScheme) return trimmed;

  if (!media.hasScheme) {
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return base.replace(path: path).toString();
  }

  if (!_isLocalHost(media.host)) return trimmed;
  if (media.host == base.host && media.port == base.port) return trimmed;

  return media
      .replace(scheme: base.scheme, host: base.host, port: base.port)
      .toString();
}

bool _isLocalHost(String host) =>
    host == 'localhost' ||
    host == '127.0.0.1' ||
    host == '10.0.2.2' ||
    host == '0.0.0.0';
