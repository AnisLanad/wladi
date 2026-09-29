import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../domain/address_entities.dart';
import '../providers/addresses_providers.dart';
import '../widgets/address_card.dart';

/// « Mes adresses » (profil) ; en mode [selectMode] (parcours de commande),
/// toucher une adresse la renvoie à l'écran appelant (`context.pop(address)`).
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key, this.selectMode = false, this.selectedId});

  final bool selectMode;
  final String? selectedId;

  static const maxAddresses = 20;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Address address,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette adresse ?'),
        content: Text(address.oneLine),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _run(
      context,
      () => ref.read(addressesProvider.notifier).delete(address.id),
      'Adresse supprimée.',
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String success,
  ) async {
    try {
      await action();
      if (context.mounted) showAppSnackBar(context, success);
    } on Failure catch (failure) {
      if (context.mounted) showAppSnackBar(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(addressesProvider);
    final count = async.valueOrNull?.length ?? 0;
    final canAdd = count < maxAddresses;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(selectMode ? 'Choisir une adresse' : 'Mes adresses'),
        leading: context.canPop()
            ? IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: context.pop,
              )
            : null,
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(addressesProvider.notifier).refresh(),
        child: async.when(
          skipLoadingOnReload: true,
          loading: () => const Loader(),
          error: (error, _) => ListView(
            children: [
              ErrorState.fromError(
                error,
                onRetry: () => ref.invalidate(addressesProvider),
              ),
            ],
          ),
          data: (addresses) => addresses.isEmpty
              ? ListView(
                  children: [
                    EmptyState(
                      icon: Icons.location_on_outlined,
                      title: 'Aucune adresse enregistrée',
                      message:
                          'Ajoutez une adresse pour être livré plus rapidement.',
                      actionLabel: 'Ajouter une adresse',
                      onAction: () => context.pushNamed(AppRoutes.addressNew),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: addresses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final address = addresses[index];
                    void edit() => context.pushNamed(
                      AppRoutes.addressEdit,
                      pathParameters: {'id': address.id},
                    );
                    return AddressCard(
                      address: address,
                      selected: selectMode && address.id == selectedId,
                      onTap: selectMode
                          ? (address.isDeliverable
                                ? () => context.pop(address)
                                : () => showAppSnackBar(
                                    context,
                                    'Cette wilaya n’est plus livrée : modifiez l’adresse.',
                                  ))
                          : edit,
                      onEdit: selectMode ? null : edit,
                      onDelete: selectMode
                          ? null
                          : () => _delete(context, ref, address),
                      onSetDefault: selectMode
                          ? null
                          : () => _run(
                              context,
                              () => ref
                                  .read(addressesProvider.notifier)
                                  .setDefault(address.id),
                              'Adresse par défaut mise à jour.',
                            ),
                    );
                  },
                ),
        ),
      ),
      bottomNavigationBar: count == 0
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: AppButton.secondary(
                  label: canAdd
                      ? 'Ajouter une adresse'
                      : 'Limite de $maxAddresses adresses atteinte',
                  icon: Icons.add,
                  onPressed: canAdd
                      ? () => context.pushNamed(AppRoutes.addressNew)
                      : null,
                ),
              ),
            ),
    );
  }
}
