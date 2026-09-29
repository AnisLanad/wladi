import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/radio_card.dart';
import '../../domain/checkout_entities.dart';
import '../providers/checkout_providers.dart';
import 'bank_details_box.dart';

/// Section « Payment methods » de l'écran Livraison & paiement (Figma 29),
/// injectée dans l'étape livraison du Module 6 par le routeur.
class PaymentMethodsSection extends ConsumerWidget {
  const PaymentMethodsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(paymentOptionsProvider);
    final selected = ref.watch(checkoutProvider).paymentMethod;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Moyens de paiement',
            style: AppTypography.header3.copyWith(color: AppColors.textPrimary),
          ),
        ),
        async.when(
          loading: () =>
              const Padding(padding: EdgeInsets.all(24), child: Loader()),
          error: (error, _) => ErrorState.fromError(
            error,
            onRetry: () => ref.invalidate(paymentOptionsProvider),
          ),
          data: (options) {
            // Sans choix explicite : premier moyen actif (repris au récap).
            final effective = options.resolve(selected);
            if (options.enabled.isEmpty) {
              return const AppAlert.error(
                message:
                    'Aucun moyen de paiement n’est disponible pour le moment.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final option in options.methods)
                  RadioCard(
                    title: option.label,
                    subtitle: option.enabled
                        ? option.description
                        : 'Indisponible pour le moment',
                    enabled: option.enabled,
                    selected: effective == option.method,
                    onTap: () => ref
                        .read(checkoutProvider.notifier)
                        .selectPayment(option.method),
                  ),
                if (effective == PaymentMethod.bankTransfer)
                  BankDetailsBox(
                    details: options.bankDetails,
                    footer: const _NextStepHint(),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Cadre en pointillés « Téléchargez votre reçu à l'étape suivante ».
class _NextStepHint extends StatelessWidget {
  const _NextStepHint();

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const DashedBorderPainter(
      color: AppColors.borderStrong,
      radius: AppTheme.radiusSm,
    ),
    child: SizedBox(
      width: double.infinity,
      height: 80,
      child: Center(
        child: Text(
          'Téléchargez votre reçu à l’étape suivante',
          textAlign: TextAlign.center,
          style: AppTypography.body1.copyWith(color: AppColors.textSecondary),
        ),
      ),
    ),
  );
}
