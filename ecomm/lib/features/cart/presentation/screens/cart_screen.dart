import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/guest_login_banner.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../domain/cart_entities.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_line_card.dart';

/// Construit une carte produit (fournie par le routeur, qui compose les
/// features : le panier n'importe pas la présentation du catalogue).
typedef ProductCardBuilder = Widget Function(Product product);

/// Onglet « Panier » (Figma 27) : titre « Panier (n) », bandeau invité,
/// bouton « Tout », lignes avec case à cocher, « Vous aimerez aussi » et barre
/// sticky total + « Commander (n) ».
class CartScreen extends ConsumerWidget {
  const CartScreen({
    super.key,
    this.isGuest = false,
    this.onLogin,
    this.onCheckout,
    this.productCardBuilder,
    this.onTryOn,
  });

  /// Invité : affiche l'incitation à se connecter (fournie par le routeur).
  final bool isGuest;
  final VoidCallback? onLogin;

  /// Connecté : ouvre le parcours de commande (fourni par le routeur) avec
  /// le sous-total des articles cochés.
  final void Function(double subtotal)? onCheckout;
  final ProductCardBuilder? productCardBuilder;

  /// Ouvre l'essayage virtuel (Module 15), fourni par le routeur quand la
  /// fonction est activée ; le bouton n'apparaît qu'avec un article
  /// essayable. Invité : [onLogin].
  final VoidCallback? onTryOn;

  static const comingSoonCheckout = 'La validation de commande arrive bientôt.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(cartProvider);
    final cart = async.valueOrNull;
    final count = cart?.summary.count ?? 0;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(count > 0 ? 'Panier ($count)' : 'Panier'),
        leading: context.canPop()
            ? IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: context.pop,
              )
            : null,
      ),
      body: Column(
        children: [
          if (isGuest && onLogin != null)
            GuestLoginBanner(
              message: 'Connectez-vous pour synchroniser votre panier',
              onLogin: onLogin!,
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(cartProvider.notifier).refresh();
                ref.invalidate(cartRecommendationsProvider);
              },
              child: async.when(
                // Les écritures gardent l'ancien panier affiché.
                skipLoadingOnReload: true,
                loading: () => const _Skeleton(),
                error: (error, _) => _Scrollable(
                  child: ErrorState.fromError(
                    error,
                    onRetry: () => ref.invalidate(cartProvider),
                  ),
                ),
                data: (cart) => cart.isEmpty
                    ? _Scrollable(
                        child: EmptyState(
                          icon: Icons.shopping_cart_outlined,
                          title: 'Votre panier est vide',
                          message:
                              'Touchez « + » sur un produit pour l’ajouter ici.',
                          actionLabel: 'Découvrir les produits',
                          onAction: () => context.goNamed(AppRoutes.home),
                        ),
                      )
                    : _CartContent(
                        cart: cart,
                        productCardBuilder: productCardBuilder,
                        onTryOn: onTryOn == null
                            ? null
                            : isGuest && onLogin != null
                            ? onLogin
                            : onTryOn,
                      ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: cart == null || cart.isEmpty
          ? null
          : _CheckoutBar(
              cart: cart,
              onCheckout: () => isGuest && onLogin != null
                  ? onLogin!()
                  : onCheckout != null
                  ? onCheckout!(cart.summary.subtotal)
                  : showAppSnackBar(context, comingSoonCheckout),
            ),
    );
  }
}

class _CartContent extends ConsumerWidget {
  const _CartContent({
    required this.cart,
    this.productCardBuilder,
    this.onTryOn,
  });

  final Cart cart;
  final ProductCardBuilder? productCardBuilder;
  final VoidCallback? onTryOn;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Failure catch (failure) {
      if (context.mounted) showAppSnackBar(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartProvider.notifier);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              children: [
                _SelectAllButton(
                  selected: cart.allSelected,
                  onPressed: () => _run(context, notifier.toggleAll),
                ),
                const SizedBox(width: 8),
                // Aligné à droite ; sur un écran étroit (ou texte agrandi),
                // le libellé est tronqué au lieu de déborder.
                Expanded(
                  child: onTryOn != null && cart.items.any((l) => l.canTryOn)
                      ? Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: _TryOnButton(onPressed: onTryOn!),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: Divider(height: 1)),
        SliverList.separated(
          itemCount: cart.items.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final line = cart.items[index];
            return CartLineCard(
              key: ValueKey(line.key),
              line: line,
              onTap: () => context.pushNamed(
                AppRoutes.productDetail,
                pathParameters: {'slug': line.slug},
              ),
              onToggle: () =>
                  _run(context, () => notifier.toggleSelected(line)),
              onQuantityChanged: (quantity) =>
                  _run(context, () => notifier.setQuantity(line, quantity)),
              onRemove: () => _run(context, () => notifier.remove(line)),
            );
          },
        ),
        const SliverToBoxAdapter(child: Divider(height: 1)),
        if (productCardBuilder != null)
          _Recommendations(builder: productCardBuilder!),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

/// Bouton « Tout » (maquette « All ») : coche / décoche toutes les lignes.
class _SelectAllButton extends StatelessWidget {
  const _SelectAllButton({required this.selected, required this.onPressed});

  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(
      selected ? Icons.check_circle : Icons.radio_button_unchecked,
      size: 18,
      color: selected ? AppColors.iconMain : AppColors.iconSecondary,
    ),
    label: const Text('Tout'),
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.textPrimary,
      backgroundColor: AppColors.bgSurface,
      side: const BorderSide(color: AppColors.borderStrong),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      textStyle: AppTypography.body1Medium,
    ),
  );
}

/// « Essayer sur un mannequin » (Module 15).
class _TryOnButton extends StatelessWidget {
  const _TryOnButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.checkroom_outlined, size: 18),
    label: const Text(
      'Essayer sur un mannequin',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.textMain,
      backgroundColor: AppColors.bgMainSubtle,
      side: const BorderSide(color: AppColors.borderMain),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      textStyle: AppTypography.body1Medium,
    ),
  );
}

