import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../domain/promotion_entities.dart';

/// Carte d'un code promo public : avantage, conditions et bouton « Copier ».
class CouponTicket extends StatelessWidget {
  const CouponTicket({super.key, required this.coupon});

  final PublicCoupon coupon;

  /// « -10 % », « -500 DZD » ou « Livraison offerte ».
  static String benefit(PublicCoupon coupon) => switch (coupon.type) {
    CouponType.percent => '-${_number(coupon.value)} %',
    CouponType.fixed => '-${Formatters.price(coupon.value)}',
    CouponType.freeShipping => 'Livraison offerte',
  };

  static String _number(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  static List<String> conditions(PublicCoupon coupon) => [
    if (coupon.minOrderAmount != null && coupon.minOrderAmount! > 0)
      'Dès ${Formatters.price(coupon.minOrderAmount!)} d’achat',
    if (coupon.type == CouponType.percent && coupon.maxDiscount != null)
      'Remise max. ${Formatters.price(coupon.maxDiscount!)}',
    if (coupon.endsAt != null) 'Jusqu’au ${Formatters.date(coupon.endsAt!)}',
  ];

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: coupon.code));
    if (context.mounted) {
      showAppSnackBar(
        context,
        'Code « ${coupon.code} » copié : collez-le au récapitulatif de commande.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = conditions(coupon);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppColors.borderPrimary),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 96,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.bgMainSubtle,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(AppTheme.radiusMd),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                benefit(coupon),
                textAlign: TextAlign.center,
                style: AppTypography.body1Bold.copyWith(
                  color: AppColors.textMain,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      coupon.name,
                      style: AppTypography.body1Medium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (coupon.description.isNotEmpty)
                      Text(
                        coupon.description,
                        style: AppTypography.body2.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    if (details.isNotEmpty)
                      Text(
                        details.join(' · '),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      coupon.code,
                      style: AppTypography.body1Bold.copyWith(
                        color: AppColors.textPrimary,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: AppButton.tertiary(
                  label: 'Copier',
                  icon: Icons.copy_outlined,
                  expand: false,
                  onPressed: () => _copy(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
