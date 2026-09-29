import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../addresses/data/addresses_repository_impl.dart';
import '../../../addresses/domain/shipping_entities.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/content_page_link.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_divider.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../shared/widgets/quantity_stepper.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../../../shared/widgets/selectable_chip.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../../cart/presentation/cart_actions.dart';
import '../../../favorites/presentation/favorite_actions.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../domain/catalog_entities.dart';
import '../../domain/product_query.dart';
import '../catalog_navigation.dart';
import '../providers/catalog_providers.dart';
import '../providers/product_list_provider.dart';
import '../providers/product_selection_provider.dart';
import '../widgets/catalog_header.dart';
import '../widgets/catalog_product_card.dart';
import '../widgets/product_detail_widgets.dart';

/// Détail produit (Figma 22).
class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.slug});

  final String slug;

  static const deliveryTitle = 'Livraison Yalidine';

  /// Lignes de l'encart livraison, d'après `GET /api/shipping/info`.
  static List<String> deliveryLines(ShippingInfo info) => [
    'Domicile ${Formatters.priceShort(info.home.fee)} · '
        'Bureau ${Formatters.priceShort(info.stopdesk.fee)} · '
        '${info.home.daysLabel}',
    if (info.freeDeliveryFrom != null)
      'Livraison offerte dès ${Formatters.priceShort(info.freeDeliveryFrom!)}',
  ];
  static const cashOnDelivery = 'Paiement à la livraison disponible';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(productDetailProvider(slug));
    return async.when(
      loading: () => const _DetailSkeleton(),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(productDetailProvider(slug)),
        ),
      ),
      data: (detail) => _ProductDetailView(detail: detail),
    );
  }
}

class _ProductDetailView extends ConsumerWidget {
  const _ProductDetailView({required this.detail});

  final ProductDetail detail;

  Product get _product => detail.summary;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.goNamed(AppRoutes.home);

