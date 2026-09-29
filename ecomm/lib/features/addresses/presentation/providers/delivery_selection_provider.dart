import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/shipping_entities.dart';

part 'delivery_selection_provider.freezed.dart';

/// Choix de livraison du parcours de commande (écrans 28 → 29), repris par
/// le récapitulatif et `POST /api/orders` au Module 7.
@freezed
abstract class DeliverySelection with _$DeliverySelection {
  const factory DeliverySelection({
    String? addressId,
    @Default(DeliveryMode.home) DeliveryMode mode,
    int? stopdeskId,
    String? stopdeskName,
  }) = _DeliverySelection;
}

class DeliverySelectionNotifier extends Notifier<DeliverySelection> {
  @override
  DeliverySelection build() => const DeliverySelection();

  void selectAddress(String addressId) {
    if (state.addressId == addressId) return;
    // Nouvelle adresse = nouvelle wilaya : le bureau choisi ne vaut plus.
    state = state.copyWith(
      addressId: addressId,
      stopdeskId: null,
      stopdeskName: null,
    );
  }

  void selectMode(DeliveryMode mode) => state = state.copyWith(mode: mode);

  void selectStopdesk(Stopdesk? desk) =>
      state = state.copyWith(stopdeskId: desk?.id, stopdeskName: desk?.name);

  void reset() => state = const DeliverySelection();
}

final deliverySelectionProvider =
    NotifierProvider<DeliverySelectionNotifier, DeliverySelection>(
      DeliverySelectionNotifier.new,
    );
