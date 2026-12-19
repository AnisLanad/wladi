import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/profile_repository_impl.dart';
import '../providers/profile_providers.dart';

/// Confirmation de la suppression du compte (mot de passe requis, sauf pour
/// un compte créé avec Google qui n'en a pas : [hasPassword] faux).
/// Retourne `true` quand l'API a anonymisé le compte.
Future<bool?> showDeleteAccountDialog(
  BuildContext context, {
  bool hasPassword = true,
}) => showDialog<bool>(
  context: context,
  builder: (context) => DeleteAccountDialog(hasPassword: hasPassword),
);

class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key, this.hasPassword = true});

  final bool hasPassword;

  @override
  ConsumerState<DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final done = await ref
        .read(profileFormControllerProvider(ProfileForm.delete).notifier)
        .submit(() async {
          await ref
              .read(profileRepositoryProvider)
              .deleteAccount(
                password: widget.hasPassword ? _password.text : '',
              );
          return true;
        });
    if (done == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileFormControllerProvider(ProfileForm.delete));
    final failure = state.failure;
    final message = profileFormMessage(failure);
    final busy = state.isLoading;
    return AlertDialog(
      title: const Text('Supprimer mon compte ?'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Vos informations personnelles, adresses, favoris et panier '
                'seront définitivement effacés. L’historique de vos commandes '
                'est conservé de façon anonyme. Cette action est irréversible.',
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              if (message != null) ...[
                AppAlert(type: AppAlertType.error, message: message),
                const SizedBox(height: 12),
              ],
              if (widget.hasPassword)
                AppTextField(
                  key: const Key('delete-account-password'),
                  controller: _password,
                  label: 'Mot de passe',
                  obscureText: true,
                  enabled: !busy,
                  autofillHints: const [AutofillHints.password],
                  errorText: profileFieldError(failure, 'password'),
                  validator: Validators.required,
                  onSubmitted: (_) => _submit(),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        AppButton(
          key: const Key('delete-account-confirm'),
          label: 'Supprimer',
          size: AppButtonSize.small,
          expand: false,
          isLoading: busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}
