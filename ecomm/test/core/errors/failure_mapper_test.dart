import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/errors/failure_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

RequestOptions _opts() => RequestOptions(path: '/api/fake');

DioException _dioType(DioExceptionType type, {Response<dynamic>? response}) =>
    DioException(requestOptions: _opts(), type: type, response: response);

Response<dynamic> _response(int status, Object? data) =>
    Response<dynamic>(requestOptions: _opts(), statusCode: status, data: data);

void main() {
  group('mapToFailure - types Dio', () {
    test('connectionTimeout -> TimeoutFailure', () {
      expect(
        mapToFailure(_dioType(DioExceptionType.connectionTimeout)),
        isA<TimeoutFailure>(),
      );
    });

    test('sendTimeout -> TimeoutFailure', () {
      expect(
        mapToFailure(_dioType(DioExceptionType.sendTimeout)),
        isA<TimeoutFailure>(),
      );
    });

    test('receiveTimeout -> TimeoutFailure', () {
      expect(
        mapToFailure(_dioType(DioExceptionType.receiveTimeout)),
        isA<TimeoutFailure>(),
      );
    });

    test('connectionError -> NetworkFailure', () {
      expect(
        mapToFailure(_dioType(DioExceptionType.connectionError)),
        isA<NetworkFailure>(),
      );
    });

    test('unknown sans reponse -> NetworkFailure', () {
      expect(
        mapToFailure(_dioType(DioExceptionType.unknown)),
        isA<NetworkFailure>(),
      );
    });

    test('cancel sans reponse -> NetworkFailure', () {
      expect(
        mapToFailure(_dioType(DioExceptionType.cancel)),
        isA<NetworkFailure>(),
      );
    });
  });

  group('mapToFailure - codes HTTP', () {
    test('400 -> ValidationFailure avec fieldErrors et errorFor', () {
      final failure = mapToFailure(
        _dioType(
          DioExceptionType.badResponse,
          response: _response(400, {
            'error': {
              'code': 'VALIDATION_ERROR',
              'message': 'Donnees invalides',
              'details': {
                'email': ['Ce champ est requis.'],
              },
            },
          }),
        ),
      );

      expect(failure, isA<ValidationFailure>());
      final validation = failure as ValidationFailure;
      expect(validation.message, 'Donnees invalides');
      expect(validation.code, 'VALIDATION_ERROR');
      expect(validation.errorFor('email'), 'Ce champ est requis.');
      expect(validation.errorFor('inconnu'), isNull);
    });

    test('400 avec corps non conforme -> message par defaut', () {
      final failure = mapToFailure(
        _dioType(
          DioExceptionType.badResponse,
          response: _response(400, 'oops'),
        ),
      );

      expect(failure, isA<ValidationFailure>());
      expect(
        (failure as ValidationFailure).message,
        'Les données envoyées sont invalides.',
      );
      expect(failure.fieldErrors, isEmpty);
    });

    test('401 -> UnauthorizedFailure', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(401, null)),
      );
      expect(failure, isA<UnauthorizedFailure>());
    });

    test('401 avec message API -> message conserve', () {
      final failure = mapToFailure(
        _dioType(
          DioExceptionType.badResponse,
          response: _response(401, {
            'error': {'code': 'UNAUTHENTICATED', 'message': 'Jeton expire.'},
          }),
        ),
      );
      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.message, 'Jeton expire.');
      expect(failure.code, 'UNAUTHENTICATED');
    });

    test('403 -> ForbiddenFailure', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(403, null)),
      );
      expect(failure, isA<ForbiddenFailure>());
    });

    test('404 -> NotFoundFailure', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(404, null)),
      );
      expect(failure, isA<NotFoundFailure>());
    });

    test('409 -> ConflictFailure', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(409, null)),
      );
      expect(failure, isA<ConflictFailure>());
      expect(failure.message, 'Cette ressource existe déjà.');
    });

    test('422 -> BusinessFailure', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(422, null)),
      );
      expect(failure, isA<BusinessFailure>());
      expect(failure.message, 'Opération impossible.');
    });

    test('422 : details de l\'API exposés sur BusinessFailure', () {
      final failure = mapToFailure(
        _dioType(
          DioExceptionType.badResponse,
          response: _response(422, {
            'error': {
              'code': 'COUPON_MIN_ORDER_NOT_REACHED',
              'message': 'Seuil',
              'details': {'min_order_amount': '3000.00', 'missing': '500.00'},
            },
          }),
        ),
      );
      expect(failure, isA<BusinessFailure>());
      expect(failure.code, 'COUPON_MIN_ORDER_NOT_REACHED');
      expect((failure as BusinessFailure).details, {
        'min_order_amount': '3000.00',
        'missing': '500.00',
      });
    });

    test('422 sans details (ou details en liste) : map vide', () {
      for (final details in [
        null,
        ['a'],
      ]) {
        final failure = mapToFailure(
          _dioType(
            DioExceptionType.badResponse,
            response: _response(422, {
              'error': {'code': 'X', 'message': 'm', 'details': details},
            }),
          ),
        );
        expect((failure as BusinessFailure).details, isEmpty);
      }
    });

    test('429 -> TooManyRequestsFailure', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(429, null)),
      );
      expect(failure, isA<TooManyRequestsFailure>());
    });

    test('500 -> ServerFailure', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(500, null)),
      );
      expect(failure, isA<ServerFailure>());
    });

    test('503 -> ServerFailure (>= 500)', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(503, null)),
      );
      expect(failure, isA<ServerFailure>());
    });

    test('statut inconnu sans message -> UnknownFailure', () {
      final failure = mapToFailure(
        _dioType(DioExceptionType.badResponse, response: _response(418, null)),
      );
      expect(failure, isA<UnknownFailure>());
    });
  });

  test('une Failure deja mappee est renvoyee telle quelle', () {
    const failure = BusinessFailure('Stock insuffisant');
    expect(mapToFailure(failure), same(failure));
  });

  test(
    'une Failure portee par DioException.error est renvoyee telle quelle',
    () {
      const failure = ConflictFailure('Deja existant');
      final exception = DioException(
        requestOptions: _opts(),
        type: DioExceptionType.unknown,
        error: failure,
      );
      expect(mapToFailure(exception), same(failure));
    },
  );

  test('une erreur quelconque -> UnknownFailure', () {
    expect(mapToFailure(Object()), isA<UnknownFailure>());
    expect(mapToFailure('erreur texte'), isA<UnknownFailure>());
    expect(mapToFailure(Exception('boom')), isA<UnknownFailure>());
  });

  group('parseFieldErrors', () {
    test('aplati les details imbriques avec un prefixe compose', () {
      final result = parseFieldErrors({
        'address': {
          'city': ['Ville invalide'],
        },
      });

      expect(result, {
        'address.city': ['Ville invalide'],
      });
    });

    test('gere une liste plate de messages', () {
      final result = parseFieldErrors({
        'email': ['Obligatoire', 'Format invalide'],
      });

      expect(result, {
        'email': ['Obligatoire', 'Format invalide'],
      });
    });

    test('gere une liste d objets imbriques', () {
      final result = parseFieldErrors({
        'items': [
          {
            'sku': ['Introuvable'],
          },
          {
            'quantity': ['Doit etre positif'],
          },
        ],
      });

      expect(result, {
        'items.sku': ['Introuvable'],
        'items.quantity': ['Doit etre positif'],
      });
    });

    test('details null -> map vide', () {
      expect(parseFieldErrors(null), isEmpty);
    });
  });
}
