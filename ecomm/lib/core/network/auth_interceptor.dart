import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_endpoints.dart';

/// Ajoute le Bearer, rafraîchit le jeton sur 401 et rejoue la requête.
///
/// [QueuedInterceptor] : les requêtes concurrentes attendent le refresh en
/// cours au lieu d'en déclencher plusieurs. Si le refresh échoue, les jetons
/// sont purgés et [onSessionExpired] est appelé.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Dio refreshDio,
    required Dio retryDio,
    required void Function() onSessionExpired,
  }) : _tokenStorage = tokenStorage,
       _refreshDio = refreshDio,
       _retryDio = retryDio,
       _onSessionExpired = onSessionExpired;

  static const _retriedFlag = 'auth_retried';

  final TokenStorage _tokenStorage;
  final Dio _refreshDio;
  final Dio _retryDio;
  final void Function() _onSessionExpired;

  bool _isPublic(RequestOptions options) =>
      ApiEndpoints.publicAuthPaths.contains(options.path);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublic(options)) {
      final access = await _tokenStorage.readAccess();
      if (access != null) {
        options.headers['Authorization'] = 'Bearer $access';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;

    if (!isUnauthorized ||
        _isPublic(options) ||
        options.extra[_retriedFlag] == true) {
      return handler.next(err);
    }

    final refresh = await _tokenStorage.readRefresh();
    if (refresh == null) return handler.next(err);

    // Un autre appel a peut-être déjà rafraîchi le jeton pendant l'attente.
    final currentAccess = await _tokenStorage.readAccess();
    final sentAccess = options.headers['Authorization'];
    String? newAccess;
    if (currentAccess != null && sentAccess != 'Bearer $currentAccess') {
      newAccess = currentAccess;
    } else {
      newAccess = await _refresh(refresh);
    }

    if (newAccess == null) {
      await _tokenStorage.clear();
      _onSessionExpired();
      return handler.next(err);
    }

    try {
      options.headers['Authorization'] = 'Bearer $newAccess';
      options.extra[_retriedFlag] = true;
      // Un corps multipart déjà envoyé (avatar, reçu, photos d'avis) ne peut
      // pas être relu : sans copie, le rejeu échouerait.
      final data = options.data;
      if (data is FormData && data.isFinalized) options.data = data.clone();
      final response = await _retryDio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String?> _refresh(String refreshToken) async {
    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.authRefresh,
        data: {'refresh': refreshToken},
      );
      final data = response.data;
      final access = data?['access'] as String?;
      if (access == null) return null;
      await _tokenStorage.save(
        StoredTokens(
          access: access,
          // Rotation simplejwt : un nouveau refresh est renvoyé.
          refresh: data?['refresh'] as String? ?? refreshToken,
        ),
      );
      return access;
    } on DioException {
      return null;
    }
  }
}
