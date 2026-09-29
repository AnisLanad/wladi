import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/failure_mapper.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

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
