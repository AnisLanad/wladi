import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/auth_repository_impl.dart';
import '../auth_error_messages.dart';
import '../providers/auth_form_controller.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/otp_code_field.dart';
import '../widgets/resend_code_button.dart';

/// Étape 2 : saisie du code reçu (vérifié sans être consommé).
class ResetCodeScreen extends ConsumerStatefulWidget {
  const ResetCodeScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<ResetCodeScreen> createState() => _ResetCodeScreenState();
}

class _ResetCodeScreenState extends ConsumerState<ResetCodeScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (Validators.otp(_code.text) != null) return;
    final code = _code.text;
    final ok = await ref
        .read(authFormControllerProvider(AuthForm.resetCode).notifier)
        .submit(
          () => ref
              .read(authRepositoryProvider)
              .checkResetCode(email: widget.email, code: code),
        );
    if (!mounted) return;
    if (ok) {
      context.pushNamed(
        AppRoutes.resetPassword,
        queryParameters: {'email': widget.email, 'code': code},
      );
    } else {
      _code.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authFormControllerProvider(AuthForm.resetCode));

    return AuthScaffold(
      title: 'Saisissez le code',
      subtitle:
          'Si un compte existe pour ${widget.email}, un code à 6 '
          'chiffres vient de lui être envoyé.',
      errorMessage: authFormMessage(state.failure),
      children: [
        OtpCodeField(
          controller: _code,
          enabled: !state.isLoading,
          hasError: state.hasError,
          onChanged: (_) => ref
              .read(authFormControllerProvider(AuthForm.resetCode).notifier)
              .clearError(),
          onCompleted: (_) => _submit(),
        ),
        const SizedBox(height: 24),
        ListenableBuilder(
          listenable: _code,
          builder: (context, _) => AppButton(
            label: 'Continuer',
            isLoading: state.isLoading,
            onPressed: Validators.otp(_code.text) == null ? _submit : null,
          ),
        ),
        const SizedBox(height: 16),
        ResendCodeButton(
          email: widget.email,
          onResend: () => ref
              .read(authRepositoryProvider)
              .requestPasswordReset(widget.email),
        ),
      ],
    );
  }
}
