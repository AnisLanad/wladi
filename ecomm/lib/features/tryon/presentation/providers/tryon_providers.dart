import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../data/tryon_repository_impl.dart';
import '../../domain/tryon_entities.dart';
import '../../domain/tryon_selection.dart';

part 'tryon_providers.freezed.dart';

/// Réglages de l'écran d'essayage (mannequins, quota), relus à chaque
/// ouverture.
final tryOnConfigProvider = FutureProvider.autoDispose<TryOnConfig>(
  (ref) => ref.watch(tryOnRepositoryProvider).config(),
);

/// Fonction activée par l'administrateur (bouton du panier) ; `false` tant
/// que la réponse n'est pas arrivée ou en cas d'erreur.
final tryOnEnabledProvider = FutureProvider.autoDispose<bool>(
  (ref) async => (await ref.watch(tryOnRepositoryProvider).config()).enabled,
);

/// Rythme du suivi d'un rendu en file d'attente (rendu FLUX : 6–10 s).
class TryOnPolling {
  const TryOnPolling({
    this.interval = const Duration(milliseconds: 2500),
    this.timeout = const Duration(seconds: 150),
  });

  final Duration interval;

  /// Au-delà, l'écran rend la main (le rendu continue côté serveur et sera
  /// servi depuis le cache, sans décompte, au prochain essai).
  final Duration timeout;
}

final tryOnPollingProvider = Provider<TryOnPolling>(
  (ref) => const TryOnPolling(),
);

enum TryOnPhase { idle, submitting, waiting, done, failed }

@freezed
abstract class TryOnState with _$TryOnState {
  const factory TryOnState({
    /// `null` tant que le client n'a rien modifié : l'écran part des
    /// articles cochés dans le panier.
    Map<String, TryOnSlot>? selection,

    /// `null` : mannequin par défaut des réglages (âge du premier enfant).
    String? mannequin,
    @Default(TryOnPhase.idle) TryOnPhase phase,

    /// Rendu affiché (phase `done`) ou en cours (phase `waiting`).
    TryOnResult? result,
    String? errorMessage,
    String? errorCode,

    /// Quota renvoyé par la dernière demande ; `null` : celui des réglages.
    TryOnQuota? quota,
  }) = _TryOnState;

  const TryOnState._();

  bool get isBusy =>
      phase == TryOnPhase.submitting || phase == TryOnPhase.waiting;
}

/// Composition de la tenue, demande du rendu et suivi jusqu'à l'image.
///
/// Les rendus réussis sont gardés en mémoire par combinaison : revenir à une
/// tenue déjà vue l'affiche sans nouvel appel.
class TryOnController extends AutoDisposeNotifier<TryOnState> {
  static const timeoutMessage =
      'Le rendu prend plus de temps que prévu. Réessayez dans un instant : '
      'il sera peut-être prêt.';
  static const defaultErrorMessage =
      "Le rendu n'a pas pu être généré. Réessayez dans un instant.";

  final _rendered = <String, TryOnResult>{};
  var _run = 0;
  var _disposed = false;

  @override
  TryOnState build() {
    ref.onDispose(() => _disposed = true);
    return const TryOnState();
  }

  void selectMannequin(
    String ageRange, {
    required Map<String, TryOnSlot> selection,
  }) {
    if (state.isBusy) return;
    _show(mannequin: ageRange, selection: selection);
  }

  void toggle(
    TryOnCandidate candidate, {
    required Map<String, TryOnSlot> selection,
    required String mannequin,
    int maxItems = TryOnSelection.maxItems,
  }) {
    if (state.isBusy) return;
    _show(
      mannequin: mannequin,
      selection: TryOnSelection.toggle(
        selection,
        candidate,
        maxItems: maxItems,
      ),
    );
  }

  Future<void> generate({
    required Map<String, TryOnSlot> selection,
    required String mannequin,
  }) async {
    if (state.isBusy || selection.isEmpty) return;
    final run = ++_run;
    final ids = selection.keys.toList();
    final key = TryOnSelection.key(mannequin, ids);
    final repository = ref.read(tryOnRepositoryProvider);
    state = state.copyWith(
      selection: selection,
      mannequin: mannequin,
      phase: TryOnPhase.submitting,
      result: null,
      errorMessage: null,
      errorCode: null,
    );
    try {
      final created = await repository.create(
        productIds: ids,
        mannequin: mannequin,
      );
      if (!_isCurrent(run)) return;
      state = state.copyWith(quota: created.quota ?? state.quota);
      final result = created.status.isFinal
          ? created
          : await _poll(run, created);
      if (result == null || !_isCurrent(run)) return;
      _finish(key, result);
    } on Failure catch (failure) {
      if (!_isCurrent(run)) return;
      final quotaExceeded = failure.code == 'TRYON_QUOTA_EXCEEDED';
      state = state.copyWith(
        phase: TryOnPhase.failed,
        errorMessage: failure.message,
        errorCode: failure.code,
        quota: quotaExceeded ? null : state.quota,
      );
      // Quota à jour (0 restant) relu depuis l'API.
      if (quotaExceeded) ref.invalidate(tryOnConfigProvider);
    }
  }

