import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/selectable_chip.dart';
import '../../domain/tryon_entities.dart';
import '../../domain/tryon_selection.dart';
import '../providers/tryon_providers.dart';
import '../widgets/tryon_candidate_tile.dart';
import '../widgets/tryon_preview.dart';
import '../widgets/tryon_report_sheet.dart';

/// Essayage virtuel (Module 15) : les articles essayables du panier sont
/// posés sur un mannequin vitrine de l'âge choisi et rendus par l'IA.
///
/// Les articles viennent du panier, fournis par le routeur (la feature
/// n'importe pas la présentation du panier).
class TryOnScreen extends ConsumerWidget {
  const TryOnScreen({
    super.key,
    required this.candidates,
    this.preselected = const {},
    this.onBackToCart,
  });

  /// Articles essayables du panier ; `null` pendant son chargement.
  final List<TryOnCandidate>? candidates;

  /// Articles cochés dans le panier (sélection de départ).
  final Set<String> preselected;
  final VoidCallback? onBackToCart;

  static const title = 'Essayage virtuel';
  static const unavailableMessage =
      "L'essayage virtuel est momentanément indisponible.";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final candidates = this.candidates;
    final config = ref.watch(tryOnConfigProvider);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(title),
        leading: context.canPop()
            ? IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: context.pop,
              )
            : null,
      ),
      body: candidates == null
          ? const Loader()
          : config.when(
              loading: () => const Loader(),
              error: (error, _) => ErrorState.fromError(
                error,
                onRetry: () => ref.invalidate(tryOnConfigProvider),
              ),
              data: (config) {
                if (!config.enabled || config.mannequins.isEmpty) {
                  return const EmptyState(
                    icon: Icons.checkroom_outlined,
                    title: unavailableMessage,
                    message: 'Revenez un peu plus tard.',
                  );
                }
                if (candidates.isEmpty) {
                  return EmptyState(
                    icon: Icons.checkroom_outlined,
                    title: 'Aucun article à essayer',
                    message:
                        'Ajoutez au panier un haut, un bas, une robe, une veste '
                        'ou des chaussures pour les essayer sur un mannequin.',
                    actionLabel: onBackToCart == null
                        ? null
                        : 'Retour au panier',
                    onAction: onBackToCart,
                  );
                }
                return _TryOnBody(
                  config: config,
                  candidates: candidates,
                  preselected: preselected,
                );
              },
            ),
    );
  }
}

class _TryOnBody extends ConsumerWidget {
  const _TryOnBody({
    required this.config,
    required this.candidates,
    required this.preselected,
  });

  final TryOnConfig config;
  final List<TryOnCandidate> candidates;
  final Set<String> preselected;

  /// Sélection de départ : articles cochés dans le panier, sinon tous.
  Map<String, TryOnSlot> _initialSelection() {
    final checked = candidates.where((c) => preselected.contains(c.productId));
    return TryOnSelection.initial(
      checked.isEmpty ? candidates : checked,
      maxItems: config.maxItems,
    );
  }

  Future<void> _report(
    BuildContext context,
    TryOnController controller,
    TryOnResult? result,
  ) async {
    if (result == null) return;
    final sent = await showTryOnReportSheet(context, resultId: result.id);
    if (sent && context.mounted) controller.markReported(result.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tryOnControllerProvider);
    final controller = ref.read(tryOnControllerProvider.notifier);
    final available = {for (final c in candidates) c.productId};
    // Un article retiré du panier entre-temps sort de la tenue.
    final selection = Map.of(state.selection ?? _initialSelection())
      ..removeWhere((id, _) => !available.contains(id));
    final mannequin =
        config.mannequin(state.mannequin) ??
        config.mannequin(config.defaultMannequin) ??
        config.mannequins.first;
    final quota = state.quota ?? config.quota;
    final busy = state.isBusy;
    final showResult = state.phase == TryOnPhase.done;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: TryOnPreview(
                    mannequinUrl: mannequin.imageUrl,
                    resultUrl: showResult ? state.result?.imageUrl : null,
                    busy: busy,
                    reported: state.result?.reported ?? false,
                    onReport: () => _report(context, controller, state.result),
                  ),
                ),
              ),
              if (state.phase == TryOnPhase.failed &&
                  state.errorMessage != null) ...[
                const SizedBox(height: 12),
                AppAlert.error(message: state.errorMessage!),
              ],
              const SizedBox(height: 20),
              Text('Âge du mannequin', style: AppTypography.body1Bold),
              const SizedBox(height: 8),
              // Pendant un rendu : puces figées sans le style « barré » des
              // options indisponibles.
              IgnorePointer(
                ignoring: busy,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in config.mannequins)
                      SelectableChip(
                        label: m.label,
                        selected: m.ageRange == mannequin.ageRange,
                        onTap: () => controller.selectMannequin(
                          m.ageRange,
                          selection: selection,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Articles du panier',
                      style: AppTypography.body1Bold,
                    ),
                  ),
                  Text(
                    '${selection.length}/${config.maxItems}',
                    style: AppTypography.body2Medium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Un article par type. Une robe ou un pyjama remplace le haut '
                'et le bas.',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              for (final candidate in candidates) ...[
                TryOnCandidateTile(
                  candidate: candidate,
                  selected: selection.containsKey(candidate.productId),
                  enabled: !busy,
                  onTap: () => controller.toggle(
                    candidate,
                    selection: selection,
                    mannequin: mannequin.ageRange,
                    maxItems: config.maxItems,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
              const _Disclaimer(),
            ],
          ),
        ),
        _ActionBar(
          quota: quota,
          busy: busy,
          retry: state.phase == TryOnPhase.failed,
          onGenerate: selection.isEmpty || showResult
              ? null
              : () => controller.generate(
                  selection: selection,
                  mannequin: mannequin.ageRange,
                ),
        ),
      ],
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.info_outline, size: 16, color: AppColors.iconSecondary),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          'Image générée par intelligence artificielle, à titre indicatif : '
          'la coupe, la taille et les couleurs réelles peuvent varier.',
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
      ),
    ],
  );
}

/// Barre basse : essais restants + « Voir le rendu ».
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.quota,
    required this.busy,
    required this.retry,
    required this.onGenerate,
  });

  final TryOnQuota? quota;
  final bool busy;
  final bool retry;
  final VoidCallback? onGenerate;

  static String quotaLabel(TryOnQuota quota) => switch (quota.remaining) {
    <= 0 =>
      "Plus d'essai disponible aujourd'hui. Les tenues déjà générées "
          'restent consultables.',
    1 => "1 essai restant aujourd'hui",
    final n => "$n essais restants aujourd'hui",
  };

  @override
  Widget build(BuildContext context) => DecoratedBox(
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
            if (quota != null) ...[
              Text(
                quotaLabel(quota!),
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: quota!.remaining <= 0
                      ? AppColors.textError
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
            ],
            AppButton(
              label: retry ? 'Réessayer' : 'Voir le rendu',
              icon: Icons.auto_awesome,
              isLoading: busy,
              onPressed: onGenerate,
            ),
          ],
        ),
      ),
    ),
  );
}
