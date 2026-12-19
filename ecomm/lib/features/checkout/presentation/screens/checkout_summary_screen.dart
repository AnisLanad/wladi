import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/content_page_link.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_divider.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../../addresses/domain/shipping_entities.dart';
import '../../domain/checkout_entities.dart';
import '../../domain/coupon_issue.dart';
import '../providers/checkout_providers.dart';
import '../widgets/checkout_line_tile.dart';

/// Codes d'erreur qui renvoient le client au panier.
const cartErrorCodes = {
  'CART_NOT_ORDERABLE',
  'CART_CHANGED',
  'EMPTY_CART',
  'OUT_OF_STOCK',
  'INSUFFICIENT_STOCK',
  'PRODUCT_UNAVAILABLE',
};

/// « Order confirmation » (Figma 30) : adresse, articles, code promo,
/// récapitulatif, livraison & paiement, politiques, « Confirmer la commande ».
class CheckoutSummaryScreen extends ConsumerStatefulWidget {
  const CheckoutSummaryScreen({
    super.key,
    required this.request,
    required this.onChangeAddress,
    required this.onAddAddress,
    required this.onEditItems,
    required this.onChangePayment,
    required this.onPlaced,
  });

  /// Adresse et livraison choisies aux étapes 28 / 29.
  final CheckoutRequest request;
  final VoidCallback onChangeAddress;
  final VoidCallback onAddAddress;

  /// Retour au panier (icône « modifier » des articles, erreurs de stock).
  final VoidCallback onEditItems;

  /// Retour à l'étape Livraison & paiement.
  final VoidCallback onChangePayment;
  final ValueChanged<PlacedOrder> onPlaced;

  @override
  ConsumerState<CheckoutSummaryScreen> createState() =>
      _CheckoutSummaryScreenState();
}

class _CheckoutSummaryScreenState extends ConsumerState<CheckoutSummaryScreen> {
  late final TextEditingController _couponController;
  String? _couponError;
  bool _applyingCoupon = false;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    _couponController = TextEditingController(
      text: ref.read(checkoutProvider).couponCode ?? '',
    );
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  CheckoutRequest get _previewRequest => widget.request.copyWith(
    couponCode: ref.read(checkoutProvider).couponCode,
  );

  Future<void> _applyCoupon() async {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      setState(() => _couponError = 'Saisissez un code promo.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _applyingCoupon = true;
      _couponError = null;
    });
    try {
      await ref
          .read(checkoutProvider.notifier)
          .applyCoupon(widget.request, code);
    } on Failure catch (failure) {
      if (mounted) setState(() => _couponError = _couponMessage(failure));
    } finally {
      if (mounted) setState(() => _applyingCoupon = false);
    }
  }

  String _couponMessage(Failure failure) {
    final issue = CouponIssue.fromCode(failure.code);
    return issue == null ? failure.message : couponIssueMessage(issue, failure);
  }

  void _removeCoupon() {
    ref.read(checkoutProvider.notifier).clearCoupon();
    _couponController.clear();
    setState(() => _couponError = null);
  }

  Future<void> _confirm(PaymentMethod method) async {
    setState(() => _placing = true);
    try {
      final order = await ref
          .read(checkoutProvider.notifier)
          .placeOrder(_previewRequest.copyWith(paymentMethod: method));
      if (mounted) widget.onPlaced(order);
    } on Failure catch (failure) {
      if (!mounted) return;
      if (CouponIssue.fromCode(failure.code) != null) {
        // Code devenu inutilisable entre l'aperçu et la validation : retiré,
        // le client revoit le total sans remise avant de confirmer.
        ref.read(checkoutProvider.notifier).clearCoupon();
        setState(() => _couponError = _couponMessage(failure));
        showAppSnackBar(context, _couponMessage(failure));
        return;
      }
      showAppSnackBar(context, failure.message);
      // Stock, prix ou moyens de paiement ont changé : nouvel aperçu.
      ref.invalidate(checkoutPreviewProvider);
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkout = ref.watch(checkoutProvider);
    final async = ref.watch(
      checkoutPreviewProvider(
        widget.request.copyWith(couponCode: checkout.couponCode),
      ),
    );
    final preview = async.valueOrNull;
    final method = preview?.payment.resolve(checkout.paymentMethod);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Confirmation de commande'),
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
        error: (error, _) => _PreviewError(
          error: error,
          onEditItems: widget.onEditItems,
          onChangeAddress: widget.onChangeAddress,
          onRetry: () => ref.invalidate(checkoutPreviewProvider),
          onRemoveCoupon: _removeCoupon,
        ),
        data: (preview) => ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _AddressCard(
              address: preview.address,
              onChange: widget.onChangeAddress,
              onAdd: widget.onAddAddress,
            ),
            const SizedBox(height: 16),
            _ItemsCard(lines: preview.lines, onEdit: widget.onEditItems),
            const SizedBox(height: 16),
            _CouponCard(
              controller: _couponController,
              applied: preview.summary.couponCode.isEmpty
                  ? null
                  : preview.summary,
              error: _couponError,
              loading: _applyingCoupon,
              onApply: _applyCoupon,
              onRemove: _removeCoupon,
            ),
            const SizedBox(height: 16),
            _SummaryCard(summary: preview.summary, free: preview.freeShipping),
            const SizedBox(height: 16),
            _DeliveryPaymentCard(
              preview: preview,
              method: method,
              onChangePayment: widget.onChangePayment,
            ),
            const SizedBox(height: 16),
            const _PoliciesCard(),
          ],
        ),
      ),
      bottomNavigationBar: preview == null
          ? null
          : DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.bgSurface,
                border: Border(top: BorderSide(color: AppColors.borderPrimary)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AppButton(
                    label: 'Confirmer la commande',
                    isLoading: _placing,
                    onPressed: method == null || _placing
                        ? null
                        : () => _confirm(method),
                  ),
                ),
              ),
            ),
    );
  }
}