  /// Suit un rendu `pending` jusqu'à son état final ; `null` si l'écran a
  /// été quitté ou une autre demande lancée entre-temps.
  Future<TryOnResult?> _poll(int run, TryOnResult pending) async {
    state = state.copyWith(phase: TryOnPhase.waiting, result: pending);
    final polling = ref.read(tryOnPollingProvider);
    final repository = ref.read(tryOnRepositoryProvider);
    final attempts =
        (polling.timeout.inMilliseconds / polling.interval.inMilliseconds)
            .ceil();
    for (var attempt = 0; attempt < attempts; attempt++) {
      await Future<void>.delayed(polling.interval);
      if (!_isCurrent(run)) return null;
      try {
        final result = await repository.result(pending.id);
        if (!_isCurrent(run)) return null;
        if (result.status.isFinal) return result;
      } on Failure catch (failure) {
        // Réseau instable ou serveur momentanément indisponible : on continue
        // jusqu'au délai ; les autres erreurs (404, session) sont définitives.
        final transient =
            failure is NetworkFailure ||
            failure is TimeoutFailure ||
            failure is ServerFailure ||
            failure is TooManyRequestsFailure;
        if (!transient) rethrow;
      }
    }
    return pending.copyWith(
      status: TryOnStatus.failed,
      errorCode: 'TRYON_TIMEOUT',
      errorMessage: timeoutMessage,
    );
  }

  void _finish(String key, TryOnResult result) {
    if (result.status == TryOnStatus.succeeded && result.imageUrl != null) {
      _rendered[key] = result;
      state = state.copyWith(phase: TryOnPhase.done, result: result);
      return;
    }
    state = state.copyWith(
      phase: TryOnPhase.failed,
      result: result,
      errorMessage: result.errorMessage ?? defaultErrorMessage,
      errorCode: result.errorCode,
      // Un rendu en échec n'est pas décompté : quota relu depuis l'API.
      quota: null,
    );
    ref.invalidate(tryOnConfigProvider);
  }

  /// L'image [resultId] vient d'être signalée : état gardé aussi pour les
  /// rendus déjà vus.
  void markReported(String resultId) {
    _rendered.updateAll(
      (_, result) =>
          result.id == resultId ? result.copyWith(reported: true) : result,
    );
    final current = state.result;
    if (current?.id == resultId) {
      state = state.copyWith(result: current!.copyWith(reported: true));
    }
  }

  /// Nouvelle tenue ou nouveau mannequin : rendu déjà vu, sinon mannequin nu.
  void _show({
    required String mannequin,
    required Map<String, TryOnSlot> selection,
  }) {
    final cached = _rendered[TryOnSelection.key(mannequin, selection.keys)];
    state = state.copyWith(
      mannequin: mannequin,
      selection: selection,
      phase: cached == null ? TryOnPhase.idle : TryOnPhase.done,
      result: cached,
      errorMessage: null,
      errorCode: null,
    );
  }

  bool _isCurrent(int run) => !_disposed && run == _run;
}

/// Envoi du signalement d'une image : `data(null)` au repos, `loading`, ou
/// `error(Failure)` affichée dans la feuille.
class TryOnReportController extends AutoDisposeNotifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// `true` si le signalement est enregistré.
  Future<bool> submit(
    String resultId, {
    required TryOnReportReason reason,
    String comment = '',
  }) async {
    if (state.isLoading) return false;
    // L'écran peut être quitté pendant l'envoi.
    final link = ref.keepAlive();
    state = const AsyncLoading();
    try {
      await ref
          .read(tryOnRepositoryProvider)
          .report(resultId, reason: reason, comment: comment);
      state = const AsyncData(null);
      return true;
    } on Failure catch (failure, stack) {
      state = AsyncError(failure, stack);
      return false;
    } finally {
      link.close();
    }
  }
}

final tryOnReportControllerProvider =
    NotifierProvider.autoDispose<TryOnReportController, AsyncValue<void>>(
      TryOnReportController.new,
    );

final tryOnControllerProvider =
    NotifierProvider.autoDispose<TryOnController, TryOnState>(
      TryOnController.new,
    );
