import 'address_entities.dart';
import 'shipping_entities.dart';

/// Carnet d'adresses du compte connecté. Toutes les méthodes lèvent une `Failure`.
abstract interface class AddressesRepository {
  /// Adresse par défaut en premier.
  Future<List<Address>> addresses();

  Future<Address> create(AddressDraft draft);

  Future<Address> update(String id, AddressDraft draft);

  Future<void> delete(String id);

  Future<Address> setDefault(String id);
}

/// Référentiel géographique et tarifs de livraison (routes publiques).
abstract interface class ShippingRepository {
  /// Les 58 wilayas (avec `isDelivered`).
  Future<List<Wilaya>> wilayas();

  Future<List<Commune>> communes(int wilayaCode);

  /// 422 `WILAYA_NOT_DELIVERED` → `BusinessFailure`.
  Future<ShippingQuote> quote(int wilayaCode, {double? subtotal});

  Future<ShippingInfo> info();

  Future<StopdeskList> stopdesks(int wilayaCode);
}
