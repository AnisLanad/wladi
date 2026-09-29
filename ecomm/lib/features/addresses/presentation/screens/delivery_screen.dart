import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/radio_card.dart';
import '../../domain/address_entities.dart';
import '../../domain/shipping_entities.dart';
import '../providers/addresses_providers.dart';
import '../providers/delivery_selection_provider.dart';
import '../widgets/address_card.dart';
import '../widgets/search_select_sheet.dart';

/// Étape « Delivery & Payement » (Figma 29), partie livraison : adresse,
/// mode (domicile / stop-desk Yalidine) avec tarif et délai de la wilaya,
/// choix du bureau. La section « Payment methods » (Module 7, feature
/// `checkout`) est injectée par le routeur via [paymentSection].
class DeliveryScreen extends ConsumerWidget {
  const DeliveryScreen({
    super.key,
    this.subtotal,
    this.onContinue,
    this.paymentSection,
  });

  /// Sous-total des articles cochés (livraison offerte au-delà du seuil).
  final double? subtotal;
  final VoidCallback? onContinue;
  final Widget? paymentSection;

  static const trackingNote =
      'Livraison estimée basée sur la wilaya de destination. '
      'Suivi en temps réel via l’application Yalidine.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(addressesProvider);
    final selection = ref.watch(deliverySelectionProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Livraison & paiement'),
        leading: context.canPop()
            ? IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: context.pop,
              )
            : null,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: async.when(
        skipLoadingOnReload: true,
        loading: () => const Loader(),
        error: (error, _) => ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(addressesProvider),
        ),
        data: (addresses) {
          final address =
              addresses.where((a) => a.id == selection.addressId).firstOrNull ??
              ref.watch(defaultAddressProvider);
          if (address == null) {
            return EmptyState(
              icon: Icons.location_on_outlined,
              title: 'Aucune adresse de livraison',
              message: 'Ajoutez l’adresse à laquelle livrer votre commande.',
              actionLabel: 'Ajouter une adresse',
              onAction: () => context.pushReplacementNamed(
                AppRoutes.checkoutAddress,
                queryParameters: AppRoutes.query({
                  'subtotal': subtotal?.toStringAsFixed(2),
                }),
              ),
            );
          }
          return _DeliveryContent(
            address: address,
            subtotal: subtotal,
            onContinue: onContinue,
            paymentSection: paymentSection,
          );
        },
      ),
    );
  }
}

class _DeliveryContent extends ConsumerWidget {
  const _DeliveryContent({
    required this.address,
    required this.subtotal,
    required this.onContinue,
    this.paymentSection,
  });

  final Address address;
  final double? subtotal;
  final VoidCallback? onContinue;
  final Widget? paymentSection;

