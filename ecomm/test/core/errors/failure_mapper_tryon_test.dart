import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/errors/failure_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _bad(int status, Object? data) => DioException(
  requestOptions: RequestOptions(path: '/api/tryon'),
  type: DioExceptionType.badResponse,
  response: Response<dynamic>(
    requestOptions: RequestOptions(path: '/api/tryon'),
    statusCode: status,
    data: data,
  ),
);

void main() {
  group('failure_mapper - 503 de l\'essayage (Module 15)', () {
    test('503 avec code + message -> ServerFailure(message, code)', () {
      final failure = mapToFailure(
        _bad(503, {
          'error': {
            'code': 'TRYON_BUDGET_EXHAUSTED',
            'message': 'Limite du jour atteinte',
          },
        }),
      );
      expect(failure, isA<ServerFailure>());
      expect(failure.message, 'Limite du jour atteinte');
      expect(failure.code, 'TRYON_BUDGET_EXHAUSTED');
    });

    test('503 sans corps : message générique inchangé', () {
      final failure = mapToFailure(_bad(503, null));
      expect(failure, isA<ServerFailure>());
      expect(failure.message, const ServerFailure().message);
      expect(failure.code, isNull);
    });

    test('503 avec code mais sans message -> générique', () {
      final failure = mapToFailure(
        _bad(503, {
          'error': {'code': 'X'},
        }),
      );
      expect(failure.message, const ServerFailure().message);
    });

    test('429 quota : code conservé', () {
      final failure = mapToFailure(
        _bad(429, {
          'error': {
            'code': 'TRYON_QUOTA_EXCEEDED',
            'message': 'Plus d\'essais',
          },
        }),
      );
      expect(failure, isA<TooManyRequestsFailure>());
      expect(failure.code, 'TRYON_QUOTA_EXCEEDED');
    });

    test('500 avec code reste générique', () {
      final failure = mapToFailure(
        _bad(500, {
          'error': {'code': 'X', 'message': 'secret'},
        }),
      );
      expect(failure.message, const ServerFailure().message);
    });
  });
}
