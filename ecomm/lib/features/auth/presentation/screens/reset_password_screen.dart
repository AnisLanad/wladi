import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/auth_repository_impl.dart';
import '../auth_error_messages.dart';
import '../providers/auth_form_controller.dart';
import '../widgets/auth_scaffold.dart';

/// Étape 3 : choix du nouveau mot de passe.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.code,
  });

  final String email;
  final String code;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authFormControllerProvider(AuthForm.resetPassword).notifier)
        .submit(
          () => ref
              .read(authRepositoryProvider)
              .resetPassword(
                email: widget.email,
                code: widget.code,
                password: _password.text,
              ),
        );
    if (ok && mounted) context.goNamed(AppRoutes.resetSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authFormControllerProvider(AuthForm.resetPassword));
    final failure = state.failure;

    return AuthScaffold(
      title: 'Nouveau mot de passe',
      subtitle: 'Choisissez un mot de passe d’au moins 8 caractères.',
      errorMessage: authFormMessage(failure),
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _password,
                label: 'Nouveau mot de passe',
                hint: '8 caractères minimum',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                enabled: !state.isLoading,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                errorText: authFieldError(failure, 'password'),
                validator: Validators.password,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _confirm,
                label: 'Confirmer le mot de passe',
                hint: 'Saisissez-le à nouveau',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                enabled: !state.isLoading,
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.confirmPassword(v, _password.text),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Enregistrer',
          isLoading: state.isLoading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