  Future<void> _share(BuildContext context) async {
    final link = '${AppConfig.shareBaseUrl}/product/${_product.slug}';
    await Clipboard.setData(ClipboardData(text: link));
    if (context.mounted) context.showComingSoon('Lien du produit copié.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(productSelectionProvider(_product.slug));
    final notifier = ref.read(productSelectionProvider(_product.slug).notifier);
    final price = detail.priceFor(size: selection.size, color: selection.color);
    // Tant que les favoris ne sont pas chargés, on suit la réponse de l'API.
    final isFavorite =
        ref.watch(favoriteIdsProvider)?.contains(_product.id) ??
        _product.isFavorite;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ProductGallery(
              images: detail.images,
              productName: _product.name,
              overlay: [
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 8,
                  left: 12,
                  child: OverlayIconButton(
                    icon: Icons.arrow_back_ios_new,
                    tooltip: 'Retour',
                    onPressed: () => _back(context),
                  ),
                ),
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 8,
                  right: 12,
                  child: OverlayIconButton(
                    icon: Icons.ios_share,
                    tooltip: 'Partager',
                    onPressed: () => _share(context),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: OverlayIconButton(
                    icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite
                        ? AppColors.iconError
                        : AppColors.iconPrimary,
                    tooltip: isFavorite
                        ? 'Retirer des favoris'
                        : 'Ajouter aux favoris',
                    onPressed: () => toggleFavorite(context, ref, _product.id),
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _headline(),
                  const SizedBox(height: 12),
                  _priceRow(price),
                  if (detail.hasSizes) ...[
                    const SizedBox(height: 20),
                    Text('Taille', style: AppTypography.body1Medium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final size in detail.sizes)
                          SelectableChip(
                            label: size,
                            selected: selection.size == size,
                            enabled: detail.isSizeAvailable(
                              size,
                              color: selection.color,
                            ),
                            onTap: () => notifier.selectSize(size),
                          ),
                      ],
                    ),
                  ],
                  if (detail.hasColors) ...[
                    const SizedBox(height: 20),
                    Text.rich(
                      TextSpan(
                        text: 'Couleur',
                        children: [
                          if (selection.color != null)
                            TextSpan(
                              text: ' · ${selection.color}',
                              style: AppTypography.body1.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      style: AppTypography.body1Medium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final c in detail.colors)
                          ColorSwatchDot(
                            hex: c.hex,
                            name: c.name,
                            selected: selection.color == c.name,
                            enabled: detail.isColorAvailable(
                              c.name,
                              size: selection.size,
                            ),
                            onTap: () => notifier.selectColor(c.name),
                          ),
                      ],
                    ),
                  ],
                  _selectionStock(selection),
                  const SizedBox(height: 20),
                  _deliveryCard(),
                  if (detail.description.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text('Description', style: AppTypography.header3),
                    const SizedBox(height: 8),
                    Text(
                      detail.description,
                      style: AppTypography.body1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: _accordions()),
          SliverToBoxAdapter(child: _reviews()),
          if (detail.similar.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Produits similaires'),
                  ProductCarousel(products: detail.similar),
                ],
              ),
            ),
          SliverToBoxAdapter(child: _YouMayAlsoLike(detail: detail)),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
      bottomNavigationBar: _BottomBar(detail: detail),
    );
  }

  Widget _headline() {
    final category = _product.category;
    final breadcrumb = [?category?.parent?.name, ?category?.name].join(' / ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                breadcrumb,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
            StockBadge(
              status: _product.stockStatus,
              leadTimeDays: detail.backorderLeadTime,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(_product.name, style: AppTypography.header3),
        const SizedBox(height: 4),
        Row(
          children: [
            RatingStars(rating: _product.ratingAvg),
            const SizedBox(width: 6),
            Text(
              '${_product.ratingAvg.toStringAsFixed(1)}/5 '
              '(${_product.ratingCount} avis)',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _priceRow(double price) {
    final onSale = _product.hasDiscount && price < _product.compareAtPrice!;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        PriceText(
          amount: price,
          highlighted: onSale,
          style: AppTypography.header1,
        ),
        if (onSale) ...[
          DiscountBadge(percent: _product.discountPercent, suffix: ' off'),
          StrikePriceText(
            amount: _product.compareAtPrice!,
            style: AppTypography.body2,
          ),
        ],
      ],
    );
  }

  Widget _selectionStock(ProductSelection selection) {
    if (!detail.isSelectionComplete(
          size: selection.size,
          color: selection.color,
        ) ||
        detail.variants.isEmpty) {
      return const SizedBox.shrink();
    }
    final stock = detail.stockFor(size: selection.size, color: selection.color);
    final (text, color) = stock > 0
        ? (
            stock <= 5 ? 'Plus que $stock en stock' : 'En stock',
            stock <= 5 ? AppColors.alertWarningText : AppColors.textSuccess,
          )
        : detail.allowBackorder
        ? ('Disponible en précommande', AppColors.alertWarningText)
        : ('Indisponible dans cette combinaison', AppColors.textError);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        text,
        style: AppTypography.body2Medium.copyWith(color: color),
      ),
    );
  }

  Widget _deliveryCard() => AppCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.local_shipping_outlined, color: AppColors.iconMain),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ProductDetailScreen.deliveryTitle,
                style: AppTypography.body1Medium,
              ),
              // Tarifs saisis dans l'admin ; masqués tant qu'ils ne sont pas chargés.
              Consumer(
                builder: (context, ref, _) {
                  final info = ref.watch(shippingInfoProvider).valueOrNull;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (info != null)
                        for (final line in ProductDetailScreen.deliveryLines(
                          info,
                        ))
                          Text(
                            line,
                            style: AppTypography.body2.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                    ],
                  );
                },
              ),
              Text(
                ProductDetailScreen.cashOnDelivery,
                style: AppTypography.body2.copyWith(
                  color: AppColors.textSuccess,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _accordions() {
    final rows = [
      for (final a in detail.attributes) (label: a.name, value: a.value),
      if (_product.brand != null)
        (label: 'Marque', value: _product.brand!.name),
      if (detail.fit.isNotEmpty) (label: 'Coupe', value: detail.fit),
      if (detail.season.isNotEmpty) (label: 'Saison', value: detail.season),
      if (detail.sku.isNotEmpty) (label: 'Référence', value: detail.sku),
    ];
    final placeholder = AppTypography.body2.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      children: [
        const AppDivider(),
        if (rows.isNotEmpty)
          DetailAccordion(
            title: 'Détails',
            initiallyExpanded: true,
            child: DetailsTable(rows: rows),
          ),
        // Résumés ; le texte complet est une page de contenu (Module 9).
        DetailAccordion(
          title: 'Retours et remboursements',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vous disposez de 7 jours après réception pour demander un '
                'retour.',
                style: placeholder,
              ),
              const ContentPageLink(slug: 'return-refund-policy'),
            ],
          ),
        ),
        DetailAccordion(
          title: 'Sécurité et confidentialité',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vos données personnelles ne servent qu’au traitement de '
                'votre commande.',
                style: placeholder,
              ),
              const ContentPageLink(slug: 'safety-privacy'),
            ],
          ),
        ),
        const AppDivider(),
      ],
    );
  }

  // TODO(Module 11): liste des avis clients et « Voir tout ».
  Widget _reviews() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                'Avis clients (${_product.ratingCount})',
                style: AppTypography.header3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            RatingStars(rating: _product.ratingAvg),
            const SizedBox(width: 4),
            Text(
              _product.ratingAvg.toStringAsFixed(1),
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Les avis détaillés arrivent bientôt.',
          style: AppTypography.body2.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

/// « Vous aimerez aussi » : populaires de la catégorie parente, hors produit
/// courant et produits similaires déjà affichés.
class _YouMayAlsoLike extends ConsumerWidget {
  const _YouMayAlsoLike({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = detail.summary.category;
    final slug = category?.parent?.slug ?? category?.slug;
    if (slug == null) return const SizedBox.shrink();
    final query = ProductQuery(category: slug, sort: ProductSort.popular);
    final exclude = {detail.summary.id, for (final p in detail.similar) p.id};
    final items =
        ref
            .watch(productListProvider(query))
            .valueOrNull
            ?.items
            .where((p) => !exclude.contains(p.id))
            .take(10)
            .toList() ??
        const <Product>[];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Vous aimerez aussi',
          onViewAll: () => context.openResults(
            query,
            title: category?.parent?.name ?? category?.name,
          ),
        ),
        ProductCarousel(products: items),
      ],
    );
  }
}

