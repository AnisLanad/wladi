import 'package:ecomm/features/addresses/data/models/address_models.dart';
import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../addresses_fixtures.dart';

void main() {
  test('WilayaModel : snake_case et défauts', () {
    final wilaya = WilayaModel.fromJson({
      'code': 5,
      'name': 'Batna',
    }).toEntity();
    expect(wilaya.code, 5);
    expect(wilaya.nameAr, '');
    expect(wilaya.isDelivered, isTrue);
    final excluded = WilayaModel.fromJson(wilayaJson(isDelivered: false));
    expect(excluded.toEntity().isDelivered, isFalse);
    expect(excluded.nameAr, 'الجزائر');
  });

  test('CommuneModel', () {
    final commune = CommuneModel.fromJson({
      'id': 1601,
      'name': 'Bab Ezzouar',
      'wilaya': 16,
    }).toEntity();
    expect(commune.id, 1601);
    expect(commune.name, 'Bab Ezzouar');
  });

  test('AddressModel : entité complète', () {
    final address = AddressModel.fromJson(
      addressJson('uuid-1', isDefault: true),
    ).toEntity();
    expect(address.id, 'uuid-1');
    expect(address.firstName, 'Amine');
    expect(address.phone, '+213550123456');
    expect(address.wilaya.code, 16);
    expect(address.commune.name, 'Bab Ezzouar');
    expect(address.isDefault, isTrue);
    expect(address.isDeliverable, isTrue);
  });

  test('AddressModel : is_deliverable false reporté sur la wilaya', () {
    final address = AddressModel.fromJson(
      addressJson('x', isDeliverable: false),
    ).toEntity();
    expect(address.isDeliverable, isFalse);
    expect(address.wilaya.isDelivered, isFalse);
  });

  test('AddressModel : is_default / is_deliverable absents → défauts', () {
    final json = addressJson('x')
      ..remove('is_default')
      ..remove('is_deliverable');
    final address = AddressModel.fromJson(json).toEntity();
    expect(address.isDefault, isFalse);
    expect(address.isDeliverable, isTrue);
  });

  test('ShippingOptionModel : montants en chaînes', () {
    final option = ShippingOptionModel.fromJson(
      optionJson('home', fee: '0.00', baseFee: '600.00', isFree: true),
    ).toEntity();
    expect(option.mode, DeliveryMode.home);
    expect(option.fee, 0);
    expect(option.baseFee, 600);
    expect(option.isFree, isTrue);
    expect(option.deliveryDays, '2-4');
  });

  test('ShippingOptionModel : montants numériques acceptés', () {
    final option = ShippingOptionModel.fromJson({
      'mode': 'stopdesk',
      'fee': 400,
      'base_fee': 400.5,
      'delivery_days': '3',
    }).toEntity();
    expect(option.mode, DeliveryMode.stopdesk);
    expect(option.fee, 400);
    expect(option.baseFee, 400.5);
  });

  test('ShippingQuoteModel : options et seuil', () {
    final quote = ShippingQuoteModel.fromJson({
      'wilaya': wilayaJson(),
      'options': [optionJson('home'), optionJson('stopdesk', fee: '400.00')],
      'free_delivery_from': '5000.00',
      'currency': 'DZD',
    }).toEntity();
    expect(quote.wilayaCode, 16);
    expect(quote.options, hasLength(2));
    expect(quote.freeDeliveryFrom, 5000);
    expect(quote.option(DeliveryMode.stopdesk)!.fee, 400);
  });

  test('ShippingQuoteModel : seuil nul et options absentes', () {
    final quote = ShippingQuoteModel.fromJson({
      'wilaya': wilayaJson(),
      'free_delivery_from': null,
    }).toEntity();
    expect(quote.freeDeliveryFrom, isNull);
    expect(quote.options, isEmpty);
    expect(quote.currency, 'DZD');
  });

  test('ShippingInfoModel', () {
    final info = ShippingInfoModel.fromJson({
      'home': optionJson('home'),
      'stopdesk': optionJson('stopdesk', fee: '400.00', days: '2-3'),
      'free_delivery_from': null,
      'currency': 'DZD',
      'carrier': 'Yalidine',
      'excluded_wilayas': [1],
    }).toEntity();
    expect(info.home.fee, 600);
    expect(info.stopdesk.deliveryDays, '2-3');
    expect(info.freeDeliveryFrom, isNull);
    expect(info.carrier, 'Yalidine');
  });

  test('StopdeskModel : champs facultatifs', () {
    final desk = StopdeskModel.fromJson({'id': 3, 'name': 'Bureau'}).toEntity();
    expect(desk.id, 3);
    expect(desk.address, '');
    expect(desk.commune, '');
  });
}
