import 'dart:async';

import 'package:dio/dio.dart';

/// Rejoue automatiquement les requêtes **idempotentes** (GET / HEAD) qui ont
/// échoué à cause du réseau : délai de connexion ou de lecture dépassé, socket
/// coupé, 502/503/504 (instance en cours de redémarrage derrière nginx).
///
/// Les requêtes qui modifient des données ne sont jamais rejouées : un timeout
/// sur un POST ne doit pas créer deux commandes. Les réponses 4xx et les
/// annulations ne sont pas non plus concernées.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required Dio dio,
    this.maxRetries = 2,
    this.delays = const [Duration(milliseconds: 400), Duration(seconds: 1)],
  }) : _dio = dio;

  final Dio _dio;
  final int maxRetries;
  final List<Duration> delays;

  static const _attemptKey = 'retry_attempt';
  static const _retryableMethods = {'GET', 'HEAD'};
  static const _retryableStatuses = {502, 503, 504};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;

    if (!_shouldRetry(err) || attempt >= maxRetries) {
      return handler.next(err);
    }

    final delay = attempt < delays.length ? delays[attempt] : delays.last;
    await Future<void>.delayed(delay);
    if (options.cancelToken?.isCancelled ?? false) return handler.next(err);

    options.extra[_attemptKey] = attempt + 1;
    try {
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _shouldRetry(DioException err) {
    if (!_retryableMethods.contains(err.requestOptions.method.toUpperCase())) {
      return false;
    }
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        return _retryableStatuses.contains(err.response?.statusCode);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        return false;
    }
  }
}
