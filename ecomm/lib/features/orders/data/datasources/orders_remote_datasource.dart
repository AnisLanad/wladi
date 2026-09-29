import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/order_entities.dart';
import '../models/order_models.dart';

/// Appels HTTP du suivi des commandes (lèvent une `Failure`).
class OrdersRemoteDataSource {
  OrdersRemoteDataSource(this._api);

  final ApiClient _api;

  Future<OrderPage> orders({
    required OrdersTab tab,
    int page = 1,
    int limit = 20,
  }) async => orderPageFromJson(
    await _api.get<Map<String, dynamic>>(
      ApiEndpoints.orders,
      query: {'tab': tab.apiValue, 'page': page, 'limit': limit},
    ),
  );

  Future<OrderDetail> order(String id) async => OrderDetailModel.fromJson(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.order(id)),
  ).toEntity();

  Future<ReorderResult> reorder(String id) async => reorderResultFromJson(
    await _api.post<Map<String, dynamic>>(ApiEndpoints.orderReorder(id)),
  );
}

final ordersRemoteDataSourceProvider = Provider<OrdersRemoteDataSource>(
  (ref) => OrdersRemoteDataSource(ref.watch(apiClientProvider)),
);
