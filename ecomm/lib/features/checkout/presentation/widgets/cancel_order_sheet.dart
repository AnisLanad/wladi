import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/checkout_entities.dart';
import '../providers/checkout_providers.dart';

/// Pop-up « Annuler la commande » (to-do Figma « cancel order + pop up of
/// why + confirmation ») : motif obligatoire, précision libre, confirmation.
/// Retourne la commande annulée, ou `null` si le client renonce.
Future<PlacedOrder?> showCancelOrderSheet(
  BuildContext context,
  PlacedOrder order,
) async {
  final cancelled = await showModalBottomSheet<PlacedOrder>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.bgSurface,
    builder: (_) => CancelOrderSheet(order: order),
  );
  if (cancelled != null && context.mounted) {
    showAppSnackBar(
      context,
      'Votre commande ${cancelled.number} a été annulée.',
    );
  }
  return cancelled;
}

class CancelOrderSheet extends ConsumerStatefulWidget {
  const CancelOrderSheet({super.key, required this.order});

  final PlacedOrder order;

  @override
  ConsumerState<CancelOrderSheet> createState() => _CancelOrderSheetState();
}

class _CancelOrderSheetState extends ConsumerState<CancelOrderSheet> {
  final _note = TextEditingController();
  String? _reason;
  String? _noteError;
  String? _error;
  bool _confirming = false;
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _next() {
    if (_reason == 'other' && _note.text.trim().isEmpty) {
      setState(() => _noteError = 'Précisez la raison de l’annulation.');
      return;
    }
    setState(() {
      _noteError = null;
      _confirming = true;
    });
  }

  Future<void> _cancel() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final order = await ref
          .read(orderActionsProvider)
          .cancel(widget.order.id, reason: _reason!, note: _note.text.trim());
      if (mounted) Navigator.of(context).pop(order);
    } on Failure catch (failure) {
      if (mounted) {
        setState(() {
          _error = failure.message;
          _sending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = Text(
      _confirming ? 'Confirmer l’annulation ?' : 'Pourquoi annuler ?',
      style: AppTypography.header2.copyWith(color: AppColors.textPrimary),
    );
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            title,
            if (_error != null) AppAlert.error(message: _error!),
            if (!_confirming) ...[
              RadioGroup<String>(
                groupValue: _reason,
                onChanged: (value) => setState(() => _reason = value),
                child: Column(
                  children: [
                    for (final entry in cancelReasons.entries)
                      RadioListTile<String>(
                        value: entry.key,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.textMain,
                        title: Text(entry.value, style: AppTypography.body1),
                      ),
                  ],
                ),
              ),
              AppTextField(
                controller: _note,
                label: _reason == 'other'
                    ? 'Précisez'
                    : 'Commentaire (facultatif)',
                isRequired: _reason == 'other',
                maxLines: 3,
                errorText: _noteError,
              ),
              AppButton(
                label: 'Continuer',
                onPressed: _reason == null ? null : _next,
              ),
              AppButton.secondary(
                label: 'Garder ma commande',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ] else ...[
              Text(
                'La commande ${widget.order.number} sera annulée. '
                'Motif : ${cancelReasons[_reason]}.',
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              AppButton(
                label: 'Oui, annuler la commande',
                isLoading: _sending,
                onPressed: _sending ? null : _cancel,
              ),
              AppButton.secondary(
                label: 'Retour',
                onPressed: _sending
                    ? null
                    : () => setState(() => _confirming = false),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
