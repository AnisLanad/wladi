import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:ecomm/features/checkout/data/checkout_repository_impl.dart';
import 'package:ecomm/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:ecomm/features/checkout/domain/checkout_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../checkout_fixtures.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockRemote extends Mock implements CheckoutRemoteDataSource {}

void main() {
  late MockApiClient api;
  late CheckoutRemoteDataSource ds;

  setUp(() {
    api = MockApiClient();
    ds = CheckoutRemoteDataSource(api);
  });

  group('CheckoutRemoteDataSource', () {
    test('paymentOptions : GET /payment-methods', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.paymentMethods),
      ).thenAnswer((_) async => paymentJson());
      final options = await ds.paymentOptions();
      expect(options.enabled.length, 2);
    });

    test('preview : POST du CheckoutRequest.toJson', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.ordersPreview,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => previewJson());
      final preview = await ds.preview(
        request.copyWith(
          mode: DeliveryMode.stopdesk,
          stopdeskId: 5,
          stopdeskName: 'B',
          couponCode: 'X',
        ),
      );
      expect(preview.summary.total, 2600);
      final sent =
          verify(
                () => api.post<Map<String, dynamic>>(
                  ApiEndpoints.ordersPreview,
                  data: captureAny(named: 'data'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(sent['address_id'], 'addr-1');
      expect(sent['stopdesk'], {'id': '5', 'name': 'B'});
      expect(sent['coupon_code'], 'X');
    });

    test('placeOrder : POST /orders avec le moyen de paiement', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.orders,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => orderJson());
      final order = await ds.placeOrder(
        request.copyWith(paymentMethod: PaymentMethod.cod),
      );
      expect(order.number, 'CMD-2026-000001');
      final sent =
          verify(
                () => api.post<Map<String, dynamic>>(
                  ApiEndpoints.orders,
                  data: captureAny(named: 'data'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(sent['payment_method'], 'cod');
    });

    test('order : GET /orders/<id>', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.order('o1')),
      ).thenAnswer((_) async => orderJson());
      expect((await ds.order('o1')).id, 'o1');
    });

    test('submitReceipt : upload multipart sous le champ file', () async {
      when(
        () => api.upload<Map<String, dynamic>>(
          ApiEndpoints.orderReceipt('o1'),
          field: any(named: 'field'),
          bytes: any(named: 'bytes'),
          filename: any(named: 'filename'),
        ),
      ).thenAnswer((_) async => orderJson(method: 'bank_transfer'));
      await ds.submitReceipt('o1', bytes: [1, 2, 3], filename: 'r.png');
      verify(
        () => api.upload<Map<String, dynamic>>(
          ApiEndpoints.orderReceipt('o1'),
          field: 'file',
          bytes: [1, 2, 3],
          filename: 'r.png',
        ),
      ).called(1);
    });

    test('cancel : envoie reason et note', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.orderCancel('o1'),
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => orderJson(status: 'cancelled'));
      final order = await ds.cancel('o1', reason: 'other', note: 'Trop cher');
      expect(order.isCancelled, isTrue);
      final sent = verify(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.orderCancel('o1'),
          data: captureAny(named: 'data'),
        ),
      ).captured.single;
      expect(sent, {'reason': 'other', 'note': 'Trop cher'});
    });

    test('propage les Failure de l\'API', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.orders,
          data: any(named: 'data'),
        ),
      ).thenThrow(const BusinessFailure('Panier vide', code: 'EMPTY_CART'));
      expect(
        () => ds.placeOrder(request),
        throwsA(
          isA<BusinessFailure>().having((f) => f.code, 'code', 'EMPTY_CART'),
        ),
      );
    });
  });

  group('RemoteCheckoutRepository délègue à la datasource', () {
    late MockRemote remote;
    late RemoteCheckoutRepository repo;

    setUp(() {
      remote = MockRemote();
      repo = RemoteCheckoutRepository(remote);
      registerFallbackValue(request);
    });

    test('paymentOptions / preview / placeOrder / order', () async {
      when(
        () => remote.paymentOptions(),
      ).thenAnswer((_) async => paymentOptions());
      when(() => remote.preview(any())).thenAnswer((_) async => previewOf());
      when(
        () => remote.placeOrder(any()),
      ).thenAnswer((_) async => placedOrder());
      when(() => remote.order('o1')).thenAnswer((_) async => placedOrder());
      expect((await repo.paymentOptions()).methods.length, 2);
      expect((await repo.preview(request)).summary.total, 2600);
      expect((await repo.placeOrder(request)).id, 'o1');
      expect((await repo.order('o1')).id, 'o1');
      verify(() => remote.preview(request)).called(1);
    });

    test('submitReceipt / cancel', () async {
      when(
        () => remote.submitReceipt(
          any(),
          bytes: any(named: 'bytes'),
          filename: any(named: 'filename'),
        ),
      ).thenAnswer((_) async => placedOrder());
      when(
        () => remote.cancel(
          any(),
          reason: any(named: 'reason'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => placedOrder(status: 'cancelled'));
      await repo.submitReceipt('o1', bytes: [9], filename: 'a.pdf');
      final cancelled = await repo.cancel('o1', reason: 'changed_mind');
      expect(cancelled.isCancelled, isTrue);
      verify(
        () => remote.submitReceipt('o1', bytes: [9], filename: 'a.pdf'),
      ).called(1);
      verify(
        () => remote.cancel('o1', reason: 'changed_mind', note: ''),
      ).called(1);
    });
  });
}
