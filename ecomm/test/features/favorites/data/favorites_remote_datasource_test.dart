import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

Map<String, dynamic> productJson(String id) => {
  'id': id,
  'slug': 'slug-$id',
  'name': 'Produit $id',
  'price': '3500.00',
  'is_favorite': true,
};

void main() {
  late MockApiClient api;
  late FavoritesRemoteDataSource datasource;

  setUp(() {
    api = MockApiClient();
    datasource = FavoritesRemoteDataSource(api);
  });

  test('ids parse product_ids en Set', () async {
    when(
      () => api.get<Map<String, dynamic>>(ApiEndpoints.favoriteIds),
    ).thenAnswer(
      (_) async => {
        'product_ids': ['a', 'b', 'a'],
      },
    );

    expect(await datasource.ids(), {'a', 'b'});
  });

  test('ids tolere une reponse sans product_ids', () async {
    when(
      () => api.get<Map<String, dynamic>>(ApiEndpoints.favoriteIds),
    ).thenAnswer((_) async => <String, dynamic>{});

    expect(await datasource.ids(), isEmpty);
  });

  test('list passe page/limit et parse data + meta', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.favorites,
        query: any(named: 'query'),
      ),
    ).thenAnswer(
      (_) async => {
        'data': [productJson('p1'), productJson('p2')],
        'meta': {'page': 2, 'limit': 5, 'total': 12},
      },
    );

    final result = await datasource.list(page: 2, limit: 5);

    expect(result.items.map((p) => p.id), ['p1', 'p2']);
    expect(result.items.first.isFavorite, isTrue);
    expect((result.page, result.limit, result.total), (2, 5, 12));
    expect(result.hasMore, isTrue);
    verify(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.favorites,
        query: {'page': '2', 'limit': '5'},
      ),
    ).called(1);
  });

  test('list sans meta retombe sur les valeurs demandees', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.favorites,
        query: any(named: 'query'),
      ),
    ).thenAnswer(
      (_) async => {
        'data': [productJson('p1')],
      },
    );

    final result = await datasource.list(page: 1, limit: 20);

    expect((result.page, result.limit, result.total), (1, 20, 1));
  });

  test('productsByIds([]) ne fait aucun appel', () async {
    expect(await datasource.productsByIds([]), isEmpty);

    verifyZeroInteractions(api);
  });

  test('productsByIds joint les ids par des virgules', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.products,
        query: any(named: 'query'),
      ),
    ).thenAnswer(
      (_) async => {
        'data': [productJson('a'), productJson('b')],
      },
    );

    final products = await datasource.productsByIds(['a', 'b']);

    expect(products.map((p) => p.id), ['a', 'b']);
    verify(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.products,
        query: {'ids': 'a,b', 'limit': '2'},
      ),
    ).called(1);
  });

  test('add / remove appellent POST / DELETE sur /favorites/<id>', () async {
    when(() => api.post<void>(any())).thenAnswer((_) async {});
    when(() => api.delete<void>(any())).thenAnswer((_) async {});

    await datasource.add('p1');
    await datasource.remove('p1');

    verify(() => api.post<void>('/api/favorites/p1')).called(1);
    verify(() => api.delete<void>('/api/favorites/p1')).called(1);
  });

  test('merge envoie product_ids et parse la reponse', () async {
    when(
      () => api.post<Map<String, dynamic>>(
        ApiEndpoints.favoritesMerge,
        data: any(named: 'data'),
      ),
    ).thenAnswer(
      (_) async => {
        'product_ids': ['a', 'b', 'c'],
      },
    );

    final merged = await datasource.merge(['a', 'b']);

    expect(merged, {'a', 'b', 'c'});
    verify(
      () => api.post<Map<String, dynamic>>(
        ApiEndpoints.favoritesMerge,
        data: {
          'product_ids': ['a', 'b'],
        },
      ),
    ).called(1);
  });
}
