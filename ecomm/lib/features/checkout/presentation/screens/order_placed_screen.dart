import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_divider.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../domain/checkout_entities.dart';
import '../providers/checkout_providers.dart';
import '../widgets/cancel_order_sheet.dart';
import '../widgets/receipt_status_banner.dart';

/// « Commande passée ! » (Figma 31) : numéro, encart de validation du
/// paiement (reçu), étapes suivantes, suivi / poursuite des achats.
class OrderPlacedScreen extends ConsumerWidget {
  const OrderPlacedScreen({
    super.key,
    required this.orderId,
    required this.onUploadReceipt,
    required this.onTrackOrder,
    required this.onContinueShopping,
  });

  final String orderId;
  final VoidCallback onUploadReceipt;
  final VoidCallback onTrackOrder;
  final VoidCallback onContinueShopping;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(placedOrderProvider(orderId));
    return PopScope(
      // Pas de retour vers le récapitulatif : la commande est passée.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onContinueShopping();
      },
      child: Scaffold(
        body: SafeArea(
          child: async.when(
            skipLoadingOnReload: true,
            loading: () => const Loader(),
            error: (error, _) => ErrorState.fromError(
              error,
              onRetry: () => ref.invalidate(placedOrderProvider(orderId)),
            ),
            data: (order) => RefreshIndicator(
              onRefresh: () => ref.refresh(placedOrderProvider(orderId).future),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 48, 12, 24),
                children: [
                  Text(
                    order.isCancelled
                        ? 'Commande annulée'
                        : 'Commande passée !',
                    textAlign: TextAlign.center,
                    style: AppTypography.display3.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    order.number,
                    textAlign: TextAlign.center,
                    style: AppTypography.header3.copyWith(
                      color: AppColors.textMain,
                    ),
                  ),
                  const SizedBox(height: 48),
                  if (order.isCancelled)
                    const AppAlert.warning(
                      message: 'Cette commande a été annulée.',
                    )
                  else if (order.isPaidByReceipt)
                    _PaymentValidationCard(
                      order: order,
                      onUpload: onUploadReceipt,
                    ),
                  if (!order.isCancelled) ...[
                    const SizedBox(height: 48),
                    const AppDivider(),
                    const SizedBox(height: 12),
                    const _NextSteps(),
                    const SizedBox(height: 12),
                    const AppDivider(),
                  ],
                  if (order.canCancel) ...[
                    const SizedBox(height: 12),
                    Center(
                      child: AppButton.tertiary(
                        label: 'Annuler la commande',
                        onPressed: () => showCancelOrderSheet(context, order),
                      ),
                    ),
                  ],
                ],
              ),
            ),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  AppButton(
                    label: 'Suivre ma commande',
                    onPressed: onTrackOrder,
                  ),
                  AppButton.secondary(
                    label: 'Continuer mes achats',
                    onPressed: onContinueShopping,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Encart bleu « Validation du paiement ».
class _PaymentValidationCard extends StatelessWidget {
  const _PaymentValidationCard({required this.order, required this.onUpload});

  final PlacedOrder order;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final receipt = order.receipt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgMainSubtle,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: AppColors.borderFocus),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 24,
          children: [
            Text(
              'Validation du paiement',
              textAlign: TextAlign.center,
              style: AppTypography.header1.copyWith(color: AppColors.textMain),
            ),
            if (receipt == null || receipt.status == ReceiptStatus.rejected)
              Text(
                'Téléchargez votre reçu de paiement pour que votre commande soit '
                'traitée. Validation manuelle sous '
                '${order.receiptValidationHours}h ouvrées.',
                textAlign: TextAlign.center,
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            if (receipt != null) ReceiptStatusBanner(order: order),
            if (order.canSubmitReceipt)
              AppButton.secondary(
                label: receipt == null
                    ? 'Envoyer mon reçu'
                    : 'Envoyer un nouveau reçu',
                icon: Icons.upload_file,
                onPressed: onUpload,
              ),
          ],
        ),
      ),
    );
  }
}

class _NextSteps extends StatelessWidget {
  const _NextSteps();

  static const steps = [
    'Notre équipe confirme par appel',
    'Préparation et emballage (1–2 j)',
    'Expédition Yalidine',
    'Livraison à votre domicile',
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Text(
        'Et maintenant ?',
        style: AppTypography.header3.copyWith(color: AppColors.textPrimary),
      ),
      for (var i = 0; i < steps.length; i++)
        Row(
          spacing: 12,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderMain),
              ),
              child: Text(
                '${i + 1}',
                style: AppTypography.body2.copyWith(color: AppColors.textMain),
              ),
            ),
            Expanded(
              child: Text(
                steps[i],
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
    ],
  );
}
