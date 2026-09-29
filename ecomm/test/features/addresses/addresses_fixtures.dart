import 'package:ecomm/features/addresses/domain/address_entities.dart';
import 'package:ecomm/features/addresses/domain/shipping_entities.dart';

const alger = Wilaya(code: 16, name: 'Alger');
const oran = Wilaya(code: 31, name: 'Oran');
const adrar = Wilaya(code: 1, name: 'Adrar', isDelivered: false);

const babEzzouar = Commune(id: 1601, name: 'Bab Ezzouar');
const hydra = Commune(id: 1602, name: 'Hydra');

Address addr(
  String id, {
  bool isDefault = false,
  bool isDeliverable = true,
  Wilaya wilaya = alger,
  Commune commune = babEzzouar,
  String firstName = 'Amine',
  String lastName = 'Benali',
  String phone = '+213550123456',
  String street = '12 rue Didouche Mourad',
}) => Address(
  id: id,
  firstName: firstName,
  lastName: lastName,
  phone: phone,
  wilaya: wilaya,
  commune: commune,
  postcode: '16000',
  street: street,
  isDefault: isDefault,
  isDeliverable: isDeliverable,
);

Map<String, dynamic> wilayaJson({
  int code = 16,
  String name = 'Alger',
  bool isDelivered = true,
}) => {
  'code': code,
  'name': name,
  'name_ar': 'الجزائر',
  'is_delivered': isDelivered,
};

Map<String, dynamic> addressJson(
  String id, {
  bool isDefault = false,
  bool isDeliverable = true,
}) => {
  'id': id,
  'first_name': 'Amine',
  'last_name': 'Benali',
  'full_name': 'Amine Benali',
  'phone': '+213550123456',
  'country': 'DZ',
  'wilaya': wilayaJson(),
  'commune': {'id': 1601, 'name': 'Bab Ezzouar', 'name_ar': ''},
  'postcode': '16000',
  'street': '12 rue Didouche Mourad',
  'is_default': isDefault,
  'is_deliverable': isDeliverable,
};

Map<String, dynamic> optionJson(
  String mode, {
  String fee = '600.00',
  String baseFee = '600.00',
  bool isFree = false,
  String days = '2-4',
}) => {
  'mode': mode,
  'label': mode,
  'fee': fee,
  'base_fee': baseFee,
  'is_free': isFree,
  'delivery_days': days,
};

ShippingOption opt(
  DeliveryMode mode, {
  double fee = 600,
  bool isFree = false,
  String days = '2-4',
}) => ShippingOption(
  mode: mode,
  fee: isFree ? 0 : fee,
  baseFee: fee,
  isFree: isFree,
  deliveryDays: days,
);

ShippingQuote quoteOf({
  double homeFee = 600,
  double deskFee = 400,
  bool free = false,
  double? freeFrom,
}) => ShippingQuote(
  wilayaCode: 16,
  options: [
    opt(DeliveryMode.home, fee: homeFee, isFree: free),
    opt(DeliveryMode.stopdesk, fee: deskFee, isFree: free, days: '2-3'),
  ],
  freeDeliveryFrom: freeFrom,
);
