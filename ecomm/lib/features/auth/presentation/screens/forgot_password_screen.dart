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

/// Étape 1 : saisie de l'email qui recevra le code de réinitialisation.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim().toLowerCase();
    final ok = await ref
        .read(authFormControllerProvider(AuthForm.forgot).notifier)
        .submit(
          () => ref.read(authRepositoryProvider).requestPasswordReset(email),
        );
    if (ok && mounted) {
      context.pushNamed(
        AppRoutes.resetCode,
        queryParameters: AppRoutes.query({'email': email}),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authFormControllerProvider(AuthForm.forgot));

    return AuthScaffold(
      title: 'Mot de passe oublié',
      subtitle:
          'Indiquez l’email de votre compte : nous vous enverrons un '
          'code pour choisir un nouveau mot de passe.',
      errorMessage: authFormMessage(state.failure),
      children: [
        Form(
          key: _formKey,
          child: AppTextField(
            controller: _email,
            label: 'Adresse email',
            hint: 'votre@email.com',
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            enabled: !state.isLoading,
            errorText: authFieldError(state.failure, 'email'),
            validator: Validators.email,
            onSubmitted: (_) => _submit(),
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Envoyer le code',
          isLoading: state.isLoading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
