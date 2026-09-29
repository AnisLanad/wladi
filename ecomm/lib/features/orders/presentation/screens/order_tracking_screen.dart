import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_divider.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/price_text.dart';
import '../../domain/order_entities.dart';
import '../providers/orders_providers.dart';
import '../widgets/order_status_chip.dart';
import '../widgets/order_timeline.dart';
import '../widgets/review_lines_sheet.dart';

/// Suivi d'une commande (Figma 32 « Order tracking »).
///
/// L'annulation (pop-up motif de la feature `checkout`) et l'envoi du reçu
/// sont injectés par le routeur.
class OrderTrackingScreen extends ConsumerStatefulWidget {
  const OrderTrackingScreen({
    super.key,
    required this.orderId,
    this.onCancel,
    this.onUploadReceipt,
    this.onReordered,
    this.onWriteReview,
  });

  final String orderId;

  /// Ouvre la pop-up d'annulation ; `true` si la commande a été annulée.
  final Future<bool> Function(OrderDetail order)? onCancel;
  final VoidCallback? onUploadReceipt;

  /// Après « Commander à nouveau » (ouverture du panier).
  final VoidCallback? onReordered;

  /// Ouvre « Rédiger un avis » pour un article livré (feature `reviews`).
  final Future<void> Function(OrderLine line)? onWriteReview;

  @override
  ConsumerState<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  bool _reordering = false;

  Future<void> _refresh() =>
      ref.refresh(orderDetailProvider(widget.orderId).future);

  Future<void> _reorder() async {
    setState(() => _reordering = true);
    try {
      final result = await ref.read(reorderProvider)(widget.orderId);
      if (!mounted) return;
      final skipped = result.skipped.isEmpty
          ? ''
          : ' Indisponible(s) : ${result.skipped.join(', ')}.';
      showAppSnackBar(
        context,
        '${result.addedCount} article(s) ajouté(s) au panier.$skipped',
      );
      widget.onReordered?.call();
    } catch (error) {
      if (mounted) showAppSnackBar(context, mapToFailure(error).message);
    } finally {
      if (mounted) setState(() => _reordering = false);
    }
  }

  /// « Laisser un avis » : un seul produit notable → avis direct ; sinon
  /// choix de l'article (avec l'état de l'avis déjà donné).
  Future<void> _review(OrderDetail order) async {
    final onWrite = widget.onWriteReview;
    if (onWrite == null) return;
    final lines = order.reviewableLines;
    if (lines.isEmpty) {
      showAppSnackBar(context, 'Ces produits ne sont plus disponibles.');
      return;
    }
    final line = lines.length == 1
        ? lines.single
        : await showReviewLinesSheet(context, lines);
    if (line != null && mounted) await onWrite(line);
  }

