import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/media/photo_picker.dart';
import '../../data/image_search_repository_impl.dart';
import '../../domain/image_search.dart';

part 'image_search_providers.freezed.dart';

/// Réglages de l'écran (quota du jour), relus à chaque ouverture.
final imageSearchConfigProvider = FutureProvider.autoDispose<ImageSearchConfig>(
  (ref) => ref.watch(imageSearchRepositoryProvider).getConfig(),
);

/// Icône appareil photo de la barre de recherche : affichée seulement si la
/// fonction est activée (et le catalogue indexé) ; `false` tant que la
/// réponse n'est pas arrivée ou en cas d'erreur.
final imageSearchEnabledProvider = FutureProvider.autoDispose<bool>(
  (ref) async =>
      (await ref.watch(imageSearchRepositoryProvider).getConfig()).enabled,
);

enum ImageSearchPhase { idle, searching, done, failed }

@freezed
abstract class ImageSearchState with _$ImageSearchState {
  const factory ImageSearchState({
    /// Dernière photo choisie (aperçu et « Réessayer »).
    PickedPhoto? photo,
    @Default(ImageSearchPhase.idle) ImageSearchPhase phase,
    ImageSearchResult? result,
    String? errorMessage,
    String? errorCode,

    /// Quota renvoyé par la dernière recherche ; `null` : celui des réglages.
    ImageSearchQuota? quota,
  }) = _ImageSearchState;

  const ImageSearchState._();

  bool get isBusy => phase == ImageSearchPhase.searching;

  /// Renvoyer la même photo a un sens (réseau, serveur momentanément
  /// indisponible) ; pas après un refus définitif (photo illisible, quota,
  /// fonction désactivée, accès aux photos refusé).
  bool get canRetry =>
      phase == ImageSearchPhase.failed &&
      photo != null &&
      !ImageSearchController.finalErrors.contains(errorCode);
}

/// Choix de la photo, envoi et affichage des articles ressemblants.
class ImageSearchController extends AutoDisposeNotifier<ImageSearchState> {
  static const accessDeniedCode = 'PHOTO_ACCESS_DENIED';
  static const invalidPhotoCode = 'IMAGE_SEARCH_INVALID_PHOTO';
  static const quotaExceededCode = 'IMAGE_SEARCH_QUOTA_EXCEEDED';
  static const disabledCode = 'IMAGE_SEARCH_DISABLED';
  static const defaultErrorMessage =
      "La photo n'a pas pu être analysée. Réessayez dans un instant.";
  static const pickerErrorMessage =
      "La photo n'a pas pu être ouverte. Essayez-en une autre.";

  /// Erreurs pour lesquelles renvoyer la même photo ne sert à rien.
  static const finalErrors = <String?>{
    accessDeniedCode,
    invalidPhotoCode,
    quotaExceededCode,
    disabledCode,
    'IMAGE_SEARCH_REJECTED',
    'IMAGE_SEARCH_BUDGET_EXHAUSTED',
  };

  var _run = 0;
  var _disposed = false;

  @override
  ImageSearchState build() {
    ref.onDispose(() => _disposed = true);
    return const ImageSearchState();
  }

  /// Ouvre l'appareil photo ou la galerie puis lance la recherche ; ne fait
  /// rien si l'utilisateur annule.
  Future<void> pickAndSearch(PhotoSource source) async {
    if (state.isBusy) return;
    final run = ++_run;
    final PickedPhoto? photo;
    try {
      photo = await ref.read(photoPickerProvider).pick(source);
    } on PhotoAccessDenied catch (denied) {
      if (!_isCurrent(run)) return;
      _fail(denied.message, accessDeniedCode);
      return;
    } catch (_) {
      if (!_isCurrent(run)) return;
      _fail(pickerErrorMessage, invalidPhotoCode);
      return;
    }
    if (photo == null || !_isCurrent(run)) return;
    await _search(run, photo);
  }

  /// Relance la recherche avec la dernière photo.
  Future<void> retry() async {
    final photo = state.photo;
    if (state.isBusy || photo == null) return;
    await _search(++_run, photo);
  }

  Future<void> _search(int run, PickedPhoto photo) async {
    state = state.copyWith(
      photo: photo,
      phase: ImageSearchPhase.searching,
      result: null,
      errorMessage: null,
      errorCode: null,
    );
    try {
      final result = await ref
          .read(imageSearchRepositoryProvider)
          .search(photo.bytes, filename: photo.name);
      if (!_isCurrent(run)) return;
      state = state.copyWith(
        phase: ImageSearchPhase.done,
        result: result,
        quota: result.quota ?? state.quota,
      );
    } catch (error) {
      if (!_isCurrent(run)) return;
      // Toute erreur (réponse illisible comprise) rend la main à l'écran.
      final failure = mapToFailure(error);
      if (failure is ValidationFailure) {
        // Photo trop lourde, illisible ou format non pris en charge.
        _fail(failure.errorFor('image') ?? failure.message, invalidPhotoCode);
        return;
      }
      final quotaExceeded = failure.code == quotaExceededCode;
      final disabled = failure.code == disabledCode;
      _fail(
        failure.message.isEmpty ? defaultErrorMessage : failure.message,
        failure.code,
        clearQuota: quotaExceeded,
      );
      // Quota (0 restant) relu depuis l'API ; fonction coupée entre-temps :
      // l'icône disparaît de la barre de recherche.
      if (quotaExceeded) ref.invalidate(imageSearchConfigProvider);
      if (disabled) ref.invalidate(imageSearchEnabledProvider);
    }
  }

  void _fail(String message, String? code, {bool clearQuota = false}) {
    state = state.copyWith(
      phase: ImageSearchPhase.failed,
      result: null,
      errorMessage: message,
      errorCode: code,
      quota: clearQuota ? null : state.quota,
    );
  }

  bool _isCurrent(int run) => !_disposed && run == _run;
}

final imageSearchControllerProvider =
    NotifierProvider.autoDispose<ImageSearchController, ImageSearchState>(
      ImageSearchController.new,
    );
