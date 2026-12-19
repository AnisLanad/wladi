import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ecomm/core/network/auth_interceptor.dart';
import 'package:ecomm/core/storage/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

/// Adaptateur factice scriptable par chemin : chaque appel consomme la
/// prochaine reponse programmee (ou reutilise la derniere s'il n'y en a
/// qu'une), ce qui permet de simuler un 401 puis un succes au retry.
class ScriptedAdapter implements HttpClientAdapter {
  final Map<String, List<ResponseBody Function(RequestOptions)>> _scripts = {};
  final List<RequestOptions> requests = [];

  void script(
    String path,
    List<ResponseBody Function(RequestOptions)> responses,
  ) {
    _scripts[path] = responses;
  }

  int callCount(String path) => requests.where((r) => r.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final queue = _scripts[options.path];
    if (queue == null || queue.isEmpty) {
      throw StateError('Aucune reponse scriptee pour ${options.path}');
    }
    final builder = queue.length > 1 ? queue.removeAt(0) : queue.first;
    return builder(options);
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

Dio _buildDio(ScriptedAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter;

void main() {
  late MockTokenStorage tokenStorage;
  late ScriptedAdapter adapter;
  late Dio dio;
  late bool sessionExpired;

  setUpAll(() {
    registerFallbackValue(
      const StoredTokens(access: 'fallback', refresh: 'fallback'),
    );
  });

  setUp(() {
    tokenStorage = MockTokenStorage();
    adapter = ScriptedAdapter();
    sessionExpired = false;
    dio = _buildDio(adapter);
    dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: tokenStorage,
        refreshDio: _buildDio(adapter),
        retryDio: _buildDio(adapter),
        onSessionExpired: () => sessionExpired = true,
      ),
    );
  });

  test('ajoute le Bearer quand un token est present', () async {
    when(tokenStorage.readAccess).thenAnswer((_) async => 'access-1');
    adapter.script('/api/resource', [
      (options) {
        expect(options.headers['Authorization'], 'Bearer access-1');
        return _json({'ok': true}, 200);
      },
    ]);

    final response = await dio.get<dynamic>('/api/resource');

    expect(response.statusCode, 200);
  });

  test('n ajoute pas de Bearer sur /api/auth/login', () async {
    when(tokenStorage.readAccess).thenAnswer((_) async => 'access-1');
    adapter.script('/api/auth/login', [
      (options) {
        expect(options.headers.containsKey('Authorization'), isFalse);
        return _json({'access': 'a', 'refresh': 'r'}, 200);
      },
    ]);

    await dio.post<dynamic>('/api/auth/login', data: {'email': 'x'});

    verifyNever(tokenStorage.readAccess);
  });

  test('n ajoute pas de Bearer sur /api/auth/refresh', () async {
    adapter.script('/api/auth/refresh', [
      (options) {
        expect(options.headers.containsKey('Authorization'), isFalse);
        return _json({'access': 'a', 'refresh': 'r'}, 200);
      },
    ]);

    await dio.post<dynamic>('/api/auth/refresh', data: {'refresh': 'old'});

    verifyNever(tokenStorage.readAccess);
  });

  test(
    'sur 401 : un envoi multipart (avatar, recu) est rejoue apres le refresh',
    () async {
      when(tokenStorage.readAccess).thenAnswer((_) async => 'old-access');
      when(tokenStorage.readRefresh).thenAnswer((_) async => 'old-refresh');
      when(() => tokenStorage.save(any())).thenAnswer((_) async {});
      when(tokenStorage.clear).thenAnswer((_) async {});

      adapter.script('/api/users/me/avatar', [
        (_) => _json({
          'error': {'code': 'UNAUTHENTICATED', 'message': 'expire'},
        }, 401),
        (options) {
          expect(options.headers['Authorization'], 'Bearer new-access');
          // Le corps rejoue est une copie neuve, pas le FormData deja lu.
          expect(options.data, isA<FormData>());
          expect((options.data as FormData).files.single.key, 'avatar');
          return _json({'ok': true}, 200);
        },
      ]);
      adapter.script('/api/auth/refresh', [
        (_) => _json({'access': 'new-access', 'refresh': 'new-refresh'}, 200),
      ]);

      final response = await dio.post<dynamic>(
        '/api/users/me/avatar',
        data: FormData.fromMap({
          'avatar': MultipartFile.fromBytes([1, 2, 3], filename: 'a.png'),
        }),
      );

      expect(response.statusCode, 200);
      expect(adapter.callCount('/api/users/me/avatar'), 2);
      expect(sessionExpired, isFalse);
    },
  );

  test(
    'sur 401 : rafraichit puis rejoue la requete avec le nouveau token',
    () async {
      when(tokenStorage.readAccess).thenAnswer((_) async => 'old-access');
      when(tokenStorage.readRefresh).thenAnswer((_) async => 'old-refresh');
      when(() => tokenStorage.save(any())).thenAnswer((_) async {});
      when(tokenStorage.clear).thenAnswer((_) async {});

      adapter.script('/api/resource', [
        (options) => _json({
          'error': {'code': 'UNAUTHENTICATED'},
        }, 401),
        (options) {
          expect(options.headers['Authorization'], 'Bearer new-access');
          return _json({'ok': true}, 200);
        },
      ]);
      adapter.script('/api/auth/refresh', [
        (options) {
          final body = options.data as Map<String, dynamic>;
          expect(body['refresh'], 'old-refresh');
          return _json({'access': 'new-access', 'refresh': 'new-refresh'}, 200);
        },
      ]);

      final response = await dio.get<dynamic>('/api/resource');

      expect(response.statusCode, 200);
      expect(adapter.callCount('/api/resource'), 2);
      expect(adapter.callCount('/api/auth/refresh'), 1);
      final saved =
          verify(() => tokenStorage.save(captureAny())).captured.single
              as StoredTokens;
      expect(saved.access, 'new-access');
      expect(saved.refresh, 'new-refresh');
      expect(sessionExpired, isFalse);
    },
  );

  test(
    'si le refresh echoue : purge le stockage, notifie la session expiree et propage le 401',
    () async {
      when(tokenStorage.readAccess).thenAnswer((_) async => 'old-access');
      when(tokenStorage.readRefresh).thenAnswer((_) async => 'old-refresh');
      when(tokenStorage.clear).thenAnswer((_) async {});

      adapter.script('/api/resource', [
        (options) => _json({
          'error': {'code': 'UNAUTHENTICATED'},
        }, 401),
      ]);
      adapter.script('/api/auth/refresh', [
        (options) => _json({
          'error': {'code': 'UNAUTHENTICATED'},
        }, 400),
      ]);

      await expectLater(
        dio.get<dynamic>('/api/resource'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'statusCode',
            401,
          ),
        ),
      );

      expect(sessionExpired, isTrue);
      verify(tokenStorage.clear).called(1);
      expect(adapter.callCount('/api/resource'), 1);
    },
  );