  Future<void> _changeAddress(BuildContext context, WidgetRef ref) async {
    final picked = await context.pushNamed<Address>(
      AppRoutes.addresses,
      queryParameters: {'select': '1', 'selected': address.id},
    );
    if (picked != null) {
      ref.read(deliverySelectionProvider.notifier).selectAddress(picked.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(deliverySelectionProvider);
    final notifier = ref.read(deliverySelectionProvider.notifier);
    final quoteAsync = ref.watch(
      shippingQuoteProvider((wilaya: address.wilaya.code, subtotal: subtotal)),
    );
    final isStopdesk = selection.mode == DeliveryMode.stopdesk;
    final stopdesks = isStopdesk
        ? ref.watch(stopdesksProvider(address.wilaya.code))
        : null;
    final stopdeskList = stopdesks?.valueOrNull;
    // Sans bureaux listés (Yalidine non connecté), le bureau est confirmé par
    // téléphone : le choix n'est pas bloquant.
    final needsStopdesk =
        isStopdesk &&
        (stopdeskList?.available ?? false) &&
        stopdeskList!.items.isNotEmpty &&
        selection.stopdeskId == null;
    final canContinue =
        quoteAsync.hasValue &&
        !needsStopdesk &&
        !(isStopdesk && (stopdesks?.isLoading ?? false));

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _SectionTitle('Adresse de livraison'),
              AddressCard(
                address: address,
                selected: true,
                onTap: () => _changeAddress(context, ref),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: AppButton.tertiary(
                  label: 'Changer d’adresse',
                  onPressed: () => _changeAddress(context, ref),
                ),
              ),
              const Divider(height: 24),
              _SectionTitle('Mode de livraison'),
              quoteAsync.when(
                loading: () =>
                    const Padding(padding: EdgeInsets.all(24), child: Loader()),
                error: (error, _) {
                  final failure = error is Failure ? error : null;
                  if (failure?.code == 'WILAYA_NOT_DELIVERED') {
                    return AppAlert.error(
                      title: 'Wilaya non livrée',
                      message:
                          'Nous ne livrons pas encore la wilaya '
                          '${address.wilaya.name}. Choisissez une autre adresse.',
                    );
                  }
                  return ErrorState.fromError(
                    error,
                    onRetry: () => ref.invalidate(shippingQuoteProvider),
                  );
                },
                data: (quote) => _ModeOptions(
                  quote: quote,
                  selected: selection.mode,
                  onSelect: notifier.selectMode,
                ),
              ),
              if (isStopdesk && quoteAsync.hasValue) ...[
                const SizedBox(height: 12),
                _StopdeskPicker(
                  wilaya: address.wilaya,
                  async: stopdesks!,
                  selectedId: selection.stopdeskId,
                  onSelected: notifier.selectStopdesk,
                ),
              ],
              const SizedBox(height: 12),
              const _InfoBox(DeliveryScreen.trackingNote),
              if (paymentSection != null) ...[
                const Divider(height: 24),
                paymentSection!,
              ],
            ],
          ),
        ),
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.bgSurface,
            border: Border(top: BorderSide(color: AppColors.borderPrimary)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: AppButton(
                label: 'Continuer',
                onPressed: canContinue
                    ? () {
                        notifier.selectAddress(address.id);
                        onContinue?.call();
                      }
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeOptions extends StatelessWidget {
  const _ModeOptions({
    required this.quote,
    required this.selected,
    required this.onSelect,
  });

  final ShippingQuote quote;
  final DeliveryMode selected;
  final ValueChanged<DeliveryMode> onSelect;

  String _badge(ShippingOption option) =>
      option.isFree ? 'Offerte' : Formatters.priceShort(option.fee);

  @override
  Widget build(BuildContext context) {
    final home = quote.option(DeliveryMode.home);
    final stopdesk = quote.option(DeliveryMode.stopdesk);
    final threshold = quote.freeDeliveryFrom;
    final anyPaid = quote.options.any((o) => !o.isFree);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (home != null)
          RadioCard(
            title: 'Livraison à domicile',
            subtitle: '${home.daysLabel} · Livraison Yalidine',
            badge: _badge(home),
            selected: selected == DeliveryMode.home,
            onTap: () => onSelect(DeliveryMode.home),
          ),
        if (stopdesk != null)
          RadioCard(
            title: 'Retrait en bureau Yalidine',
            subtitle: '${stopdesk.daysLabel} · Récupérez en stopdesk',
            badge: _badge(stopdesk),
            selected: selected == DeliveryMode.stopdesk,
            onTap: () => onSelect(DeliveryMode.stopdesk),
          ),
        if (threshold != null && anyPaid)
          Text(
            'Livraison offerte dès ${Formatters.priceShort(threshold)} d’achat.',
            style: AppTypography.body2.copyWith(color: AppColors.textSuccess),
          ),
      ],
    );
  }
}

class _StopdeskPicker extends StatelessWidget {
  const _StopdeskPicker({
    required this.wilaya,
    required this.async,
    required this.selectedId,
    required this.onSelected,
  });

  final Wilaya wilaya;
  final AsyncValue<StopdeskList> async;
  final int? selectedId;
  final ValueChanged<Stopdesk?> onSelected;

  @override
  Widget build(BuildContext context) => async.when(
    loading: () => const Loader(size: 24),
    // Liste indisponible : le bureau sera confirmé lors de l'appel.
    error: (_, _) => const _InfoBox(_confirmByPhone),
    data: (list) {
      if (!list.available || list.items.isEmpty) {
        return const _InfoBox(_confirmByPhone);
      }
      final selected = list.items.where((d) => d.id == selectedId).firstOrNull;
      return _StopdeskField(
        label: selected?.name ?? '',
        hint: 'Choisir un bureau à ${wilaya.name}',
        onTap: () async {
          final desk = await showSearchSelectSheet<Stopdesk>(
            context,
            title: 'Bureaux Yalidine — ${wilaya.name}',
            items: list.items,
            labelOf: (d) => d.name,
            subtitleOf: (d) =>
                [d.address, d.commune].where((s) => s.isNotEmpty).join(', '),
            selected: selected,
            searchHint: 'Rechercher un bureau',
          );
          if (desk != null) onSelected(desk);
        },
      );
    },
  );

  static const _confirmByPhone =
      'Le bureau Yalidine de retrait vous sera confirmé lors de l’appel '
      'de confirmation de la commande.';
}

/// Champ de sélection du bureau (libellé = bureau choisi).
class _StopdeskField extends StatefulWidget {
  const _StopdeskField({
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  State<_StopdeskField> createState() => _StopdeskFieldState();
}

class _StopdeskFieldState extends State<_StopdeskField> {
  late final _controller = TextEditingController(text: widget.label);

  @override
  void didUpdateWidget(covariant _StopdeskField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.label != _controller.text) _controller.text = widget.label;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: _controller,
    label: 'Bureau Yalidine',
    isRequired: true,
    hint: widget.hint,
    readOnly: true,
    suffix: const Icon(Icons.keyboard_arrow_down),
    onTap: widget.onTap,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: AppTypography.header3.copyWith(color: AppColors.textPrimary),
    ),
  );
}

/// Encart gris d'information (Figma 29).
class _InfoBox extends StatelessWidget {
  const _InfoBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      border: Border.all(color: AppColors.borderPrimary),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: AppTypography.body1.copyWith(color: AppColors.textSecondary),
      ),
    ),
  );
}
