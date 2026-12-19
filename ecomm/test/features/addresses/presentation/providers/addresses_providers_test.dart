import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/addresses/data/addresses_repository_impl.dart';
import 'package:ecomm/features/addresses/domain/address_entities.dart';
import 'package:ecomm/features/addresses/domain/addresses_repository.dart';
import 'package:ecomm/features/addresses/presentation/providers/addresses_providers.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../addresses_fixtures.dart';

class MockAddressesRepository extends Mock implements AddressesRepository {}

class MockShippingRepository extends Mock implements ShippingRepository {}

const draft = AddressDraft(
  firstName: 'Amine',
  lastName: 'Benali',
  phone: '+213550123456',
  wilayaCode: 16,
  communeId: 1601,
  postcode: '16000',
  street: 'Rue',
);

void main() {
  late MockAddressesRepository repo;

  ProviderContainer build(AuthStatus status) {
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWithValue(status),
        addressesRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    repo = MockAddressesRepository();
    registerFallbackValue(draft);
  });

  group('AddressesNotifier.build', () {
    test('hors session : liste vide sans appel réseau', () async {
      final c = build(AuthStatus.unauthenticated);
      expect(await c.read(addressesProvider.future), isEmpty);
      verifyZeroInteractions(repo);
    });

    test('statut inconnu : liste vide sans appel', () async {
      final c = build(AuthStatus.unknown);
      expect(await c.read(addressesProvider.future), isEmpty);
      verifyZeroInteractions(repo);
    });

    test('connecté : charge le carnet', () async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a', isDefault: true), addr('b')]);
      final c = build(AuthStatus.authenticated);
      expect((await c.read(addressesProvider.future)).map((a) => a.id), [
        'a',
        'b',
      ]);
    });

    test('erreur API : état AsyncError avec la Failure', () async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => throw const NetworkFailure());
      final c = build(AuthStatus.authenticated);
      await expectLater(
        c.read(addressesProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      expect(c.read(addressesProvider).hasError, isTrue);
    });
  });

  group('écritures', () {
    late ProviderContainer c;

    setUp(() async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a', isDefault: true)]);
      c = build(AuthStatus.authenticated);
      await c.read(addressesProvider.future);
    });

    test('create recharge la liste', () async {
      when(() => repo.create(any())).thenAnswer((_) async => addr('b'));
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a', isDefault: true), addr('b')]);
      final created = await c.read(addressesProvider.notifier).create(draft);
      expect(created.id, 'b');
      expect(c.read(addressesProvider).value, hasLength(2));
    });

    test('save recharge la liste', () async {
      when(() => repo.update('a', any())).thenAnswer((_) async => addr('a'));
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a', street: 'Nouvelle rue')]);
      await c.read(addressesProvider.notifier).save('a', draft);
      expect(c.read(addressesProvider).value!.single.street, 'Nouvelle rue');
    });

    test('setDefault recharge (le serveur décide du défaut)', () async {
      when(() => repo.setDefault('b')).thenAnswer((_) async => addr('b'));
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('b', isDefault: true), addr('a')]);
      await c.read(addressesProvider.notifier).setDefault('b');
      expect(c.read(addressesProvider).value!.first.id, 'b');
      expect(c.read(addressesProvider).value!.first.isDefault, isTrue);
    });

    test('create : l\'échec est propagé, la liste reste intacte', () async {
      when(() => repo.create(any())).thenAnswer(
        (_) async => throw const BusinessFailure(
          'Limite',
          code: 'ADDRESS_LIMIT_REACHED',
        ),
      );
      await expectLater(
        c.read(addressesProvider.notifier).create(draft),
        throwsA(isA<BusinessFailure>()),
      );
      expect(c.read(addressesProvider).value, hasLength(1));
    });

    test(
      'la liste reste affichée si le rechargement échoue après succès',
      () async {
        when(() => repo.create(any())).thenAnswer((_) async => addr('b'));
        when(
          () => repo.addresses(),
        ).thenAnswer((_) async => throw const NetworkFailure());
        await c.read(addressesProvider.notifier).create(draft);
        expect(c.read(addressesProvider).hasError, isFalse);
        expect(c.read(addressesProvider).value, hasLength(1));
      },
    );

    test('refresh recharge', () async {
      when(() => repo.addresses()).thenAnswer((_) async => [addr('z')]);
      await c.read(addressesProvider.notifier).refresh();
      expect(c.read(addressesProvider).value!.single.id, 'z');
    });
  });

  group('delete optimiste', () {
    test('retire l\'adresse immédiatement puis recharge', () async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a', isDefault: true), addr('b')]);
      final c = build(AuthStatus.authenticated);
      await c.read(addressesProvider.future);

      final states = <List<String>>[];
      c.listen<AsyncValue<List<Address>>>(
        addressesProvider,
        (_, next) =>
            states.add([for (final a in next.value ?? const <Address>[]) a.id]),
      );
      when(() => repo.delete('a')).thenAnswer((_) async {});
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('b', isDefault: true)]);

      await c.read(addressesProvider.notifier).delete('a');
      expect(states.first, ['b']); // retrait optimiste
      final finalList = c.read(addressesProvider).value!;
      expect(finalList.single.id, 'b');
      expect(finalList.single.isDefault, isTrue); // promue par le serveur
    });

    test('rollback + Failure si l\'API échoue', () async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a', isDefault: true), addr('b')]);
      final c = build(AuthStatus.authenticated);
      await c.read(addressesProvider.future);
      when(
        () => repo.delete('b'),
      ).thenAnswer((_) async => throw const ServerFailure());

      await expectLater(
        c.read(addressesProvider.notifier).delete('b'),
        throwsA(isA<ServerFailure>()),
      );
      expect(c.read(addressesProvider).value!.map((a) => a.id), ['a', 'b']);
    });

    test('une erreur brute est mappée en Failure', () async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a', isDefault: true)]);
      final c = build(AuthStatus.authenticated);
      await c.read(addressesProvider.future);
      when(
        () => repo.delete('a'),
      ).thenAnswer((_) async => throw StateError('boom'));
      await expectLater(
        c.read(addressesProvider.notifier).delete('a'),
        throwsA(isA<UnknownFailure>()),
      );
      expect(c.read(addressesProvider).value, hasLength(1));
    });
  });

  group('defaultAddressProvider', () {
    test('adresse marquée par défaut', () async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a'), addr('b', isDefault: true)]);
      final c = build(AuthStatus.authenticated);
      await c.read(addressesProvider.future);
      expect(c.read(defaultAddressProvider)!.id, 'b');
    });

    test('à défaut, la première', () async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => [addr('a'), addr('b')]);
      final c = build(AuthStatus.authenticated);
      await c.read(addressesProvider.future);
      expect(c.read(defaultAddressProvider)!.id, 'a');
    });

    test('carnet vide ou en chargement : null', () async {
      final c = build(AuthStatus.unauthenticated);
      expect(c.read(defaultAddressProvider), isNull);
      await c.read(addressesProvider.future);
      expect(c.read(defaultAddressProvider), isNull);
    });
  });

  group('AddressFormController', () {
    late ProviderContainer c;

    setUp(() async {
      when(() => repo.addresses()).thenAnswer((_) async => []);
      c = build(AuthStatus.authenticated);
      await c.read(addressesProvider.future);
    });

    test('état initial au repos', () {
      expect(c.read(addressFormControllerProvider).isLoading, isFalse);
      expect(c.read(addressFormControllerProvider).hasError, isFalse);
    });

    test('création : retourne l\'adresse et repasse au repos', () async {
      when(() => repo.create(any())).thenAnswer((_) async => addr('n'));
      final saved = await c
          .read(addressFormControllerProvider.notifier)
          .submit(draft);
      expect(saved!.id, 'n');
      expect(c.read(addressFormControllerProvider).hasError, isFalse);
      verify(() => repo.create(any())).called(1);
    });

    test('modification : appelle update avec l\'id', () async {
      when(() => repo.update('n', any())).thenAnswer((_) async => addr('n'));
      final saved = await c
          .read(addressFormControllerProvider.notifier)
          .submit(draft, id: 'n');
      expect(saved!.id, 'n');
      verify(() => repo.update('n', any())).called(1);
      verifyNever(() => repo.create(any()));
    });

    test('échec de validation : null + ValidationFailure exposée', () async {
      when(() => repo.create(any())).thenAnswer(
        (_) async => throw const ValidationFailure(
          'Invalide',
          fieldErrors: {
            'phone': ['Numéro invalide'],
          },
        ),
      );
      final controller = c.read(addressFormControllerProvider.notifier);
      expect(await controller.submit(draft), isNull);
      final state = c.read(addressFormControllerProvider);
      expect(state.hasError, isTrue);
      expect(
        (state.failure as ValidationFailure).errorFor('phone'),
        'Numéro invalide',
      );
    });

    test('clearError remet au repos', () async {
      when(
        () => repo.create(any()),
      ).thenAnswer((_) async => throw const NetworkFailure());
      final controller = c.read(addressFormControllerProvider.notifier);
      await controller.submit(draft);
      expect(c.read(addressFormControllerProvider).hasError, isTrue);
      controller.clearError();
      expect(c.read(addressFormControllerProvider).hasError, isFalse);
    });

    test('un envoi déjà en cours est ignoré', () async {
      var calls = 0;
      when(() => repo.create(any())).thenAnswer((_) async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return addr('n');
      });
      final controller = c.read(addressFormControllerProvider.notifier);
      final first = controller.submit(draft);
      final second = await controller.submit(draft);
      expect(second, isNull);
      await first;
      expect(calls, 1);
    });
  });

  group('providers de référentiel', () {
    late MockShippingRepository shipping;
    late ProviderContainer c;

    setUp(() {
      shipping = MockShippingRepository();
      c = ProviderContainer(
        overrides: [shippingRepositoryProvider.overrideWithValue(shipping)],
      );
      addTearDown(c.dispose);
    });

    test('wilayasProvider / communesProvider', () async {
      when(() => shipping.wilayas()).thenAnswer((_) async => [alger, adrar]);
      when(() => shipping.communes(16)).thenAnswer((_) async => [babEzzouar]);
      expect(await c.read(wilayasProvider.future), [alger, adrar]);
      expect(await c.read(communesProvider(16).future), [babEzzouar]);
    });

    test('shippingQuoteProvider transmet wilaya et sous-total', () async {
      when(
        () => shipping.quote(16, subtotal: 4000),
      ).thenAnswer((_) async => quoteOf());
      final quote = await c.read(
        shippingQuoteProvider((wilaya: 16, subtotal: 4000)).future,
      );
      expect(quote.wilayaCode, 16);
      verify(() => shipping.quote(16, subtotal: 4000)).called(1);
    });

    test('shippingQuoteProvider : WILAYA_NOT_DELIVERED remonte', () async {
      when(() => shipping.quote(1, subtotal: null)).thenAnswer(
        (_) async =>
            throw const BusinessFailure('x', code: 'WILAYA_NOT_DELIVERED'),
      );
      await expectLater(
        c.read(shippingQuoteProvider((wilaya: 1, subtotal: null)).future),
        throwsA(isA<BusinessFailure>()),
      );
    });
  });
}
