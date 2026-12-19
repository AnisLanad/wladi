import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../cart_fixtures.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient api;
  late CartRemoteDataSource ds;

  setUp(() {
    api = MockApiClient();
    ds = CartRemoteDataSource(api);
  });

  test('fetch parse le panier', () async {
    when(
      () => api.get<Map<String, dynamic>>(ApiEndpoints.cart),
    ).thenAnswer((_) async => cartJson([lineJson('p1')]));
    expect((await ds.fetch()).items.single.productId, 'p1');
  });

  test(
    'add envoie product_id / variant_id / quantity (variant omis si null)',
    () async {
      when(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.cartItems,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => cartJson([lineJson('p1')]));

      await ds.add(productId: 'p1', quantity: 2);
      await ds.add(productId: 'p1', variantId: 9, quantity: 1);

      final calls = verify(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.cartItems,
          data: captureAny(named: 'data'),
        ),
      ).captured;
      expect(calls[0], {'product_id': 'p1', 'quantity': 2});
      expect(calls[1], {'product_id': 'p1', 'variant_id': 9, 'quantity': 1});
    },
  );

  test('updateItem n\'envoie que les champs fournis', () async {
    when(
      () => api.patch<Map<String, dynamic>>(
        ApiEndpoints.cartItem('x'),
        data: any(named: 'data'),
      ),
    ).thenAnswer((_) async => cartJson([]));
    await ds.updateItem('x', quantity: 3);
    await ds.updateItem('x', selected: false);
    final calls = verify(
      () => api.patch<Map<String, dynamic>>(
        ApiEndpoints.cartItem('x'),
        data: captureAny(named: 'data'),
      ),
    ).captured;
    expect(calls[0], {'quantity': 3});
    expect(calls[1], {'selected': false});
  });

  test('removeItem, selectAll, clear', () async {
    when(
      () => api.delete<Map<String, dynamic>>(ApiEndpoints.cartItem('x')),
    ).thenAnswer((_) async => cartJson([]));
    when(
      () => api.patch<Map<String, dynamic>>(
        ApiEndpoints.cart,
        data: {'selected': true},
      ),
    ).thenAnswer((_) async => cartJson([lineJson('p1')]));
    when(() => api.delete<void>(ApiEndpoints.cart)).thenAnswer((_) async {});

    expect((await ds.removeItem('x')).isEmpty, isTrue);
    expect((await ds.selectAll(true)).items, hasLength(1));
    await ds.clear();
    verify(() => api.delete<void>(ApiEndpoints.cart)).called(1);
  });

  test(
    'merge et preview envoient les entrées ; preview vide sans appel',
    () async {
      when(
        () => api.post<Map<String, dynamic>>(any(), data: any(named: 'data')),
      ).thenAnswer((_) async => cartJson([lineJson('p1')]));
      const entries = [GuestCartEntry(productId: 'p1', quantity: 2)];

      await ds.merge(entries);
      await ds.preview(entries);
      verify(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.cartMerge,
          data: {
            'items': [entries.first.toJson()],
          },
        ),
      ).called(1);
      verify(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.cartPreview,
          data: {
            'items': [entries.first.toJson()],
          },
        ),
      ).called(1);

      clearInteractions(api);
      expect(await ds.preview(const []), Cart.empty);
      verifyZeroInteractions(api);
    },
  );

  test('recommendations : product_ids joints, data parsé', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.cartRecommendations,
        query: any(named: 'query'),
      ),
    ).thenAnswer(
      (_) async => {
        'data': [
          {'id': 'r1', 'slug': 'r1', 'name': 'Reco', 'price': '100.00'},
        ],
        'meta': {'total': 1},
      },
    );
    final products = await ds.recommendations(['a', 'b']);
    expect(products.single.id, 'r1');
    verify(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.cartRecommendations,
        query: {'product_ids': 'a,b'},
      ),
    ).called(1);
  });

  test('recommendations : data absent → liste vide', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.cartRecommendations,
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) async => <String, dynamic>{});
    expect(await ds.recommendations(const []), isEmpty);
  });
}
