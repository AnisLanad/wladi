import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/checkout/data/checkout_repository_impl.dart';
import 'package:ecomm/features/checkout/domain/checkout_entities.dart';
import 'package:ecomm/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../checkout_fixtures.dart';

void main() {
  late MockCheckoutRepository repo;
  late ProviderContainer container;

  setUpAll(() => registerFallbackValue(request));

  setUp(() {
    repo = MockCheckoutRepository();
    container = ProviderContainer(
      overrides: [checkoutRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
  });

  CheckoutNotifier notifier() => container.read(checkoutProvider.notifier);
  CheckoutState state() => container.read(checkoutProvider);

  group('CheckoutNotifier', () {
    test('état initial vide', () {
      expect(state().paymentMethod, isNull);
      expect(state().couponCode, isNull);
    });

    test('selectPayment', () {
      notifier().selectPayment(PaymentMethod.bankTransfer);
      expect(state().paymentMethod, PaymentMethod.bankTransfer);
      notifier().selectPayment(PaymentMethod.cod);
      expect(state().paymentMethod, PaymentMethod.cod);
    });

    test('applyCoupon succès : code rogné conservé, aperçu renvoyé', () async {
      when(() => repo.preview(any())).thenAnswer((_) async => previewOf());
      final preview = await notifier().applyCoupon(request, '  PROMO ');
      expect(preview.summary.total, 2600);
      expect(state().couponCode, 'PROMO');
      final sent =
          verify(() => repo.preview(captureAny())).captured.single
              as CheckoutRequest;
      expect(sent.couponCode, 'PROMO');
    });

    test('applyCoupon échec : le code n\'est pas conservé', () async {
      when(() => repo.preview(any())).thenThrow(
        const BusinessFailure('Code invalide', code: 'INVALID_COUPON'),
      );
      await expectLater(
        notifier().applyCoupon(request, 'BAD'),
        throwsA(isA<BusinessFailure>()),
      );
      expect(state().couponCode, isNull);
    });

    test('applyCoupon échec ne supprime pas un code déjà appliqué', () async {
      when(() => repo.preview(any())).thenAnswer((_) async => previewOf());
      await notifier().applyCoupon(request, 'OK');
      when(() => repo.preview(any())).thenThrow(
        const BusinessFailure('Code invalide', code: 'INVALID_COUPON'),
      );
      await expectLater(
        notifier().applyCoupon(request, 'BAD'),
        throwsA(isA<Failure>()),
      );
      expect(state().couponCode, 'OK');
    });

    test('applyCoupon avec un code vide efface le code', () async {
      when(() => repo.preview(any())).thenAnswer((_) async => previewOf());
      await notifier().applyCoupon(request, 'OK');
      await notifier().applyCoupon(request, '   ');
      expect(state().couponCode, isNull);
    });

    test('clearCoupon', () async {
      when(() => repo.preview(any())).thenAnswer((_) async => previewOf());
      await notifier().applyCoupon(request, 'OK');
      notifier().clearCoupon();
      expect(state().couponCode, isNull);
    });

    test('placeOrder utilise paiement et coupon de l\'état', () async {
      when(() => repo.preview(any())).thenAnswer((_) async => previewOf());
      when(() => repo.placeOrder(any())).thenAnswer((_) async => placedOrder());
      notifier().selectPayment(PaymentMethod.bankTransfer);
      await notifier().applyCoupon(request, 'PROMO');
      final order = await notifier().placeOrder(request);
      expect(order.id, 'o1');
      final sent =
          verify(() => repo.placeOrder(captureAny())).captured.single
              as CheckoutRequest;
      expect(sent.paymentMethod, PaymentMethod.bankTransfer);
      expect(sent.couponCode, 'PROMO');
    });

    test('placeOrder : la requête explicite prime sur l\'état', () async {
      when(() => repo.placeOrder(any())).thenAnswer((_) async => placedOrder());
      notifier().selectPayment(PaymentMethod.bankTransfer);
      await notifier().placeOrder(
        request.copyWith(paymentMethod: PaymentMethod.cod, couponCode: 'X'),
      );
      final sent =
          verify(() => repo.placeOrder(captureAny())).captured.single
              as CheckoutRequest;
      expect(sent.paymentMethod, PaymentMethod.cod);
      expect(sent.couponCode, 'X');
    });

    test('placeOrder propage la Failure', () async {
      when(() => repo.placeOrder(any())).thenAnswer(
        (_) async =>
            throw const BusinessFailure('Panier', code: 'CART_NOT_ORDERABLE'),
      );
      await expectLater(
        notifier().placeOrder(request),
        throwsA(
          isA<BusinessFailure>().having(
            (f) => f.code,
            'code',
            'CART_NOT_ORDERABLE',
          ),
        ),
      );
    });

    test('reset', () async {
      when(() => repo.preview(any())).thenAnswer((_) async => previewOf());
      notifier().selectPayment(PaymentMethod.bankTransfer);
      await notifier().applyCoupon(request, 'PROMO');
      notifier().reset();
      expect(state().paymentMethod, isNull);
      expect(state().couponCode, isNull);
    });
  });

  group('providers de lecture', () {
    test('paymentOptionsProvider', () async {
      when(
        () => repo.paymentOptions(),
      ).thenAnswer((_) async => paymentOptions());
      final options = await container.read(paymentOptionsProvider.future);
      expect(options.methods.length, 2);
    });

    test('paymentOptionsProvider : erreur', () async {
      when(() => repo.paymentOptions()).thenThrow(const NetworkFailure());
      final sub = container.listen(paymentOptionsProvider, (_, _) {});
      await expectLater(
        container.read(paymentOptionsProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      sub.close();
    });

    test('checkoutPreviewProvider : une requête par valeur', () async {
      when(() => repo.preview(any())).thenAnswer((_) async => previewOf());
      final sub = container.listen(checkoutPreviewProvider(request), (_, _) {});
      final preview = await container.read(
        checkoutPreviewProvider(request).future,
      );
      expect(preview.summary.itemCount, 2);
      sub.close();
    });
  });

  group('OrderActions', () {
    test('cancel invalide placedOrderProvider', () async {
      var reads = 0;
      when(() => repo.order('o1')).thenAnswer((_) async {
        reads++;
        return placedOrder(status: reads == 1 ? 'received' : 'cancelled');
      });
      when(
        () => repo.cancel(
          'o1',
          reason: any(named: 'reason'),
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => placedOrder(status: 'cancelled'));

      final sub = container.listen(placedOrderProvider('o1'), (_, _) {});
      expect(
        (await container.read(placedOrderProvider('o1').future)).status,
        'received',
      );

      final cancelled = await container
          .read(orderActionsProvider)
          .cancel('o1', reason: 'changed_mind', note: 'x');
      expect(cancelled.isCancelled, isTrue);
      expect(
        (await container.read(placedOrderProvider('o1').future)).status,
        'cancelled',
      );
      expect(reads, 2);
      verify(
        () => repo.cancel('o1', reason: 'changed_mind', note: 'x'),
      ).called(1);
      sub.close();
    });

    test('submitReceipt invalide placedOrderProvider', () async {
      var reads = 0;
      when(() => repo.order('o1')).thenAnswer((_) async {
        reads++;
        return placedOrder(method: PaymentMethod.bankTransfer);
      });
      when(
        () => repo.submitReceipt(
          'o1',
          bytes: any(named: 'bytes'),
          filename: any(named: 'filename'),
        ),
      ).thenAnswer(
        (_) async => placedOrder(method: PaymentMethod.bankTransfer),
      );

      final sub = container.listen(placedOrderProvider('o1'), (_, _) {});
      await container.read(placedOrderProvider('o1').future);
      await container
          .read(orderActionsProvider)
          .submitReceipt('o1', bytes: [1], filename: 'a.png');
      await container.read(placedOrderProvider('o1').future);
      expect(reads, 2);
      sub.close();
    });

    test('un échec n\'invalide pas et propage la Failure', () async {
      var reads = 0;
      when(() => repo.order('o1')).thenAnswer((_) async {
        reads++;
        return placedOrder();
      });
      when(
        () => repo.cancel(
          any(),
          reason: any(named: 'reason'),
          note: any(named: 'note'),
        ),
      ).thenThrow(
        const BusinessFailure('Non annulable', code: 'ORDER_NOT_CANCELLABLE'),
      );
      final sub = container.listen(placedOrderProvider('o1'), (_, _) {});
      await container.read(placedOrderProvider('o1').future);
      await expectLater(
        container.read(orderActionsProvider).cancel('o1', reason: 'other'),
        throwsA(isA<BusinessFailure>()),
      );
      await container.read(placedOrderProvider('o1').future);
      expect(reads, 1);
      sub.close();
    });
  });
}
