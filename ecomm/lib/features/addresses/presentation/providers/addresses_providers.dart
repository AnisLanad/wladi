import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../../auth/domain/auth_status.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/addresses_repository_impl.dart';
import '../../domain/address_entities.dart';
import '../../domain/shipping_entities.dart';

/// Carnet d'adresses du compte (vide hors session).
///
/// Chaque écriture recharge la liste : le serveur décide de l'adresse par
/// défaut (première adresse, promotion après suppression...).
class AddressesNotifier extends AsyncNotifier<List<Address>> {
  @override
  Future<List<Address>> build() async {
    if (ref.watch(authStatusProvider) != AuthStatus.authenticated) {
      return const [];
    }
    return ref.watch(addressesRepositoryProvider).addresses();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(addressesRepositoryProvider).addresses(),
    );
  }

  Future<Address> create(AddressDraft draft) async {
    final address = await ref.read(addressesRepositoryProvider).create(draft);
    await _reload();
    return address;
  }

  Future<Address> save(String id, AddressDraft draft) async {
    final address = await ref
        .read(addressesRepositoryProvider)
        .update(id, draft);
    await _reload();
    return address;
  }

  Future<void> setDefault(String id) async {
    await ref.read(addressesRepositoryProvider).setDefault(id);
    await _reload();
  }

  /// Retrait optimiste ; la liste est restaurée si l'API échoue.
  Future<void> delete(String id) async {
    final previous = state.valueOrNull;
    if (previous != null) {
      state = AsyncData([
        for (final address in previous)
          if (address.id != id) address,
      ]);
    }
    try {
      await ref.read(addressesRepositoryProvider).delete(id);
    } catch (error) {
      if (previous != null) state = AsyncData(previous);
      throw mapToFailure(error);
    }
    await _reload();
  }

  Future<void> _reload() async {
    try {
      state = AsyncData(
        await ref.read(addressesRepositoryProvider).addresses(),
      );
    } catch (_) {
      // L'écriture a réussi : on garde la liste affichée plutôt qu'une erreur.
    }
  }
}

final addressesProvider =
    AsyncNotifierProvider<AddressesNotifier, List<Address>>(
      AddressesNotifier.new,
    );

/// Adresse par défaut (ou la première), `null` si le carnet est vide.
final defaultAddressProvider = Provider<Address?>((ref) {
  final addresses = ref.watch(addressesProvider).valueOrNull ?? const [];
  return addresses.where((a) => a.isDefault).firstOrNull ??
      addresses.firstOrNull;
});

/// Les 58 wilayas (référentiel stable, gardé en cache pour la session).
final wilayasProvider = FutureProvider<List<Wilaya>>(
  (ref) => ref.watch(shippingRepositoryProvider).wilayas(),
);

final communesProvider = FutureProvider.family<List<Commune>, int>(
  (ref, wilayaCode) =>
      ref.watch(shippingRepositoryProvider).communes(wilayaCode),
);

/// Devis des deux modes pour une wilaya et un sous-total.
final shippingQuoteProvider = FutureProvider.autoDispose
    .family<ShippingQuote, ({int wilaya, double? subtotal})>(
      (ref, params) => ref
          .watch(shippingRepositoryProvider)
          .quote(params.wilaya, subtotal: params.subtotal),
    );

final stopdesksProvider = FutureProvider.autoDispose.family<StopdeskList, int>(
  (ref, wilayaCode) =>
      ref.watch(shippingRepositoryProvider).stopdesks(wilayaCode),
);

/// État d'envoi d'un formulaire d'adresse : `data(null)` au repos,
/// `loading`, ou `error(Failure)` à afficher.
class AddressFormController extends AutoDisposeNotifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Crée ([id] nul) ou met à jour l'adresse ; retourne l'adresse enregistrée.
  Future<Address?> submit(AddressDraft draft, {String? id}) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    try {
      final notifier = ref.read(addressesProvider.notifier);
      final address = id == null
          ? await notifier.create(draft)
          : await notifier.save(id, draft);
      state = const AsyncData(null);
      return address;
    } catch (error, stack) {
      state = AsyncError(mapToFailure(error), stack);
      return null;
    }
  }

  void clearError() {
    if (state.hasError) state = const AsyncData(null);
  }
}

final addressFormControllerProvider =
    NotifierProvider.autoDispose<AddressFormController, AsyncValue<void>>(
      AddressFormController.new,
    );

extension AddressFormState on AsyncValue<void> {
  Failure? get failure => error is Failure ? error! as Failure : null;
}