/// « Vous aimerez aussi » : grille 2 colonnes.
class _Recommendations extends ConsumerWidget {
  const _Recommendations({required this.builder});

  final ProductCardBuilder builder;

  static const _spacing = 6.0;
  static const _padding = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(cartRecommendationsProvider).valueOrNull;
    // Section secondaire : masquée tant qu'elle n'est pas chargée ou en échec.
    if (products == null || products.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(_padding, 24, _padding, 12),
            child: Text(
              'Vous aimerez aussi',
              style: AppTypography.header3.copyWith(
                fontWeight: AppTypography.regular,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: _padding),
          sliver: SliverLayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.crossAxisExtent - _spacing) / 2;
              return SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: _spacing,
                  mainAxisSpacing: 16,
                  mainAxisExtent: ProductCard.heightFor(width),
                ),
                itemCount: products.length,
                itemBuilder: (context, index) => builder(products[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Barre sticky : total des lignes cochées + « Commander (n) ».
class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cart, required this.onCheckout});

  final Cart cart;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final summary = cart.summary;
    final blocking = cart.blockingLines.length;
    return DecoratedBox(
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (blocking > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    blocking == 1
                        ? 'Un article sélectionné ne peut pas être commandé.'
                        : '$blocking articles sélectionnés ne peuvent pas être commandés.',
                    style: AppTypography.body2Medium.copyWith(
                      color: AppColors.textError,
                    ),
                  ),
                ),
              Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PriceText(
                        amount: summary.total,
                        style: AppTypography.header3.copyWith(
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                      if (summary.savings > 0)
                        Text(
                          'Économie : ${Formatters.price(summary.savings)}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSuccess,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 48),
                  Expanded(
                    child: AppButton(
                      label: 'Commander (${summary.selectedCount})',
                      onPressed: summary.canCheckout ? onCheckout : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  /// Permet le pull-to-refresh sur les états vide / erreur.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(height: constraints.maxHeight, child: child),
    ),
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => ListView.separated(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(12),
    itemCount: 3,
    separatorBuilder: (_, _) => const SizedBox(height: 24),
    itemBuilder: (_, _) => Row(
      children: [
        const SkeletonBox(width: 20, height: 20),
        const SizedBox(width: 12),
        SkeletonBox(
          width: CartLineCard.imageWidth,
          height: CartLineCard.imageHeight,
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 80, height: 10),
              SizedBox(height: 8),
              SkeletonBox(width: 140, height: 14),
              SizedBox(height: 16),
              SkeletonBox(width: 90, height: 12),
              SizedBox(height: 40),
              SkeletonBox(width: 100, height: 18),
            ],
          ),
        ),
      ],
    ),
  );
}
