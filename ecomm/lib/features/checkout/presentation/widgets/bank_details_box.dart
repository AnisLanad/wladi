import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/checkout_entities.dart';

/// Encart gris « Informations de virement » (Figma 29) : banque, compte CCP,
/// RIB, titulaire (lignes vides masquées) et rappel de validation manuelle.
class BankDetailsBox extends StatelessWidget {
  const BankDetailsBox({super.key, required this.details, this.footer});

  final BankDetails details;
  final Widget? footer;

  static const manualValidation =
      'Votre commande sera validée manuellement après vérification du reçu '
      'de paiement.';

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Banque', details.bankName),
      ('Compte CCP', details.ccpAccount),
      ('RIB', details.rib),
      ('Titulaire', details.accountHolder),
    ].where((row) => row.$2.isNotEmpty);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: AppColors.borderPrimary),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              'Informations de virement',
              style: AppTypography.body1Medium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            for (final (label, value) in rows)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label : ',
                    style: AppTypography.body1.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SelectableText(
                      value,
                      textAlign: TextAlign.end,
                      style: AppTypography.body1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            if (details.isEmpty)
              Text(
                'Les coordonnées de virement vous seront communiquées lors '
                'de l’appel de confirmation.',
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            Text(
              manualValidation,
              style: AppTypography.body1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (footer != null) ...[const SizedBox(height: 4), footer!],
          ],
        ),
      ),
    );
  }
}

/// Bordure en pointillés arrondie (zones de dépôt de fichier).
class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({
    required this.color,
    this.radius = 8,
    this.dash = 6,
    this.gap = 4,
  });

  final Color color;
  final double radius;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