  Future<void> _cancel(OrderDetail order) async {
    final cancelled = await widget.onCancel?.call(order) ?? false;
    if (cancelled) ref.invalidate(orderDetailProvider(widget.orderId));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(orderDetailProvider(widget.orderId));
    return Scaffold(
      appBar: AppBar(title: const Text('Suivi de commande')),
      body: async.when(
        skipLoadingOnRefresh: true,
        loading: () => const Loader(),
        error: (error, _) => ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(orderDetailProvider(widget.orderId)),
        ),
        data: (order) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
            children: [
              _HeaderCard(order: order),
              if (order.awaitingCall) ...[
                const SizedBox(height: 12),
                _CallBanner(order: order),
              ],
              if (order.isCancelled) ...[
                const SizedBox(height: 12),
                AppAlert.error(
                  message: order.cancelReasonLabel.isEmpty
                      ? 'Cette commande a été annulée.'
                      : 'Commande annulée : ${order.cancelReasonLabel}.',
                ),
              ],
              if (order.canSubmitReceipt && widget.onUploadReceipt != null) ...[
                const SizedBox(height: 12),
                AppAlert.warning(
                  title: 'Paiement en attente',
                  message:
                      'Envoyez votre reçu de paiement pour que la commande '
                      'soit préparée.',
                ),
                const SizedBox(height: 8),
                AppButton.secondary(
                  label: 'Envoyer mon reçu',
                  icon: Icons.upload_file,
                  onPressed: widget.onUploadReceipt,
                ),
              ],
              const SizedBox(height: 20),
              _Section(
                title: 'Progression',
                child: OrderTimeline(steps: order.timeline),
              ),
              const SizedBox(height: 20),
              _Section(
                title: 'Articles',
                child: Column(
                  spacing: 12,
                  children: [
                    for (final line in order.items) _LineTile(line: line),
                    const AppDivider(),
                    _TotalRow(label: 'Sous-total', amount: order.subtotal),
                    _TotalRow(label: 'Livraison', amount: order.shippingFee),
                    if (order.discount > 0)
                      _TotalRow(
                        label: order.discountLabel.isEmpty
                            ? 'Remise'
                            : 'Remise (${order.discountLabel})',
                        amount: -order.discount,
                      ),
                    _TotalRow(label: 'Total', amount: order.total, bold: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _Section(
                title: 'Adresse de livraison',
                child: _ShippingBlock(shipping: order.shipping),
              ),
              const SizedBox(height: 24),
              _Actions(
                order: order,
                reordering: _reordering,
                onCancel: widget.onCancel == null ? null : () => _cancel(order),
                onReorder: _reorder,
                onReview: widget.onWriteReview == null
                    ? null
                    : () => _review(order),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          title,
          style: AppTypography.body1Medium.copyWith(
            color: AppColors.textPrimary,
            fontSize: 16,
          ),
        ),
        child,
      ],
    ),
  );
}

/// En-tête : numéro de commande + statut, suivi Yalidine + lien.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.order});

  final OrderDetail order;

  Future<void> _openTracking(BuildContext context) async {
    final url = Uri.tryParse(order.trackingUrl ?? '');
    final opened =
        url != null &&
        await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      showAppSnackBar(context, 'Impossible d’ouvrir le suivi Yalidine.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final (_, statusColor) = OrderStatusChip.colors(order.status);
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        spacing: 12,
        children: [
          _LabeledRow(
            label: 'Numéro de commande',
            value: order.number,
            trailing: Text(
              order.status.label,
              style: AppTypography.body1Medium.copyWith(
                color: statusColor,
                fontSize: 16,
              ),
            ),
          ),
          if (order.trackingNumber.isNotEmpty) ...[
            const AppDivider(),
            _LabeledRow(
              label: 'N° suivi Yalidine',
              value: order.trackingNumber,
              trailing: order.trackingUrl == null
                  ? null
                  : InkWell(
                      onTap: () => _openTracking(context),
                      child: Text(
                        'Ouvrir Yalidine →',
                        style: AppTypography.body1Medium.copyWith(
                          color: AppColors.textMain,
                          fontSize: 16,
                        ),
                      ),
                    ),
            ),
            if (order.carrierStatus.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Dernier statut Yalidine : ${order.carrierStatus}',
                  style: AppTypography.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _LabeledRow extends StatelessWidget {
  const _LabeledRow({required this.label, required this.value, this.trailing});

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
            SelectableText(
              value,
              style: AppTypography.body1Medium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      ?trailing,
    ],
  );
}

/// « Nous allons vous appeler pour confirmer » / « Rappel demandé le … ».
class _CallBanner extends StatelessWidget {
  const _CallBanner({required this.order});

  final OrderDetail order;

  @override
  Widget build(BuildContext context) {
    final callback = order.callbackAt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgMainSubtle,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: AppColors.borderMain),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: 12,
          children: [
            const Icon(Icons.phone_in_talk_outlined, color: AppColors.iconMain),
            Expanded(
              child: Text(
                callback != null
                    ? 'Rappel demandé le ${Formatters.dateTimeFull(callback)}. '
                          'Notre équipe vous appellera pour confirmer votre '
                          'commande.'
                    : 'Nous allons vous appeler pour confirmer votre commande.',
                style: AppTypography.body1.copyWith(color: AppColors.textMain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Article (component « cart cards » sans stepper).
class _LineTile extends StatelessWidget {
  const _LineTile({required this.line});

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    final details = <(String, String)>[
      if (line.size != null && line.size!.isNotEmpty) ('Taille', line.size!),
      if (line.color != null && line.color!.isNotEmpty)
        ('Couleur', line.color!),
      ('Quantité', '×${line.quantity}'),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 16,
      children: [
        SizedBox(
          width: 82,
          height: 97,
          child: AppNetworkImage(
            url: line.image,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              if (line.category.isNotEmpty)
                Text(
                  line.category,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              Text(
                line.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body1Medium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              for (final (label, value) in details)
                Text.rich(
                  TextSpan(
                    text: '$label : ',
                    children: [
                      TextSpan(
                        text: value,
                        style: const TextStyle(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                  style: AppTypography.body1.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        PriceText(amount: line.lineTotal, style: AppTypography.header3),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.amount,
    this.bold = false,
  });

  final String label;
  final double amount;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = (bold ? AppTypography.body1Bold : AppTypography.body1)
        .copyWith(
          color: bold ? AppColors.textPrimary : AppColors.textSecondary,
        );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(Formatters.price(amount), style: style),
      ],
    );
  }
}

class _ShippingBlock extends StatelessWidget {
  const _ShippingBlock({required this.shipping});

  final OrderShipping shipping;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Text.rich(
        TextSpan(
          text: shipping.fullName,
          children: [
            if (shipping.phone.isNotEmpty)
              TextSpan(
                text: '  •  ${shipping.phone}',
                style: AppTypography.caption,
              ),
          ],
        ),
        style: AppTypography.body1.copyWith(color: AppColors.textPrimary),
      ),
      Text(
        shipping.line,
        style: AppTypography.body1.copyWith(color: AppColors.textSecondary),
      ),
      if (shipping.modeLabel.isNotEmpty)
        Text(
          shipping.stopdeskName != null
              ? '${shipping.modeLabel} · ${shipping.stopdeskName}'
              : shipping.modeLabel,
          style: AppTypography.body2.copyWith(color: AppColors.textTertiary),
        ),
    ],
  );
}

/// Boutons : Annuler (si autorisé), Commander à nouveau, Laisser un avis.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.order,
    required this.reordering,
    required this.onCancel,
    required this.onReorder,
    this.onReview,
  });

  final OrderDetail order;
  final bool reordering;
  final VoidCallback? onCancel;
  final VoidCallback onReorder;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      if (order.canReview && onReview != null)
        AppButton(
          key: const Key('order-review'),
          label: order.hasPendingReviews
              ? 'Laisser un avis'
              : 'Voir / modifier mes avis',
          icon: Icons.star_outline,
          onPressed: onReview,
        ),
      AppButton.secondary(
        label: 'Commander à nouveau',
        icon: Icons.replay,
        isLoading: reordering,
        onPressed: reordering ? null : onReorder,
      ),
      if (order.canCancel && onCancel != null)
        AppButton.tertiary(label: 'Annuler la commande', onPressed: onCancel),
    ],
  );
}
