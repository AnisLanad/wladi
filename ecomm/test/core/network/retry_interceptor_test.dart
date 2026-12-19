import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ecomm/core/network/retry_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

/// Adaptateur factice : chaque appel consomme la prochaine réponse (ou lève
/// l'erreur) programmée pour le chemin.
class ScriptedAdapter implements HttpClientAdapter {
  final Map<String, List<Object Function(RequestOptions)>> _scripts = {};
  final List<RequestOptions> requests = [];

  void script(String path, List<Object Function(RequestOptions)> steps) {
    _scripts[path] = steps;
  }

  int callCount(String path) => requests.where((r) => r.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final queue = _scripts[options.path]!;
    final step = queue.length > 1 ? queue.removeAt(0) : queue.first;
    final result = step(options);
    if (result is DioException) throw result;
    return result as ResponseBody;
  }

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

DioException _timeout(RequestOptions o) =>
    DioException(requestOptions: o, type: DioExceptionType.receiveTimeout);

DioException _connectionError(RequestOptions o) =>
    DioException(requestOptions: o, type: DioExceptionType.connectionError);

Dio _buildDio(ScriptedAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = adapter;
  dio.interceptors.add(
    RetryInterceptor(dio: dio, delays: const [Duration.zero]),
  );
  return dio;
}

void main() {
  late ScriptedAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = ScriptedAdapter();
    dio = _buildDio(adapter);
  });

  test('rejoue un GET après un timeout et renvoie le succès', () async {
    adapter.script('/api/home', [
      _timeout,
      (_) => _json({'ok': true}, 200),
    ]);

    final response = await dio.get<Map<String, dynamic>>('/api/home');

    expect(response.data, {'ok': true});
    expect(adapter.callCount('/api/home'), 2);
  });

  test('rejoue un GET sur 503 (instance en redémarrage)', () async {
    adapter.script('/api/products', [
      (_) => _json({'error': 'down'}, 503),
      (_) => _json({'data': []}, 200),
    ]);

    final response = await dio.get<Map<String, dynamic>>('/api/products');

    expect(response.statusCode, 200);
    expect(adapter.callCount('/api/products'), 2);
  });

  test('abandonne après maxRetries tentatives supplémentaires', () async {
    adapter.script('/api/home', [_connectionError]);

    await expectLater(
      dio.get<dynamic>('/api/home'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
    expect(adapter.callCount('/api/home'), 3); // 1 + 2 retries
  });

  test('ne rejoue jamais un POST', () async {
    adapter.script('/api/orders', [_timeout]);

    await expectLater(
      dio.post<dynamic>('/api/orders', data: {'x': 1}),
      throwsA(isA<DioException>()),
    );
    expect(adapter.callCount('/api/orders'), 1);
  });

  test('ne rejoue pas une erreur 4xx', () async {
    adapter.script('/api/me', [
      (_) => _json({'error': {}}, 401),
    ]);

    await expectLater(
      dio.get<dynamic>('/api/me'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.callCount('/api/me'), 1);
  });
}
