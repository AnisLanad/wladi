import 'package:freezed_annotation/freezed_annotation.dart';

part 'shipping_entities.freezed.dart';

/// Mode de livraison Yalidine.
enum DeliveryMode {
  home('home'),
  stopdesk('stopdesk');

  const DeliveryMode(this.apiValue);

  final String apiValue;

  static DeliveryMode fromApi(String? value) =>
      value == 'stopdesk' ? DeliveryMode.stopdesk : DeliveryMode.home;
}

/// Tarif et délai d'un mode (carte radio de l'écran Figma 29).
@freezed
abstract class ShippingOption with _$ShippingOption {
  const factory ShippingOption({
    required DeliveryMode mode,
    required double fee,
    required double baseFee,
    @Default(false) bool isFree,

    /// « 2-4 » (jours ouvrés).
    required String deliveryDays,
  }) = _ShippingOption;

  const ShippingOption._();

  /// « 2–4 jours ouvrés ».
  String get daysLabel {
    final days = deliveryDays.replaceAll('-', '–');
    return days == '1' ? '1 jour ouvré' : '$days jours ouvrés';
  }
}

/// Devis pour une wilaya : les deux modes, livraison offerte éventuelle.
@freezed
abstract class ShippingQuote with _$ShippingQuote {
  const factory ShippingQuote({
    required int wilayaCode,
    required List<ShippingOption> options,
    double? freeDeliveryFrom,
    @Default('DZD') String currency,
  }) = _ShippingQuote;

  const ShippingQuote._();

  ShippingOption? option(DeliveryMode mode) =>
      options.where((o) => o.mode == mode).firstOrNull;
}

/// Tarifs nationaux (encart livraison du détail produit).
@freezed
abstract class ShippingInfo with _$ShippingInfo {
  const factory ShippingInfo({
    required ShippingOption home,
    required ShippingOption stopdesk,
    double? freeDeliveryFrom,
    @Default('Yalidine') String carrier,
  }) = _ShippingInfo;
}

/// Bureau Yalidine (retrait en stop-desk).
@freezed
abstract class Stopdesk with _$Stopdesk {
  const factory Stopdesk({
    required int id,
    required String name,
    @Default('') String address,
    @Default('') String commune,
  }) = _Stopdesk;
}

/// Liste des stop-desks ; [available] faux si Yalidine n'est pas connecté.
@freezed
abstract class StopdeskList with _$StopdeskList {
  const factory StopdeskList({
    required List<Stopdesk> items,
    @Default(false) bool available,
  }) = _StopdeskList;
}