/// Barre sticky : quantité + « Ajouter au panier ».
class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slug = detail.summary.slug;
    final selection = ref.watch(productSelectionProvider(slug));
    final notifier = ref.read(productSelectionProvider(slug).notifier);
    final canOrder = detail.canOrder(
      size: selection.size,
      color: selection.color,
    );
    final maxQuantity = detail.allowBackorder
        ? null
        : detail.stockFor(size: selection.size, color: selection.color);
    final canIncrement =
        canOrder && (maxQuantity == null || selection.quantity < maxQuantity);

    void submit() {
      if (!detail.isSelectionComplete(
        size: selection.size,
        color: selection.color,
      )) {
        context.showComingSoon(
          detail.hasSizes && selection.size == null
              ? 'Choisissez une taille.'
              : 'Choisissez une couleur.',
        );
        return;
      }
      addToCart(
        context,
        ref,
        productId: detail.summary.id,
        variantId: detail
            .findVariant(size: selection.size, color: selection.color)
            ?.id,
        quantity: selection.quantity,
      );
    }

    final label = !canOrder
        ? 'Rupture de stock'
        : detail.summary.stockStatus == StockStatus.backorder
        ? 'Précommander'
        : 'Ajouter au panier';

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              QuantityStepper(
                value: selection.quantity,
                onDecrement: selection.quantity > 1 ? notifier.decrement : null,
                onIncrement: canIncrement
                    ? () => notifier.increment(max: maxQuantity)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: label,
                  trailingIcon: canOrder ? Icons.add : null,
                  onPressed: canOrder ? submit : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        const AspectRatio(aspectRatio: 1, child: SkeletonBox()),
        const SizedBox(height: 16),
        const SkeletonBox(width: 120, height: 12),
        const SizedBox(height: 8),
        const SkeletonBox(width: 220, height: 20),
        const SizedBox(height: 8),
        const SkeletonBox(width: 140, height: 28),
        const SizedBox(height: 16),
        Row(
          children: [
            for (var i = 0; i < 5; i++) ...[
              const SkeletonBox(width: 48, height: 36),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    ),
  );
}
