import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/address_entities.dart';
import '../domain/addresses_repository.dart';
import '../domain/shipping_entities.dart';
import 'datasources/addresses_remote_datasource.dart';

class RemoteAddressesRepository implements AddressesRepository {
  RemoteAddressesRepository(this._remote);

  final AddressesRemoteDataSource _remote;

  @override
  Future<List<Address>> addresses() => _remote.addresses();

  @override
  Future<Address> create(AddressDraft draft) => _remote.create(draft);

  @override
  Future<Address> update(String id, AddressDraft draft) =>
      _remote.update(id, draft);

  @override
  Future<void> delete(String id) => _remote.delete(id);

  @override
  Future<Address> setDefault(String id) => _remote.setDefault(id);
}

class RemoteShippingRepository implements ShippingRepository {
  RemoteShippingRepository(this._remote);

  final AddressesRemoteDataSource _remote;

  @override
  Future<List<Wilaya>> wilayas() => _remote.wilayas();

  @override
  Future<List<Commune>> communes(int wilayaCode) =>
      _remote.communes(wilayaCode);

  @override
  Future<ShippingQuote> quote(int wilayaCode, {double? subtotal}) =>
      _remote.quote(wilayaCode, subtotal: subtotal);

  @override
  Future<ShippingInfo> info() => _remote.info();

  @override
  Future<StopdeskList> stopdesks(int wilayaCode) =>
      _remote.stopdesks(wilayaCode);
}

final addressesRepositoryProvider = Provider<AddressesRepository>(
  (ref) =>
      RemoteAddressesRepository(ref.watch(addressesRemoteDataSourceProvider)),
);

final shippingRepositoryProvider = Provider<ShippingRepository>(
  (ref) =>
      RemoteShippingRepository(ref.watch(addressesRemoteDataSourceProvider)),
);

/// Tarifs nationaux, partagés avec l'encart livraison du détail produit.
final shippingInfoProvider = FutureProvider<ShippingInfo>(
  (ref) => ref.watch(shippingRepositoryProvider).info(),
);