class _PreviewError extends StatelessWidget {
  const _PreviewError({
    required this.error,
    required this.onEditItems,
    required this.onChangeAddress,
    required this.onRetry,
    required this.onRemoveCoupon,
  });

  final Object error;
  final VoidCallback onEditItems;
  final VoidCallback onChangeAddress;
  final VoidCallback onRetry;
  final VoidCallback onRemoveCoupon;

  @override
  Widget build(BuildContext context) {
    final failure = error is Failure ? error as Failure : null;
    final code = failure?.code;
    if (cartErrorCodes.contains(code)) {
      return _ErrorWithAction(
        alert: AppAlert.warning(
          title: 'Panier à vérifier',
          message: failure!.message,
        ),
        actionLabel: 'Retour au panier',
        onAction: onEditItems,
      );
    }
    final couponIssue = CouponIssue.fromCode(code);
    if (couponIssue != null) {
      return _ErrorWithAction(
        alert: AppAlert.warning(
          title: 'Code promo non applicable',
          message: couponIssueMessage(couponIssue, failure!),
        ),
        actionLabel: 'Retirer le code',
        onAction: onRemoveCoupon,
      );
    }
    if (code == 'WILAYA_NOT_DELIVERED') {
      return _ErrorWithAction(
        alert: AppAlert.error(
          title: 'Wilaya non livrée',
          message: failure!.message,
        ),
        actionLabel: 'Changer d’adresse',
        onAction: onChangeAddress,
      );
    }
    return ErrorState.fromError(error, onRetry: onRetry);
  }
}

class _ErrorWithAction extends StatelessWidget {
  const _ErrorWithAction({
    required this.alert,
    required this.actionLabel,
    required this.onAction,
  });

  final Widget alert;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        alert,
        AppButton(label: actionLabel, onPressed: onAction),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.header3.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        child,
      ],
    ),
  );
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onChange,
    required this.onAdd,
  });

  final CheckoutAddress address;
  final VoidCallback onChange;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => _Section(
    title: 'Adresse de livraison',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onChange,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: address.fullName,
                        children: [
                          TextSpan(
                            text: '  ·  ${address.phone}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                      style: AppTypography.body1.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      address.line,
                      style: AppTypography.body1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.check_circle,
                color: AppColors.iconMain,
                size: 22,
              ),
            ],
          ),
        ),
        const AppDivider(),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton.tertiary(
            label: 'Ajouter une adresse de livraison',
            icon: Icons.add,
            onPressed: onAdd,
          ),
        ),
      ],
    ),
  );
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.lines, required this.onEdit});

  final List<CheckoutLine> lines;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => _Section(
    title: 'Articles',
    trailing: IconButton(
      tooltip: 'Modifier le panier',
      icon: const Icon(Icons.edit_note, color: AppColors.iconPrimary),
      onPressed: onEdit,
    ),
    child: Column(
      spacing: 12,
      children: [for (final line in lines) CheckoutLineTile(line: line)],
    ),
  );
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({
    required this.controller,
    required this.applied,
    required this.error,
    required this.loading,
    required this.onApply,
    required this.onRemove,
  });

  final TextEditingController controller;

  /// Récapitulatif portant le code appliqué (nom, remise), `null` sinon.
  final CheckoutSummary? applied;
  final String? error;
  final bool loading;
  final VoidCallback onApply;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => _Section(
    title: 'Code promo',
    child: applied != null
        ? Row(
            children: [
              const Icon(Icons.sell_outlined, color: AppColors.iconSuccess),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Code « ${applied!.couponCode} » appliqué',
                      style: AppTypography.body1.copyWith(
                        color: AppColors.textSuccess,
                      ),
                    ),
                    Text(
                      [
                        if (applied!.discountLabel.isNotEmpty)
                          applied!.discountLabel,
                        applied!.couponFreeShipping
                            ? 'Livraison offerte'
                            : '- ${Formatters.price(applied!.discount)}',
                      ].join(' · '),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AppButton.tertiary(label: 'Retirer', onPressed: onRemove),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Expanded(
                child: AppTextField(
                  controller: controller,
                  hint: 'Votre code',
                  errorText: error,
                  suffix: const Icon(Icons.sell_outlined, size: 18),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => onApply(),
                ),
              ),
              SizedBox(
                width: 110,
                child: AppButton(
                  label: 'Appliquer',
                  isLoading: loading,
                  onPressed: loading ? null : onApply,
                ),
              ),
            ],
          ),
  );
}

