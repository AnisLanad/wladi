import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/checkout_entities.dart';
import '../domain/checkout_repository.dart';
import 'datasources/checkout_remote_datasource.dart';

class RemoteCheckoutRepository implements CheckoutRepository {
  RemoteCheckoutRepository(this._remote);

  final CheckoutRemoteDataSource _remote;

  @override
  Future<PaymentOptions> paymentOptions() => _remote.paymentOptions();

  @override
  Future<CheckoutPreview> preview(CheckoutRequest request) =>
      _remote.preview(request);

  @override
  Future<PlacedOrder> placeOrder(CheckoutRequest request) =>
      _remote.placeOrder(request);

  @override
  Future<PlacedOrder> order(String id) => _remote.order(id);

  @override
  Future<PlacedOrder> submitReceipt(
    String orderId, {
    required List<int> bytes,
    required String filename,
  }) => _remote.submitReceipt(orderId, bytes: bytes, filename: filename);

  @override
  Future<PlacedOrder> cancel(
    String orderId, {
    required String reason,
    String note = '',
  }) => _remote.cancel(orderId, reason: reason, note: note);
}

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) =>
      RemoteCheckoutRepository(ref.watch(checkoutRemoteDataSourceProvider)),
);
