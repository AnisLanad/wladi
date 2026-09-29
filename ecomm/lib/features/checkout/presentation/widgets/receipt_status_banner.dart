import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_alert.dart';
import '../../domain/checkout_entities.dart';

/// État du dernier reçu envoyé : en attente / approuvé / rejeté (motif).
class ReceiptStatusBanner extends StatelessWidget {
  const ReceiptStatusBanner({super.key, required this.order});

  final PlacedOrder order;

  @override
  Widget build(BuildContext context) {
    final receipt = order.receipt;
    if (receipt == null) return const SizedBox.shrink();
    return switch (receipt.status) {
      ReceiptStatus.pending => AppAlert.warning(
        title: 'Reçu en attente de validation',
        message:
            'Votre reçu a bien été envoyé. Validation manuelle sous '
            '${order.receiptValidationHours}h ouvrées.',
      ),
      ReceiptStatus.approved => const AppAlert.success(
        title: 'Paiement validé',
        message: 'Votre reçu a été approuvé : votre commande va être préparée.',
      ),
      ReceiptStatus.rejected => AppAlert.error(
        title: 'Reçu refusé',
        message: receipt.rejectionReason.isEmpty
            ? 'Votre reçu n’a pas pu être validé. Envoyez un nouveau reçu.'
            : '${receipt.rejectionReason}\nEnvoyez un nouveau reçu.',
      ),
    };
  }
}
