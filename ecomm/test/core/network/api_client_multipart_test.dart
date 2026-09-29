import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this._status, this._body);

  final int _status;
  final Map<String, dynamic> _body;
  RequestOptions? captured;
  String rawBody = '';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured = options;
    if (requestStream != null) {
      final chunks = await requestStream.toList();
      rawBody = latin1.decode(chunks.expand((c) => c).toList());
    }
    return ResponseBody.fromString(
      jsonEncode(_body),
      _status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiClient clientWith(HttpClientAdapter adapter) => ApiClient(
  Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
);

void main() {
  test(
    'multipart() : POST par défaut, champs texte et plusieurs fichiers',
    () async {
      final adapter = _Adapter(201, {'id': 1});
      final data = await clientWith(adapter).multipart<Map<String, dynamic>>(
        '/api/products/p1/reviews',
        fields: {'rating': 4, 'title': 'Bien'},
        files: {
          'images': [
            UploadFile(bytes: utf8.encode('IMG1'), filename: 'a.jpg'),
            UploadFile(bytes: utf8.encode('IMG2'), filename: 'b.png'),
          ],
        },
      );
      expect(data, {'id': 1});
      expect(adapter.captured!.method, 'POST');
      expect(adapter.captured!.path, '/api/products/p1/reviews');
      expect(
        adapter.captured!.headers[Headers.contentTypeHeader].toString(),
        contains('multipart/form-data'),
      );
      final body = adapter.rawBody;
      expect(body, contains('name="rating"'));
      expect(body, contains('4'));
      expect(body, contains('name="title"'));
      expect(body, contains('Bien'));
      expect('name="images"'.allMatches(body), hasLength(2));
      expect(body, contains('filename="a.jpg"'));
      expect(body, contains('filename="b.png"'));
      expect(body, contains('IMG1'));
      expect(body, contains('IMG2'));
    },
  );

  test('multipart() : champs nuls ignorés, méthode PATCH', () async {
    final adapter = _Adapter(200, {'id': 1});
    await clientWith(adapter).multipart<Map<String, dynamic>>(
      '/api/reviews/1',
      method: 'PATCH',
      fields: {'rating': 3, 'order_id': null},
    );
    expect(adapter.captured!.method, 'PATCH');
    expect(adapter.rawBody, contains('name="rating"'));
    expect(adapter.rawBody, isNot(contains('order_id')));
    expect(adapter.rawBody, isNot(contains('filename')));
  });

  test('multipart() : 422 -> BusinessFailure avec code', () async {
    final adapter = _Adapter(422, {
      'error': {'code': 'NOT_PURCHASED', 'message': 'Pas reçu'},
    });
    await expectLater(
      clientWith(adapter).multipart<Map<String, dynamic>>('/x'),
      throwsA(
        isA<BusinessFailure>().having((f) => f.code, 'code', 'NOT_PURCHASED'),
      ),
    );
  });

  test('multipart() : 400 -> ValidationFailure par champ', () async {
    final adapter = _Adapter(400, {
      'error': {
        'code': 'VALIDATION_ERROR',
        'message': 'Invalide',
        'details': {
          'images': ['4 photos maximum.'],
        },
      },
    });
    try {
      await clientWith(adapter).multipart<Map<String, dynamic>>('/x');
      fail('Failure attendue');
    } on ValidationFailure catch (failure) {
      expect(failure.errorFor('images'), '4 photos maximum.');
    }
  });
}
