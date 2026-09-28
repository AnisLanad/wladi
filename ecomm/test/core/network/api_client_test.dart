import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._responder);

  final ResponseBody Function(RequestOptions) _responder;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _responder(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> body, int status) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

ApiClient _clientReturning(ResponseBody Function(RequestOptions) responder) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = _StubAdapter(responder);
  return ApiClient(dio);
}

void main() {
  test('get() renvoie directement les donnees en cas de succes', () async {
    final client = _clientReturning((options) => _json({'value': 42}, 200));

    final data = await client.get<Map<String, dynamic>>('/api/fake');

    expect(data, {'value': 42});
  });

  test('post() renvoie les donnees en cas de succes', () async {
    final client = _clientReturning((options) => _json({'created': true}, 201));

    final data = await client.post<Map<String, dynamic>>(
      '/api/fake',
      data: {'x': 1},
    );

    expect(data, {'created': true});
  });

  test('leve une Failure (jamais une DioException) en cas d erreur', () async {
    final client = _clientReturning(
      (options) => _json({
        'error': {'code': 'NOT_FOUND', 'message': 'Introuvable'},
      }, 404),
    );

    await expectLater(
      client.get<dynamic>('/api/fake'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('leve une ValidationFailure pour une reponse 400', () async {
    final client = _clientReturning(
      (options) => _json({
        'error': {
          'code': 'VALIDATION_ERROR',
          'message': 'Invalide',
          'details': {
            'email': ['Obligatoire'],
          },
        },
      }, 400),
    );

    try {
      await client.post<dynamic>('/api/fake', data: {});
      fail('une Failure aurait du etre levee');
    } catch (error) {
      expect(error, isA<ValidationFailure>());
      expect(error, isNot(isA<DioException>()));
    }
  });
}
