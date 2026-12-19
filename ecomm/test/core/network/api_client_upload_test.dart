import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this._status, this._body);

  final int _status;
  final Map<String, dynamic> _body;
  RequestOptions? captured;
  String? rawBody;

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

void main() {
  test(
    'upload() envoie un multipart avec le champ et le nom de fichier',
    () async {
      final adapter = _CapturingAdapter(201, {'id': 'o1'});
      final client = ApiClient(
        Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
      );

      final data = await client.upload<Map<String, dynamic>>(
        '/api/orders/o1/receipt',
        field: 'file',
        bytes: utf8.encode('PDFDATA'),
        filename: 'recu.pdf',
      );

      expect(data, {'id': 'o1'});
      expect(adapter.captured!.method, 'POST');
      expect(adapter.captured!.path, '/api/orders/o1/receipt');
      expect(
        adapter.captured!.headers[Headers.contentTypeHeader].toString(),
        contains('multipart/form-data'),
      );
      expect(adapter.rawBody, contains('name="file"'));
      expect(adapter.rawBody, contains('filename="recu.pdf"'));
      expect(adapter.rawBody, contains('PDFDATA'));
    },
  );

  test('upload() lève une Failure (jamais une DioException)', () async {
    final adapter = _CapturingAdapter(409, {
      'error': {
        'code': 'RECEIPT_ALREADY_SUBMITTED',
        'message': 'Un reçu est déjà en cours de validation.',
      },
    });
    final client = ApiClient(
      Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
    );

    await expectLater(
      client.upload<Map<String, dynamic>>(
        '/api/orders/o1/receipt',
        field: 'file',
        bytes: [1, 2],
        filename: 'a.png',
      ),
      throwsA(
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          'RECEIPT_ALREADY_SUBMITTED',
        ),
      ),
    );
  });

  test('upload() : 400 fichier refusé → ValidationFailure', () async {
    final adapter = _CapturingAdapter(400, {
      'error': {
        'code': 'VALIDATION_ERROR',
        'message': 'Invalide',
        'details': {
          'file': ['Formats acceptés : JPG, PNG, WebP ou PDF.'],
        },
      },
    });
    final client = ApiClient(
      Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
    );
    try {
      await client.upload<Map<String, dynamic>>(
        '/x',
        field: 'file',
        bytes: [1],
        filename: 'a.txt',
      );
      fail('Failure attendue');
    } on ValidationFailure catch (failure) {
      expect(failure.errorFor('file'), contains('Formats acceptés'));
    }
  });
}
