import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/profile_repository_impl.dart';
import '../providers/profile_providers.dart';

/// « Changer le mot de passe » : mot de passe actuel, nouveau, confirmation.
/// Les autres appareils connectés sont déconnectés par l'API.
///
/// Un compte créé avec Google n'a pas de mot de passe ([hasPassword] faux) :
/// l'écran en définit un, sans demander l'actuel.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({
    super.key,
    this.onChanged,
    this.hasPassword = true,
  });

  final bool hasPassword;

  /// Après le changement (retour à l'écran précédent).
  final VoidCallback? onChanged;

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final done = await ref
        .read(profileFormControllerProvider(ProfileForm.password).notifier)
        .submit(() async {
          await ref
              .read(profileRepositoryProvider)
              .changePassword(
                currentPassword: widget.hasPassword ? _current.text : '',
                newPassword: _password.text,
              );
          return true;
        });
    if (done != true || !mounted) return;
    showAppSnackBar(
      context,
      widget.hasPassword ? 'Mot de passe modifié.' : 'Mot de passe défini.',
    );
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(
      profileFormControllerProvider(ProfileForm.password),
    );
    final failure = state.failure;
    final message = profileFormMessage(failure);
    final busy = state.isLoading;
    final hasPassword = widget.hasPassword;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          hasPassword ? 'Changer le mot de passe' : 'Définir un mot de passe',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                hasPassword
                    ? 'Choisissez un mot de passe d’au moins 8 caractères. Vos '
                          'autres appareils seront déconnectés.'
                    : 'Votre compte utilise la connexion Google. Définissez un '
                          'mot de passe d’au moins 8 caractères pour vous '
                          'connecter aussi avec votre email.',
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              if (message != null) ...[
                AppAlert(type: AppAlertType.error, message: message),
                const SizedBox(height: 16),
              ],
              if (hasPassword) ...[
                AppTextField(
                  controller: _current,
                  label: 'Mot de passe actuel',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  enabled: !busy,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.password],
                  errorText: profileFieldError(failure, 'current_password'),
                  validator: Validators.required,
                ),
                const SizedBox(height: 16),
              ],
              AppTextField(
                controller: _password,
                label: hasPassword ? 'Nouveau mot de passe' : 'Mot de passe',
                hint: '8 caractères minimum',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                enabled: !busy,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                errorText: profileFieldError(failure, 'new_password'),
                validator: (value) =>
                    Validators.password(value) ??
                    (hasPassword && value == _current.text
                        ? 'Le nouveau mot de passe doit être différent'
                        : null),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _confirm,
                label: hasPassword
                    ? 'Confirmer le nouveau mot de passe'
                    : 'Confirmer le mot de passe',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                enabled: !busy,
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.confirmPassword(v, _password.text),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 32),
              AppButton(
                label: 'Enregistrer',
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
