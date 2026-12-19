import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/failure_mapper.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';
import 'retry_interceptor.dart';

/// Client HTTP unique de l'application.
///
/// Toutes les méthodes lèvent une `Failure` (jamais une `DioException`),
/// les datasources n'ont donc pas à connaître dio.
class ApiClient {
  ApiClient(this.dio);

  final Dio dio;

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _send(() => dio.get<T>(path, queryParameters: query));

  Future<T> post<T>(String path, {Object? data, Map<String, dynamic>? query}) =>
      _send(() => dio.post<T>(path, data: data, queryParameters: query));

  /// Envoi multipart d'un fichier (reçu de paiement...) sous le champ [field].
  Future<T> upload<T>(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
  }) => _send(
    () => dio.post<T>(
      path,
      data: FormData.fromMap({
        field: MultipartFile.fromBytes(bytes, filename: filename),
      }),
    ),
  );

  /// Envoi multipart : champs texte + fichiers (un champ peut porter plusieurs
  /// fichiers, ex. `images` d'un avis). [method] : `POST` ou `PATCH`.
  Future<T> multipart<T>(
    String path, {
    String method = 'POST',
    Map<String, Object?> fields = const {},
    Map<String, List<UploadFile>> files = const {},
  }) {
    final form = FormData();
    for (final MapEntry(:key, :value) in fields.entries) {
      if (value != null) form.fields.add(MapEntry(key, '$value'));
    }
    for (final MapEntry(:key, :value) in files.entries) {
      for (final file in value) {
        form.files.add(
          MapEntry(
            key,
            MultipartFile.fromBytes(file.bytes, filename: file.filename),
          ),
        );
      }
    }
    return _send(
      () => dio.request<T>(
        path,
        data: form,
        options: Options(method: method),
      ),
    );
  }

  Future<T> put<T>(String path, {Object? data}) =>
      _send(() => dio.put<T>(path, data: data));

  Future<T> patch<T>(String path, {Object? data}) =>
      _send(() => dio.patch<T>(path, data: data));

  Future<T> delete<T>(String path, {Object? data}) =>
      _send(() => dio.delete<T>(path, data: data));

  Future<T> _send<T>(Future<Response<T>> Function() request) async {
    try {
      final response = await request();
      return response.data as T;
    } catch (error) {
      throw mapToFailure(error);
    }
  }
}

/// Fichier à envoyer en multipart (octets + nom, l'extension guide le type).
class UploadFile {
  const UploadFile({required this.bytes, required this.filename});

  final List<int> bytes;
  final String filename;
}

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: AppConfig.apiBaseUrl,
  connectTimeout: AppConfig.connectTimeout,
  receiveTimeout: AppConfig.receiveTimeout,
  contentType: Headers.jsonContentType,
  responseType: ResponseType.json,
  headers: {'Accept': 'application/json'},
);

/// Émet un événement quand le refresh token est refusé (session expirée).
/// Écouté par la feature `auth` pour repasser en non authentifié.
final sessionExpiredEventsProvider = Provider<StreamController<void>>((ref) {
  final controller = StreamController<void>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final sessionEvents = ref.watch(sessionExpiredEventsProvider);

  final dio = Dio(_baseOptions());
  // Ordre : le retry est déclaré en premier pour s'exécuter en dernier sur les
  // erreurs (après le refresh du jeton), et rejoue via `dio` donc avec le Bearer.
  dio.interceptors.add(RetryInterceptor(dio: dio));
  dio.interceptors.add(
    AuthInterceptor(
      tokenStorage: tokenStorage,
      refreshDio: Dio(_baseOptions()),
      retryDio: Dio(_baseOptions()),
      onSessionExpired: () => sessionEvents.add(null),
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: false,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }
  return ApiClient(dio);
});
