import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/selectable_chip.dart';
import '../../data/profile_repository_impl.dart';
import '../../domain/profile_entities.dart';
import '../providers/profile_providers.dart';

/// « Nous contacter » : sujet, n° de commande (facultatif), téléphone
/// (prérempli), message. Nom et email sont ceux du compte connecté.
class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key, this.email, this.initialPhone, this.onSent});

  /// Adresse de réponse affichée (compte connecté).
  final String? email;
  final String? initialPhone;
  final VoidCallback? onSent;

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  static const minMessageLength = 10;

  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  final _orderNumber = TextEditingController();
  late final _phone = TextEditingController(text: widget.initialPhone ?? '');
  SupportSubject _subject = SupportSubject.order;

  @override
  void dispose() {
    _message.dispose();
    _orderNumber.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final sent = await ref
        .read(profileFormControllerProvider(ProfileForm.contact).notifier)
        .submit(() async {
          await ref
              .read(profileRepositoryProvider)
              .contact(
                ContactRequest(
                  subject: _subject,
                  message: _message.text,
                  orderNumber: _orderNumber.text,
                  phone: _phone.text,
                ),
              );
          return true;
        });
    if (sent != true || !mounted) return;
    showAppSnackBar(context, 'Message envoyé. Nous vous répondrons par email.');
    widget.onSent?.call();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileFormControllerProvider(ProfileForm.contact));
    final failure = state.failure;
    final message = profileFormMessage(failure);
    final busy = state.isLoading;
    return Scaffold(
      appBar: AppBar(title: const Text('Nous contacter')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                widget.email == null
                    ? 'Notre équipe vous répond sous 48 h.'
                    : 'Notre équipe vous répond sous 48 h à ${widget.email}.',
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              if (message != null) ...[
                AppAlert(type: AppAlertType.error, message: message),
                const SizedBox(height: 16),
              ],
              Text(
                'Sujet',
                style: AppTypography.body2Medium.copyWith(
                  color: AppColors.inputLabel,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final subject in SupportSubject.values)
                    SelectableChip(
                      label: subject.label,
                      selected: _subject == subject,
                      enabled: !busy,
                      onTap: () => setState(() => _subject = subject),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _orderNumber,
                label: 'Numéro de commande',
                hint: 'CMD-2026-000123 (facultatif)',
                enabled: !busy,
                textInputAction: TextInputAction.next,
                errorText: profileFieldError(failure, 'order_number'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phone,
                label: 'Téléphone',
                hint: 'Pour être rappelé (facultatif)',
                enabled: !busy,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                errorText: profileFieldError(failure, 'phone'),
                validator: Validators.optionalPhone,
              ),
              const SizedBox(height: 16),
              AppTextField(
                key: const Key('contact-message'),
                controller: _message,
                label: 'Message',
                isRequired: true,
                hint: 'Décrivez votre demande',
                enabled: !busy,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
                errorText: profileFieldError(failure, 'message'),
                validator: (value) =>
                    Validators.required(value) ??
                    (value!.trim().length < minMessageLength
                        ? 'Au moins $minMessageLength caractères'
                        : null),
              ),
              const SizedBox(height: 32),
              AppButton(
                label: 'Envoyer',
                icon: Icons.send_outlined,
                isLoading: busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
