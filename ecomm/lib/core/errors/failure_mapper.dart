import 'package:dio/dio.dart';

import 'failure.dart';

/// Convertit n'importe quelle erreur en [Failure].
///
/// Le corps d'erreur de l'API suit `{ error: { code, message, details? } }`.
Failure mapToFailure(Object error) {
  if (error is Failure) return error;
  if (error is DioException) {
    if (error.error is Failure) return error.error! as Failure;
    return _fromDio(error);
  }
  return const UnknownFailure();
}

Failure _fromDio(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const TimeoutFailure();
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return e.response == null
          ? const NetworkFailure()
          : _fromResponse(e.response!);
    case DioExceptionType.badResponse:
      return _fromResponse(e.response!);
  }
}

Failure _fromResponse(Response<dynamic> response) {
  final status = response.statusCode ?? 0;
  final body = _errorBody(response.data);
  final code = body?['code'] as String?;
  final message = body?['message'] as String?;

  return switch (status) {
    400 => ValidationFailure(
      message ?? 'Les données envoyées sont invalides.',
      fieldErrors: parseFieldErrors(body?['details']),
      code: code,
    ),
    401 =>
      message == null
          ? const UnauthorizedFailure()
          : UnauthorizedFailure(message, code),
    403 =>
      message == null
          ? const ForbiddenFailure()
          : ForbiddenFailure(message, code),
    404 =>
      message == null
          ? const NotFoundFailure()
          : NotFoundFailure(message, code),
    409 => ConflictFailure(
      message ?? 'Cette ressource existe déjà.',
      code: code,
    ),
    422 => BusinessFailure(
      message ?? 'Opération impossible.',
      code: code,
      details: body?['details'] is Map
          ? Map<String, dynamic>.from(body!['details'] as Map)
          : const {},
    ),
    429 =>
      message == null
          ? const TooManyRequestsFailure()
          : TooManyRequestsFailure(message, code),
    // 503 métier (fonction désactivée, plafond atteint...) : message de l'API.
    503 when code != null && message != null => ServerFailure(message, code),
    >= 500 => const ServerFailure(),
    _ => message == null ? const UnknownFailure() : UnknownFailure(message),
  };
}

Map<String, dynamic>? _errorBody(Object? data) {
  if (data is Map && data['error'] is Map) {
    return Map<String, dynamic>.from(data['error'] as Map);
  }
  return null;
}

/// Aplatit `details` (format DRF : `{champ: [messages]}` ou objets imbriqués).
Map<String, List<String>> parseFieldErrors(Object? details) {
  final result = <String, List<String>>{};

  void visit(String prefix, Object? value) {
    if (value is Map) {
      value.forEach((key, v) {
        visit(prefix.isEmpty ? '$key' : '$prefix.$key', v);
      });
    } else if (value is List) {
      final messages = value.whereType<String>().toList();
      if (messages.isNotEmpty) {
        result[prefix] = [...?result[prefix], ...messages];
      }
      for (final item in value.whereType<Map<dynamic, dynamic>>()) {
        visit(prefix, item);
      }
    } else if (value is String) {
      result[prefix] = [...?result[prefix], value];
    }
  }

  visit('', details);
  return result;
}
