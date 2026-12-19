import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/auth_repository_impl.dart';
import '../auth_error_messages.dart';
import '../providers/auth_form_controller.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/otp_code_field.dart';
import '../widgets/resend_code_button.dart';

/// Saisie du code envoyé par email après l'inscription (ou à la connexion
/// d'un compte non vérifié). Un code valide ouvre la session ; le routeur
/// rejoint alors `from`.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (Validators.otp(_code.text) != null) return;
    final ok = await ref
        .read(authFormControllerProvider(AuthForm.verify).notifier)
        .submit(
          () => ref
              .read(authProvider.notifier)
              .verifyEmail(email: widget.email, code: _code.text),
        );
    if (!ok) _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authFormControllerProvider(AuthForm.verify));

    return AuthScaffold(
      step: 2,
      title: 'Vérifiez votre email',
      subtitle: 'Saisissez le code à 6 chiffres envoyé à ${widget.email}.',
      errorMessage: authFormMessage(state.failure),
      children: [
        OtpCodeField(
          controller: _code,
          enabled: !state.isLoading,
          hasError: state.hasError,
          onChanged: (_) => ref
              .read(authFormControllerProvider(AuthForm.verify).notifier)
              .clearError(),
          onCompleted: (_) => _submit(),
        ),
        const SizedBox(height: 24),
        ListenableBuilder(
          listenable: _code,
          builder: (context, _) => AppButton(
            label: 'Vérifier',
            isLoading: state.isLoading,
            onPressed: Validators.otp(_code.text) == null ? _submit : null,
          ),
        ),
        const SizedBox(height: 16),
        ResendCodeButton(
          email: widget.email,
          onResend: () => ref
              .read(authRepositoryProvider)
              .resendVerificationCode(widget.email),
        ),
      ],
    );
  }
}
