import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/checkout_entities.dart';
import '../models/checkout_models.dart';

/// Appels HTTP du checkout et des commandes (lèvent une `Failure`).
class CheckoutRemoteDataSource {
  CheckoutRemoteDataSource(this._api);

  final ApiClient _api;

  Future<PaymentOptions> paymentOptions() async => PaymentOptionsModel.fromJson(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.paymentMethods),
  ).toEntity();

  Future<CheckoutPreview> preview(CheckoutRequest request) async =>
      CheckoutPreviewModel.fromJson(
        await _api.post<Map<String, dynamic>>(
          ApiEndpoints.ordersPreview,
          data: request.toJson(),
        ),
      ).toEntity();

  Future<PlacedOrder> placeOrder(CheckoutRequest request) async => _order(
    await _api.post<Map<String, dynamic>>(
      ApiEndpoints.orders,
      data: request.toJson(),
    ),
  );

  Future<PlacedOrder> order(String id) async =>
      _order(await _api.get<Map<String, dynamic>>(ApiEndpoints.order(id)));

  Future<PlacedOrder> submitReceipt(
    String orderId, {
    required List<int> bytes,
    required String filename,
  }) async => _order(
    await _api.upload<Map<String, dynamic>>(
      ApiEndpoints.orderReceipt(orderId),
      field: 'file',
      bytes: bytes,
      filename: filename,
    ),
  );

  Future<PlacedOrder> cancel(
    String orderId, {
    required String reason,
    String note = '',
  }) async => _order(
    await _api.post<Map<String, dynamic>>(
      ApiEndpoints.orderCancel(orderId),
      data: {'reason': reason, 'note': note},
    ),
  );

  PlacedOrder _order(Map<String, dynamic> json) =>
      PlacedOrderModel.fromJson(json).toEntity();
}

final checkoutRemoteDataSourceProvider = Provider<CheckoutRemoteDataSource>(
  (ref) => CheckoutRemoteDataSource(ref.watch(apiClientProvider)),
);