  test(
    'ne relance pas la requete plusieurs fois (pas de boucle infinie)',
    () async {
      when(tokenStorage.readAccess).thenAnswer((_) async => 'old-access');
      when(tokenStorage.readRefresh).thenAnswer((_) async => 'old-refresh');
      when(() => tokenStorage.save(any())).thenAnswer((_) async {});
      when(tokenStorage.clear).thenAnswer((_) async {});

      // Meme apres refresh, la ressource continue a repondre 401.
      adapter.script('/api/resource', [
        (options) => _json({
          'error': {'code': 'UNAUTHENTICATED'},
        }, 401),
      ]);
      adapter.script('/api/auth/refresh', [
        (options) =>
            _json({'access': 'new-access', 'refresh': 'new-refresh'}, 200),
      ]);

      await expectLater(
        dio.get<dynamic>('/api/resource'),
        throwsA(isA<DioException>()),
      );

      // Un seul essai initial + une seule relance = 2 appels, jamais plus.
      expect(adapter.callCount('/api/resource'), 2);
      expect(adapter.callCount('/api/auth/refresh'), 1);
    },
  );

  test(
    'pas de refresh declenche si aucun refresh token n est stocke',
    () async {
      when(tokenStorage.readAccess).thenAnswer((_) async => 'old-access');
      when(tokenStorage.readRefresh).thenAnswer((_) async => null);

      adapter.script('/api/resource', [
        (options) => _json({
          'error': {'code': 'UNAUTHENTICATED'},
        }, 401),
      ]);

      await expectLater(
        dio.get<dynamic>('/api/resource'),
        throwsA(isA<DioException>()),
      );

      expect(adapter.callCount('/api/auth/refresh'), 0);
      verifyNever(() => tokenStorage.save(any()));
      expect(sessionExpired, isFalse);
    },
  );
}
