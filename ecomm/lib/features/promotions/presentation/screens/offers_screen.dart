import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../domain/promotion_entities.dart';
import '../providers/promotions_providers.dart';
import '../widgets/coupon_ticket.dart';

/// Écran « Offres » (Module 12, hors maquette) : codes promo publics puis
/// promotions en cours avec un aperçu de leurs produits.
///
/// Le carrousel de produits et « Voir tout » sont injectés par le routeur
/// (cartes du catalogue, règle « pas d'import de `presentation/` entre
/// features »).
class OffersScreen extends ConsumerWidget {
  const OffersScreen({
    super.key,
    required this.productsBuilder,
    required this.onViewAll,
    this.onShopNow,
  });

  final Widget Function(List<Product> products) productsBuilder;
  final void Function(PromotionOffer promotion) onViewAll;

  /// Action de l'état vide (retour à l'accueil).
  final VoidCallback? onShopNow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(offersProvider);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Offres'),
        leading: context.canPop()
            ? IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: context.pop,
              )
            : null,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: async.when(
        skipLoadingOnReload: true,
        loading: () => const Loader(),
        error: (error, _) => ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(offersProvider),
        ),
        data: (feed) => RefreshIndicator(
          onRefresh: () => ref.refresh(offersProvider.future),
          child: feed.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: constraints.maxHeight,
                      child: EmptyState(
                        icon: Icons.local_offer_outlined,
                        title: 'Aucune offre en ce moment',
                        message:
                            'Revenez bientôt : nos promotions et codes promo '
                            'apparaîtront ici.',
                        actionLabel: onShopNow == null
                            ? null
                            : 'Continuer mes achats',
                        onAction: onShopNow,
                      ),
                    ),
                  ),
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    if (feed.coupons.isNotEmpty) ...[
                      const _Title('Codes promo'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          spacing: 12,
                          children: [
                            for (final coupon in feed.coupons)
                              CouponTicket(coupon: coupon),
                          ],
                        ),
                      ),
                    ],
                    for (final promotion in feed.promotions) ...[
                      _PromotionHeader(
                        promotion: promotion,
                        onViewAll: () => onViewAll(promotion),
                      ),
                      if (promotion.products.isNotEmpty)
                        productsBuilder(promotion.products),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
    child: Text(text, style: AppTypography.header3),
  );
}

class _PromotionHeader extends StatelessWidget {
  const _PromotionHeader({required this.promotion, required this.onViewAll});

  final PromotionOffer promotion;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (promotion.description.isNotEmpty) promotion.description,
      if (promotion.endsAt != null)
        'Jusqu’au ${Formatters.date(promotion.endsAt!)}',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Text(
                        promotion.name,
                        style: AppTypography.header3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (promotion.label.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgMain,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusPill,
                          ),
                        ),
                        child: Text(
                          promotion.label,
                          style: AppTypography.captionBold.copyWith(
                            color: AppColors.textInverse,
                          ),
                        ),
                      ),
                  ],
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: AppTypography.body2.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.buttonTertiaryText,
              textStyle: AppTypography.body2Medium,
              visualDensity: VisualDensity.compact,
            ),
            child: Text('Voir tout (${promotion.productCount})'),
          ),
        ],
      ),
    );
  }
}
