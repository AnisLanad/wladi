import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/auth_form_controller.dart';
import '../providers/resend_countdown.dart';

/// « Renvoyer le code » avec compte à rebours (anti-spam aligné sur le
/// délai serveur). Le résultat est signalé par un SnackBar.
class ResendCodeButton extends ConsumerWidget {
  const ResendCodeButton({
    super.key,
    required this.email,
    required this.onResend,
  });

  final String email;
  final Future<void> Function() onResend;

  Future<void> _resend(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(
      authFormControllerProvider(AuthForm.resend).notifier,
    );
    final ok = await controller.submit(onResend);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      ref.read(resendCountdownProvider(email).notifier).restart();
      messenger.showSnackBar(
        const SnackBar(content: Text('Un nouveau code vous a été envoyé.')),
      );
    } else {
      final failure = ref
          .read(authFormControllerProvider(AuthForm.resend))
          .failure;
      messenger.showSnackBar(
        SnackBar(content: Text(failure?.message ?? 'Envoi impossible.')),
      );
      controller.clearError();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seconds = ref.watch(resendCountdownProvider(email));
    final sending = ref
        .watch(authFormControllerProvider(AuthForm.resend))
        .isLoading;

    return Column(
      children: [
        Text(
          'Vous n’avez rien reçu ? Pensez à vérifier vos spams.',
          textAlign: TextAlign.center,
          style: AppTypography.body2.copyWith(color: AppColors.textSecondary),
        ),
        AppButton.tertiary(
          label: seconds > 0
              ? 'Renvoyer le code dans $seconds s'
              : 'Renvoyer le code',
          isLoading: sending,
          onPressed: seconds > 0 || sending
              ? null
              : () => _resend(context, ref),
        ),
      ],
    );
  }
}
