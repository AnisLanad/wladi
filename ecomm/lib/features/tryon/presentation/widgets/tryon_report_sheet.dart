import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/tryon_entities.dart';
import '../providers/tryon_providers.dart';

/// Feuille « Signaler cette image » (règle Google Play sur les contenus générés
/// par IA) : motif, précision facultative, envoi sans quitter l'app. Renvoie
/// `true` si le signalement est enregistré.
Future<bool> showTryOnReportSheet(
  BuildContext context, {
  required String resultId,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.bgSurface,
    builder: (_) => TryOnReportSheet(resultId: resultId),
  );
  if (sent == true && context.mounted) {
    showAppSnackBar(
      context,
      'Merci, votre signalement a été envoyé à notre équipe.',
    );
  }
  return sent ?? false;
}

class TryOnReportSheet extends ConsumerStatefulWidget {
  const TryOnReportSheet({super.key, required this.resultId});

  final String resultId;

  /// Limite de l'API.
  static const maxCommentLength = 500;

  @override
  ConsumerState<TryOnReportSheet> createState() => _TryOnReportSheetState();
}

class _TryOnReportSheetState extends ConsumerState<TryOnReportSheet> {
  // Saisie en cours uniquement ; l'envoi est dans `TryOnReportController`.
  final _comment = TextEditingController();
  TryOnReportReason? _reason;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send(TryOnReportReason reason) async {
    FocusScope.of(context).unfocus();
    final sent = await ref
        .read(tryOnReportControllerProvider.notifier)
        .submit(widget.resultId, reason: reason, comment: _comment.text);
    if (sent && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tryOnReportControllerProvider);
    final busy = state.isLoading;
    final error = state.error;
    final reason = _reason;
    return SafeArea(
      top: false,
      child: Padding(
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
              Text(
                'Signaler cette image',
                style: AppTypography.header2.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                "Elle a été générée par intelligence artificielle. Quel est le "
                'problème ?',
                style: AppTypography.body1.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (error is Failure) AppAlert.error(message: error.message),
              RadioGroup<TryOnReportReason>(
                groupValue: reason,
                onChanged: (value) {
                  if (!busy) setState(() => _reason = value);
                },
                child: Column(
                  children: [
                    for (final value in TryOnReportReason.values)
                      RadioListTile<TryOnReportReason>(
                        value: value,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.textMain,
                        title: Text(value.label, style: AppTypography.body1),
                      ),
                  ],
                ),
              ),
              AppTextField(
                controller: _comment,
                label: 'Commentaire (facultatif)',
                enabled: !busy,
                maxLines: 3,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    TryOnReportSheet.maxCommentLength,
                  ),
                ],
              ),
              AppButton(
                label: 'Envoyer le signalement',
                isLoading: busy,
                onPressed: reason == null ? null : () => _send(reason),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
