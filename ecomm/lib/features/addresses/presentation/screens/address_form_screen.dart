import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../domain/address_entities.dart';
import '../providers/addresses_providers.dart';
import '../widgets/search_select_sheet.dart';

/// Formulaire d'adresse (Figma 28 « Shipping address »).
///
/// [addressId] nul : création. [forCheckout] : étape 1 du parcours de
/// commande — bouton « Continuer », [onSaved] enchaîne sur la livraison.
class AddressFormScreen extends ConsumerWidget {
  const AddressFormScreen({
    super.key,
    this.addressId,
    this.forCheckout = false,
    this.onSaved,
  });

  final String? addressId;
  final bool forCheckout;
  final void Function(Address address)? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (addressId == null) {
      return _AddressForm(forCheckout: forCheckout, onSaved: onSaved);
    }
    final async = ref.watch(addressesProvider);
    return async.when(
      loading: () => const Scaffold(body: Loader()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(addressesProvider),
        ),
      ),
      data: (addresses) {
        final address = addresses.where((a) => a.id == addressId).firstOrNull;
        if (address == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const ErrorState(message: 'Cette adresse n’existe plus.'),
          );
        }
        return _AddressForm(
          initial: address,
          forCheckout: forCheckout,
          onSaved: onSaved,
        );
      },
    );
  }
}

/// Numéro saisi après « +213 » : 9 chiffres (le 0 initial est toléré).
String? validateDzPhone(String? value) {
  final missing = Validators.required(value);
  if (missing != null) return missing;
  final digits = value!.replaceAll(RegExp(r'[\s.-]'), '');
  return RegExp(r'^0?[2-7]\d{8}$').hasMatch(digits)
      ? null
      : 'Numéro invalide (ex. 550 12 34 56)';
}

String? validatePostcode(String? value) {
  final missing = Validators.required(value);
  if (missing != null) return missing;
  return RegExp(r'^\d{5}$').hasMatch(value!.trim())
      ? null
      : 'Le code postal comporte 5 chiffres';
}

/// « +213550123456 » → « 550123456 » (saisie après le préfixe).
String localPhone(String phone) {
  if (phone.startsWith('+213')) return phone.substring(4);
  if (phone.startsWith('0')) return phone.substring(1);
  return phone;
}

class _AddressForm extends ConsumerStatefulWidget {
  const _AddressForm({this.initial, this.forCheckout = false, this.onSaved});

  final Address? initial;
  final bool forCheckout;
  final void Function(Address address)? onSaved;

  @override
  ConsumerState<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends ConsumerState<_AddressForm> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(
    text: widget.initial?.firstName,
  );
  late final _lastName = TextEditingController(text: widget.initial?.lastName);
  late final _phone = TextEditingController(
    text: widget.initial == null ? null : localPhone(widget.initial!.phone),
  );
  late final _postcode = TextEditingController(text: widget.initial?.postcode);
  late final _street = TextEditingController(text: widget.initial?.street);
  late final _wilayaText = TextEditingController(
    text: widget.initial?.wilaya.label,
  );
  late final _communeText = TextEditingController(
    text: widget.initial?.commune.name,
  );
  // Pays verrouillé (livraison en Algérie uniquement).
  final _country = TextEditingController(text: 'Algérie');

  // Valeurs de formulaire en cours de saisie (non encore envoyées).
  late Wilaya? _wilaya = widget.initial?.wilaya;
  late Commune? _commune = widget.initial?.commune;
  late bool _isDefault = widget.initial?.isDefault ?? false;

  bool get _isEdit => widget.initial != null;

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _lastName,
      _phone,
      _postcode,
      _street,
      _wilayaText,
      _communeText,
      _country,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickWilaya() async {
    final List<Wilaya> wilayas;
    try {
      wilayas = await ref.read(wilayasProvider.future);
    } on Failure catch (failure) {
      if (mounted) showAppSnackBar(context, failure.message);
      return;
    }
    if (!mounted) return;
    // Les wilayas exclues de la livraison ne sont pas proposées.
    final choice = await showSearchSelectSheet<Wilaya>(
      context,
      title: 'Wilaya',
      items: wilayas.where((w) => w.isDelivered).toList(),
      labelOf: (w) => w.label,
      selected: _wilaya,
      searchHint: 'Rechercher une wilaya',
    );
    if (choice == null || choice.code == _wilaya?.code) return;
    setState(() {
      _wilaya = choice;
      _commune = null;
    });
    _wilayaText.text = choice.label;
    _communeText.clear();
  }

  Future<void> _pickCommune() async {
    final wilaya = _wilaya;
    if (wilaya == null) {
      showAppSnackBar(context, 'Choisissez d’abord une wilaya.');
      return;
    }
    final List<Commune> communes;
    try {
      communes = await ref.read(communesProvider(wilaya.code).future);
    } on Failure catch (failure) {
      if (mounted) showAppSnackBar(context, failure.message);
      return;
    }
    if (!mounted) return;
    final choice = await showSearchSelectSheet<Commune>(
      context,
      title: 'Commune — ${wilaya.name}',
      items: communes,
      labelOf: (c) => c.name,
      selected: _commune,
      searchHint: 'Rechercher une commune',
    );
    if (choice == null) return;
    setState(() => _commune = choice);
    _communeText.text = choice.name;
  }

