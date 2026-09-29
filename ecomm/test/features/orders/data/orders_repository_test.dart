import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:ecomm/features/orders/data/orders_repository_impl.dart';
import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../orders_fixtures.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient api;
  late RemoteOrdersRepository repo;

  setUp(() {
    api = MockApiClient();
    repo = RemoteOrdersRepository(OrdersRemoteDataSource(api));
  });

  test('orders : GET /api/orders avec tab, page et limit', () async {
    when(
      () => api.get<Map<String, dynamic>>(
        ApiEndpoints.orders,
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) async => pageJson());
    final page = await repo.orders(
      tab: OrdersTab.completed,
      page: 2,
      limit: 10,
    );
    expect(page.items.single.number, 'CMD-2026-000001');
    final query =
        verify(
              () => api.get<Map<String, dynamic>>(
                ApiEndpoints.orders,
                query: captureAny(named: 'query'),
              ),
            ).captured.single
            as Map<String, dynamic>;
    expect(query, {'tab': 'completed', 'page': 2, 'limit': 10});
  });

  test('order : GET /api/orders/<id>', () async {
    when(
      () => api.get<Map<String, dynamic>>(ApiEndpoints.order('o1')),
    ).thenAnswer((_) async => detailJson());
    final d = await repo.order('o1');
    expect(d.id, 'o1');
    expect(d.total, 2600);
  });

  test('reorder : POST /api/orders/<id>/reorder', () async {
    when(
      () => api.post<Map<String, dynamic>>(ApiEndpoints.orderReorder('o1')),
    ).thenAnswer(
      (_) async => {
        'added': [{}],
        'skipped': [
          {'name': 'A', 'reason': 'unavailable'},
        ],
      },
    );
    final r = await repo.reorder('o1');
    expect(r.addedCount, 1);
    expect(r.skipped, ['A']);
  });

  test(
    'les Failure de l\'ApiClient sont propagées (422 NOTHING_TO_REORDER)',
    () async {
      when(
        () => api.post<Map<String, dynamic>>(ApiEndpoints.orderReorder('o1')),
      ).thenThrow(const BusinessFailure('Rien', code: 'NOTHING_TO_REORDER'));
      expect(
        repo.reorder('o1'),
        throwsA(
          isA<Failure>().having((f) => f.code, 'code', 'NOTHING_TO_REORDER'),
        ),
      );
    },
  );
}
