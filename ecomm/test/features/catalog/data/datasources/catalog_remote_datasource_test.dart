import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';

/// Adapte dio à des réponses stub, en capturant les `RequestOptions` pour
/// vérifier chemin et paramètres de requête (mêmes principes que
/// `test/core/network/api_client_test.dart`).
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._responder);

  final ResponseBody Function(RequestOptions) _responder;
  final captured = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured.add(options);
    return _responder(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, int status) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  late _StubAdapter adapter;
  late CatalogRemoteDataSource datasource;

  ApiClient buildClient(ResponseBody Function(RequestOptions) responder) {
    adapter = _StubAdapter(responder);
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = adapter;
    return ApiClient(dio);
  }

  group('home', () {
    test('appelle /api/home avec le tab en query', () async {
      final api = buildClient(
        (_) => _json({
          'tabs': [],
          'banners': [],
          'categories': [],
          'new_products': [],
          'daily_deals': [],
          'best_sellers': [],
        }, 200),
      );
      datasource = CatalogRemoteDataSource(api);

      await datasource.home('mens');

      expect(adapter.captured.single.path, '/api/home');
      expect(adapter.captured.single.queryParameters, {'tab': 'mens'});
    });
  });

  group('categories', () {
    test('appelle /api/categories et lit data + promo_strip', () async {
      final api = buildClient(
        (_) => _json({
          'data': [
            {'id': 1, 'name': "Men's", 'slug': 'mens'},
          ],
          'promo_strip': {'text': 'Promo', 'link': ''},
        }, 200),
      );
      datasource = CatalogRemoteDataSource(api);

      final result = await datasource.categories();

      expect(adapter.captured.single.path, '/api/categories');
      expect(result.roots, hasLength(1));
      expect(result.promoStrip?.text, 'Promo');
    });

    test('promo_strip absent -> null sans erreur', () async {
      final api = buildClient((_) => _json({'data': []}, 200));
      datasource = CatalogRemoteDataSource(api);

      final result = await datasource.categories();

      expect(result.promoStrip, isNull);
      expect(result.roots, isEmpty);
    });
  });

  group('brands', () {
    test('appelle /api/brands', () async {
      final api = buildClient(
        (_) => _json({
          'data': [
            {'id': 1, 'name': 'Lacoste', 'slug': 'lacoste'},
          ],
        }, 200),
      );
      datasource = CatalogRemoteDataSource(api);

      final result = await datasource.brands();

      expect(adapter.captured.single.path, '/api/brands');
      expect(result.single.slug, 'lacoste');
    });
  });

  group('products', () {
    test('fusionne query, page et limit ; lit meta', () async {
      final api = buildClient(
        (_) => _json({
          'data': [
            {
              'id': 'p1',
              'slug': 'p1',
              'name': 'P1',
              'price': '10.00',
              'stock_status': 'in_stock',
            },
          ],
          'meta': {'page': 2, 'limit': 20, 'total': 45},
        }, 200),
      );
      datasource = CatalogRemoteDataSource(api);

      final result = await datasource.products(
        {'category': 'mens'},
        page: 2,
        limit: 20,
      );

      expect(adapter.captured.single.path, '/api/products');
      expect(adapter.captured.single.queryParameters, {
        'category': 'mens',
        'page': '2',
        'limit': '20',
      });
      expect(result.page, 2);
      expect(result.total, 45);
      expect(result.items.single.slug, 'p1');
    });

    test(
      'meta absente -> retombe sur page/limit demandes et total = items',
      () async {
        final api = buildClient((_) => _json({'data': []}, 200));
        datasource = CatalogRemoteDataSource(api);

        final result = await datasource.products({}, page: 3, limit: 10);

        expect(result.page, 3);
        expect(result.limit, 10);
        expect(result.total, 0);
      },
    );
  });

  group('filters', () {
    test('appelle /api/products/filters avec les parametres fournis', () async {
      final api = buildClient(
        (_) => _json({
          'brands': [],
          'sizes': [],
          'colors': [],
          'fits': [],
          'seasons': [],
          'min_price': '0',
          'max_price': '0',
        }, 200),
      );
      datasource = CatalogRemoteDataSource(api);

      await datasource.filters({'category': 'mens', 'q': 'polo'});

      expect(adapter.captured.single.path, '/api/products/filters');
      expect(adapter.captured.single.queryParameters, {
        'category': 'mens',
        'q': 'polo',
      });
    });
  });

  group('product', () {
    test('encode le slug dans le chemin', () async {
      final api = buildClient(
        (_) => _json({
          'id': 'p1',
          'slug': 'polo été',
          'name': 'Polo',
          'price': '10.00',
          'stock_status': 'in_stock',
        }, 200),
      );
      datasource = CatalogRemoteDataSource(api);

      await datasource.product('polo été');

      expect(
        adapter.captured.single.path,
        '/api/products/polo%20%C3%A9t%C3%A9',
      );
    });

    test('404 -> NotFoundFailure', () async {
      final api = buildClient(
        (_) => _json({
          'error': {'code': 'NOT_FOUND', 'message': 'Introuvable'},
        }, 404),
      );
      datasource = CatalogRemoteDataSource(api);

      await expectLater(
        datasource.product('inconnu'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  group('search', () {
    test('appelle /api/search avec q', () async {
      final api = buildClient(
        (_) => _json({'products': [], 'categories': []}, 200),
      );
      datasource = CatalogRemoteDataSource(api);

      await datasource.search('polo');

      expect(adapter.captured.single.path, '/api/search');
      expect(adapter.captured.single.queryParameters, {'q': 'polo'});
    });
  });

  group('erreurs reseau', () {
    test('erreur de connexion -> NetworkFailure', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://test'))
        ..httpClientAdapter = _FailingAdapter(
          DioException(
            requestOptions: RequestOptions(path: '/api/home'),
            type: DioExceptionType.connectionError,
          ),
        );
      datasource = CatalogRemoteDataSource(ApiClient(dio));

      await expectLater(datasource.home('all'), throwsA(isA<NetworkFailure>()));
    });

    test('reponse 400 -> ValidationFailure avec details', () async {
      final api = buildClient(
        (_) => _json({
          'error': {
            'code': 'VALIDATION_ERROR',
            'message': 'Invalide',
            'details': {
              'q': ['Trop court'],
            },
          },
        }, 400),
      );
      datasource = CatalogRemoteDataSource(api);

      try {
        await datasource.search('a');
        fail('une Failure aurait du etre levee');
      } catch (error) {
        expect(error, isA<ValidationFailure>());
        expect((error as ValidationFailure).errorFor('q'), 'Trop court');
      }
    });
  });
}

class _FailingAdapter implements HttpClientAdapter {
  _FailingAdapter(this._error);

  final DioException _error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Future.error(_error);

  @override
  void close({bool force = false}) {}
}