  Future<void> _submit() async {
    final controller = ref.read(addressFormControllerProvider.notifier);
    controller.clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final draft = AddressDraft(
      firstName: _firstName.text,
      lastName: _lastName.text,
      phone: '+213${localPhone(_phone.text.replaceAll(RegExp(r'[\s.-]'), ''))}',
      wilayaCode: _wilaya!.code,
      communeId: _commune!.id,
      postcode: _postcode.text,
      street: _street.text,
      isDefault: _isDefault,
    );
    final saved = await controller.submit(draft, id: widget.initial?.id);
    if (saved == null || !mounted) return;
    if (widget.onSaved != null) {
      widget.onSaved!(saved);
    } else {
      showAppSnackBar(
        context,
        _isEdit ? 'Adresse mise à jour.' : 'Adresse enregistrée.',
      );
      // Écran ouvert par son URL (web) : rien à dépiler, retour à la liste.
      context.canPop() ? context.pop() : context.goNamed(AppRoutes.addresses);
    }
  }

  @override
  Widget build(BuildContext context) {
    final submitState = ref.watch(addressFormControllerProvider);
    final failure = submitState.failure;
    final fieldErrors = failure is ValidationFailure ? failure : null;
    final wilayaExcluded = _wilaya != null && !_wilaya!.isDelivered;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.forCheckout
              ? 'Adresse de livraison'
              : _isEdit
              ? 'Modifier l’adresse'
              : 'Nouvelle adresse',
        ),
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
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            if (failure != null && fieldErrors == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: AppAlert.error(message: failure.message),
              ),
            _Section(
              title: 'Pays / région',
              children: [
                AppTextField(
                  controller: _country,
                  label: 'Pays',
                  enabled: false,
                  suffix: const Icon(Icons.lock_outline, size: 18),
                ),
              ],
            ),
            _Section(
              title: 'Coordonnées',
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _firstName,
                        label: 'Prénom',
                        isRequired: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.givenName],
                        errorText: fieldErrors?.errorFor('first_name'),
                        validator: Validators.required,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _lastName,
                        label: 'Nom',
                        isRequired: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.familyName],
                        errorText: fieldErrors?.errorFor('last_name'),
                        validator: Validators.required,
                      ),
                    ),
                  ],
                ),
                AppTextField(
                  controller: _phone,
                  label: 'Téléphone',
                  isRequired: true,
                  prefixText: 'DZ +213 | ',
                  hint: '550 12 34 56',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d\s]')),
                    LengthLimitingTextInputFormatter(13),
                  ],
                  errorText: fieldErrors?.errorFor('phone'),
                  validator: validateDzPhone,
                ),
              ],
            ),
            _Section(
              title: 'Adresse',
              children: [
                AppTextField(
                  controller: _wilayaText,
                  label: 'Wilaya',
                  isRequired: true,
                  hint: 'Choisir une wilaya',
                  readOnly: true,
                  onTap: _pickWilaya,
                  suffix: const Icon(Icons.keyboard_arrow_down),
                  errorText:
                      fieldErrors?.errorFor('wilaya') ??
                      (wilayaExcluded
                          ? 'Cette wilaya n’est plus livrée : choisissez-en une autre.'
                          : null),
                  validator: (_) =>
                      _wilaya == null ? 'Choisissez une wilaya' : null,
                ),
                AppTextField(
                  controller: _postcode,
                  label: 'Code postal',
                  isRequired: true,
                  hint: '16000',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.postalCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(5),
                  ],
                  errorText: fieldErrors?.errorFor('postcode'),
                  validator: validatePostcode,
                ),
                AppTextField(
                  controller: _communeText,
                  label: 'Commune',
                  isRequired: true,
                  hint: _wilaya == null
                      ? 'Choisissez d’abord une wilaya'
                      : 'Choisir une commune',
                  readOnly: true,
                  onTap: _pickCommune,
                  suffix: const Icon(Icons.keyboard_arrow_down),
                  errorText: fieldErrors?.errorFor('commune'),
                  validator: (_) =>
                      _commune == null ? 'Choisissez une commune' : null,
                ),
                AppTextField(
                  controller: _street,
                  label: 'Rue',
                  isRequired: true,
                  hint: 'N°, rue, bâtiment, étage',
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.streetAddressLine1],
                  errorText: fieldErrors?.errorFor('street'),
                  validator: Validators.required,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Définir comme adresse par défaut',
                  style: AppTypography.body1.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                value: _isDefault,
                activeTrackColor: AppColors.bgMain,
                onChanged: (value) => setState(() => _isDefault = value),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.bgSurface,
          border: Border(top: BorderSide(color: AppColors.borderPrimary)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: AppButton(
              label: widget.forCheckout ? 'Continuer' : 'Enregistrer',
              isLoading: submitState.isLoading,
              onPressed: wilayaExcluded ? null : _submit,
            ),
          ),
        ),
      ),
    );
  }
}

/// Section du formulaire : titre + champs, séparée par un trait (Figma 28).
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: AppTypography.header3.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            for (final child in children) ...[
              const SizedBox(height: 12),
              child,
            ],
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Divider(height: 1),
      ),
    ],
  );
}
