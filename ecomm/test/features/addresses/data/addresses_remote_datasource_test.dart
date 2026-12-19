import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/core/network/api_endpoints.dart';
import 'package:ecomm/features/addresses/data/addresses_repository_impl.dart';
import 'package:ecomm/features/addresses/data/datasources/addresses_remote_datasource.dart';
import 'package:ecomm/features/addresses/domain/address_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../addresses_fixtures.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockRemote extends Mock implements AddressesRemoteDataSource {}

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
  late MockApiClient api;
  late AddressesRemoteDataSource ds;

  setUp(() {
    api = MockApiClient();
    ds = AddressesRemoteDataSource(api);
  });

  group('datasource', () {
    test('addresses : parse la liste', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.addresses),
      ).thenAnswer(
        (_) async => {
          'data': [addressJson('a', isDefault: true), addressJson('b')],
          'meta': {'total': 2},
        },
      );
      final list = await ds.addresses();
      expect(list.map((a) => a.id), ['a', 'b']);
      expect(list.first.isDefault, isTrue);
    });

    test('liste : data absent → vide', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.addresses),
      ).thenAnswer((_) async => <String, dynamic>{});
      expect(await ds.addresses(), isEmpty);
    });

    test('create : POST du brouillon', () async {
      when(
        () => api.post<Map<String, dynamic>>(
          ApiEndpoints.addresses,
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => addressJson('new'));
      final created = await ds.create(draft);
      expect(created.id, 'new');
      final sent =
          verify(
                () => api.post<Map<String, dynamic>>(
                  ApiEndpoints.addresses,
                  data: captureAny(named: 'data'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(sent['wilaya'], 16);
      expect(sent['commune'], 1601);
      expect(sent['phone'], '+213550123456');
    });

    test('update : PATCH sur l\'id', () async {
      when(
        () => api.patch<Map<String, dynamic>>(
          ApiEndpoints.address('a'),
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => addressJson('a'));
      expect((await ds.update('a', draft)).id, 'a');
    });

    test('delete et setDefault', () async {
      when(
        () => api.delete<void>(ApiEndpoints.address('a')),
      ).thenAnswer((_) async {});
      when(
        () => api.post<Map<String, dynamic>>(ApiEndpoints.addressDefault('a')),
      ).thenAnswer((_) async => addressJson('a', isDefault: true));
      await ds.delete('a');
      final address = await ds.setDefault('a');
      expect(address.isDefault, isTrue);
      verify(() => api.delete<void>(ApiEndpoints.address('a'))).called(1);
    });

    test('wilayas', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.geoWilayas),
      ).thenAnswer(
        (_) async => {
          'data': [
            wilayaJson(),
            wilayaJson(code: 1, name: 'Adrar', isDelivered: false),
          ],
        },
      );
      final wilayas = await ds.wilayas();
      expect(wilayas, hasLength(2));
      expect(wilayas.last.isDelivered, isFalse);
    });

    test('communes : passe la wilaya en query', () async {
      when(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.geoCommunes,
          query: {'wilaya': '16'},
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'id': 1601, 'name': 'Bab Ezzouar', 'wilaya': 16},
          ],
        },
      );
      expect((await ds.communes(16)).single.name, 'Bab Ezzouar');
    });

    test('quote : sous-total formaté à 2 décimales, omis si null', () async {
      when(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.shippingQuote,
          query: any(named: 'query'),
        ),
      ).thenAnswer(
        (_) async => {
          'wilaya': wilayaJson(),
          'options': [optionJson('home')],
        },
      );
      await ds.quote(16, subtotal: 4500);
      await ds.quote(16);
      final queries = verify(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.shippingQuote,
          query: captureAny(named: 'query'),
        ),
      ).captured;
      expect(queries[0], {'wilaya': '16', 'subtotal': '4500.00'});
      expect(queries[1], {'wilaya': '16'});
    });

    test('quote : 422 WILAYA_NOT_DELIVERED propagé', () async {
      when(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.shippingQuote,
          query: any(named: 'query'),
        ),
      ).thenThrow(
        const BusinessFailure('Non livrée', code: 'WILAYA_NOT_DELIVERED'),
      );
      expect(
        ds.quote(1),
        throwsA(
          isA<BusinessFailure>().having(
            (f) => f.code,
            'code',
            'WILAYA_NOT_DELIVERED',
          ),
        ),
      );
    });

    test('info', () async {
      when(
        () => api.get<Map<String, dynamic>>(ApiEndpoints.shippingInfo),
      ).thenAnswer(
        (_) async => {
          'home': optionJson('home'),
          'stopdesk': optionJson('stopdesk', fee: '400.00'),
          'free_delivery_from': '8000.00',
        },
      );
      final info = await ds.info();
      expect(info.freeDeliveryFrom, 8000);
      expect(info.stopdesk.fee, 400);
    });

    test('stopdesks : available lu dans meta', () async {
      when(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.shippingStopdesks,
          query: {'wilaya': '16'},
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'id': 1, 'name': 'Bureau A', 'address': 'x', 'commune': 'y'},
          ],
          'meta': {'available': true},
        },
      );
      final list = await ds.stopdesks(16);
      expect(list.available, isTrue);
      expect(list.items.single.name, 'Bureau A');
    });

    test('stopdesks : non connecté → indisponible', () async {
      when(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.shippingStopdesks,
          query: any(named: 'query'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [],
          'meta': {'available': false},
        },
      );
      final list = await ds.stopdesks(16);
      expect(list.available, isFalse);
      expect(list.items, isEmpty);
    });

    test('stopdesks : meta absent → indisponible', () async {
      when(
        () => api.get<Map<String, dynamic>>(
          ApiEndpoints.shippingStopdesks,
          query: any(named: 'query'),
        ),
      ).thenAnswer((_) async => {'data': []});
      expect((await ds.stopdesks(16)).available, isFalse);
    });
  });

  group('repositories', () {
    late MockRemote remote;
    setUp(() => remote = MockRemote());

    test('RemoteAddressesRepository délègue', () async {
      final repo = RemoteAddressesRepository(remote);
      final a = addr('a');
      when(() => remote.addresses()).thenAnswer((_) async => [a]);
      when(() => remote.create(draft)).thenAnswer((_) async => a);
      when(() => remote.update('a', draft)).thenAnswer((_) async => a);
      when(() => remote.delete('a')).thenAnswer((_) async {});
      when(() => remote.setDefault('a')).thenAnswer((_) async => a);
      expect(await repo.addresses(), [a]);
      expect(await repo.create(draft), a);
      expect(await repo.update('a', draft), a);
      await repo.delete('a');
      expect(await repo.setDefault('a'), a);
      verify(() => remote.delete('a')).called(1);
    });

    test('RemoteShippingRepository délègue', () async {
      final repo = RemoteShippingRepository(remote);
      final quote = quoteOf();
      when(() => remote.wilayas()).thenAnswer((_) async => [alger]);
      when(() => remote.communes(16)).thenAnswer((_) async => [babEzzouar]);
      when(
        () => remote.quote(16, subtotal: 100),
      ).thenAnswer((_) async => quote);
      expect(await repo.wilayas(), [alger]);
      expect(await repo.communes(16), [babEzzouar]);
      expect(await repo.quote(16, subtotal: 100), quote);
    });

    test('les erreurs (Failure) remontent telles quelles', () {
      final repo = RemoteAddressesRepository(remote);
      when(
        () => remote.addresses(),
      ).thenAnswer((_) async => throw const NetworkFailure());
      expect(repo.addresses(), throwsA(isA<NetworkFailure>()));
    });
  });
}
