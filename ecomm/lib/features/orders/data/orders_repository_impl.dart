import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/order_entities.dart';
import '../domain/orders_repository.dart';
import 'datasources/orders_remote_datasource.dart';

class RemoteOrdersRepository implements OrdersRepository {
  RemoteOrdersRepository(this._remote);

  final OrdersRemoteDataSource _remote;

  @override
  Future<OrderPage> orders({
    required OrdersTab tab,
    int page = 1,
    int limit = 20,
  }) => _remote.orders(tab: tab, page: page, limit: limit);

  @override
  Future<OrderDetail> order(String id) => _remote.order(id);

  @override
  Future<ReorderResult> reorder(String id) => _remote.reorder(id);
}

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => RemoteOrdersRepository(ref.watch(ordersRemoteDataSourceProvider)),
);