class _AmountRow extends StatelessWidget {
  const _AmountRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Row(
    // Valeur collée au bord droit, quelle que soit la largeur du libellé.
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    spacing: 12,
    children: [
      Flexible(
        child: Text(
          label,
          style: AppTypography.body1.copyWith(color: AppColors.textSecondary),
        ),
      ),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: AppTypography.body1.copyWith(
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ),
    ],
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary, required this.free});

  final CheckoutSummary summary;
  final bool free;

  @override
  Widget build(BuildContext context) {
    final count = summary.itemCount;
    return _Section(
      title: 'Récapitulatif ($count article${count > 1 ? 's' : ''})',
      child: Column(
        spacing: 8,
        children: [
          _AmountRow(
            'Montant des articles',
            Formatters.price(summary.subtotal),
          ),
          _AmountRow(
            'Frais de livraison',
            free ? 'Offerte' : Formatters.price(summary.shippingFee),
            valueColor: free ? AppColors.textSuccess : null,
          ),
          _AmountRow('Taxe', Formatters.price(summary.tax)),
          if (summary.discount > 0)
            _AmountRow(
              summary.discountLabel.isEmpty
                  ? 'Remise'
                  : 'Remise (${summary.discountLabel})',
              '- ${Formatters.price(summary.discount)}',
              valueColor: AppColors.textError,
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: AppTypography.body1.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              PriceText(
                amount: summary.total,
                highlighted: true,
                style: AppTypography.header3.copyWith(
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeliveryPaymentCard extends StatelessWidget {
  const _DeliveryPaymentCard({
    required this.preview,
    required this.method,
    required this.onChangePayment,
  });

  final CheckoutPreview preview;
  final PaymentMethod? method;
  final VoidCallback onChangePayment;

  @override
  Widget build(BuildContext context) {
    final mode = preview.mode == DeliveryMode.stopdesk
        ? 'Stop-desk (Yalidine)'
        : 'Domicile (Yalidine)';
    return _Section(
      title: 'Livraison & paiement',
      trailing: AppButton.tertiary(
        label: 'Modifier',
        onPressed: onChangePayment,
      ),
      child: Column(
        spacing: 8,
        children: [
          _AmountRow('Mode', mode),
          if (preview.stopdeskName != null && preview.stopdeskName!.isNotEmpty)
            _AmountRow('Bureau', preview.stopdeskName!),
          _AmountRow(
            'Paiement',
            method?.summaryLabel ?? 'Aucun moyen disponible',
            valueColor: method == null ? AppColors.textError : null,
          ),
        ],
      ),
    );
  }
}

class _PoliciesCard extends StatelessWidget {
  const _PoliciesCard();

  // Résumés ; le texte complet est la page de contenu administrable.
  static const _returns =
      'Vous pouvez refuser le colis à la livraison s’il est endommagé ou non '
      'conforme. Contactez-nous sous 48 h après réception pour toute demande '
      'd’échange ou de remboursement.';
  static const _privacy =
      'Vos coordonnées servent uniquement à la confirmation et à la livraison '
      'de votre commande. Aucun paiement en ligne n’est demandé dans '
      'l’application.';

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        _Policy(
          title: 'Politique de retour et de remboursement',
          text: _returns,
          slug: 'return-refund-policy',
        ),
        _Policy(
          title: 'Sécurité et confidentialité',
          text: _privacy,
          slug: 'safety-privacy',
        ),
      ],
    ),
  );
}

class _Policy extends StatelessWidget {
  const _Policy({required this.title, required this.text, required this.slug});

  final String title;
  final String text;

  /// Page de contenu complète (Module 9).
  final String slug;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
    child: ExpansionTile(
      title: Text(
        title,
        style: AppTypography.body1Medium.copyWith(color: AppColors.textPrimary),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: AppTypography.body1.copyWith(color: AppColors.textSecondary),
        ),
        ContentPageLink(slug: slug),
      ],
    ),
  );
}
