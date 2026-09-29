import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/address_entities.dart';
import '../../domain/shipping_entities.dart';
import '../models/address_models.dart';

/// Appels HTTP des adresses et de la livraison (lèvent une `Failure`).
class AddressesRemoteDataSource {
  AddressesRemoteDataSource(this._api);

  final ApiClient _api;

  // --- Carnet d'adresses (session requise) ---------------------------------

  Future<List<Address>> addresses() async => _list(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.addresses),
    (json) => AddressModel.fromJson(json).toEntity(),
  );

  Future<Address> create(AddressDraft draft) async => _address(
    await _api.post<Map<String, dynamic>>(
      ApiEndpoints.addresses,
      data: draft.toJson(),
    ),
  );

  Future<Address> update(String id, AddressDraft draft) async => _address(
    await _api.patch<Map<String, dynamic>>(
      ApiEndpoints.address(id),
      data: draft.toJson(),
    ),
  );

  Future<void> delete(String id) => _api.delete<void>(ApiEndpoints.address(id));

  Future<Address> setDefault(String id) async => _address(
    await _api.post<Map<String, dynamic>>(ApiEndpoints.addressDefault(id)),
  );

  // --- Référentiel et tarifs (publics) --------------------------------------

  Future<List<Wilaya>> wilayas() async => _list(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.geoWilayas),
    (json) => WilayaModel.fromJson(json).toEntity(),
  );

  Future<List<Commune>> communes(int wilayaCode) async => _list(
    await _api.get<Map<String, dynamic>>(
      ApiEndpoints.geoCommunes,
      query: {'wilaya': '$wilayaCode'},
    ),
    (json) => CommuneModel.fromJson(json).toEntity(),
  );

  Future<ShippingQuote> quote(int wilayaCode, {double? subtotal}) async =>
      ShippingQuoteModel.fromJson(
        await _api.get<Map<String, dynamic>>(
          ApiEndpoints.shippingQuote,
          query: {
            'wilaya': '$wilayaCode',
            if (subtotal != null) 'subtotal': subtotal.toStringAsFixed(2),
          },
        ),
      ).toEntity();

  Future<ShippingInfo> info() async => ShippingInfoModel.fromJson(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.shippingInfo),
  ).toEntity();

  Future<StopdeskList> stopdesks(int wilayaCode) async {
    final json = await _api.get<Map<String, dynamic>>(
      ApiEndpoints.shippingStopdesks,
      query: {'wilaya': '$wilayaCode'},
    );
    final meta = json['meta'] is Map ? json['meta'] as Map : const {};
    return StopdeskList(
      items: _list(json, (e) => StopdeskModel.fromJson(e).toEntity()),
      available: meta['available'] == true,
    );
  }

  Address _address(Map<String, dynamic> json) =>
      AddressModel.fromJson(json).toEntity();

  List<T> _list<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) parse,
  ) {
    final raw = json['data'];
    return raw is List
        ? raw.whereType<Map<String, dynamic>>().map(parse).toList()
        : <T>[];
  }
}

final addressesRemoteDataSourceProvider = Provider<AddressesRemoteDataSource>(
  (ref) => AddressesRemoteDataSource(ref.watch(apiClientProvider)),
);
