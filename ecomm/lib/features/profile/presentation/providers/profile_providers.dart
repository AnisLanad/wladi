import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../data/profile_repository_impl.dart';
import '../../domain/profile_entities.dart';

/// Compteurs de l'écran Profil (rechargés à chaque ouverture de l'onglet).
final profileSummaryProvider = FutureProvider.autoDispose<ProfileSummary>(
  (ref) => ref.watch(profileRepositoryProvider).summary(),
);

/// Préférences du client, modifiées de façon optimiste (switchs).
class PreferencesNotifier extends AutoDisposeAsyncNotifier<UserPreferences> {
  @override
  Future<UserPreferences> build() =>
      ref.watch(profileRepositoryProvider).preferences();

  /// Applique [next] tout de suite ; restaure l'ancienne valeur et relance
  /// la `Failure` si l'API refuse.
  Future<void> save(UserPreferences next) async {
    final previous = state.valueOrNull;
    state = AsyncData(next);
    try {
      state = AsyncData(
        await ref.read(profileRepositoryProvider).updatePreferences(next),
      );
    } catch (error) {
      if (previous != null) state = AsyncData(previous);
      throw mapToFailure(error);
    }
  }
}

final preferencesProvider =
    AsyncNotifierProvider.autoDispose<PreferencesNotifier, UserPreferences>(
      PreferencesNotifier.new,
    );

/// Pages publiées (menu « Aide »).
final contentPagesProvider = FutureProvider.autoDispose<List<ContentPage>>(
  (ref) => ref.watch(profileRepositoryProvider).pages(),
);

final contentPageProvider = FutureProvider.autoDispose
    .family<ContentPage, String>(
      (ref, slug) => ref.watch(profileRepositoryProvider).page(slug),
    );

/// Formulaires de la feature : chacun a son propre état d'envoi.
enum ProfileForm { edit, avatar, password, contact, delete }

/// État d'envoi d'un formulaire : `data(null)` au repos, `loading`, ou
/// `error(Failure)` (alerte + erreurs de champs).
class ProfileFormController
    extends AutoDisposeFamilyNotifier<AsyncValue<void>, ProfileForm> {
  @override
  AsyncValue<void> build(ProfileForm form) => const AsyncData(null);

  /// Exécute [action] ; retourne son résultat, ou `null` en cas d'échec.
  Future<T?> submit<T>(Future<T> Function() action) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    try {
      final result = await action();
      state = const AsyncData(null);
      return result;
    } catch (error, stack) {
      state = AsyncError(mapToFailure(error), stack);
      return null;
    }
  }

  void clearError() {
    if (state.hasError) state = const AsyncData(null);
  }
}

final profileFormControllerProvider = NotifierProvider.autoDispose
    .family<ProfileFormController, AsyncValue<void>, ProfileForm>(
      ProfileFormController.new,
    );

extension ProfileFormState on AsyncValue<void> {
  Failure? get failure => error is Failure ? error! as Failure : null;
}

/// Codes d'erreur de `/api/users/me*`.
abstract final class ProfileErrorCodes {
  static const phoneTaken = 'PHONE_TAKEN';
  static const invalidPassword = 'INVALID_PASSWORD';
  static const activeOrders = 'ACTIVE_ORDERS';
}

/// Message global d'une erreur (ou `null` si elle s'affiche sur un champ).
String? profileFormMessage(Failure? failure) => switch (failure) {
  null => null,
  ValidationFailure(:final fieldErrors) when fieldErrors.isNotEmpty => null,
  _ when failure.code == ProfileErrorCodes.phoneTaken => null,
  _ when failure.code == ProfileErrorCodes.invalidPassword => null,
  _ => failure.message,
};

/// Erreur serveur d'un champ (`current_password` porte `INVALID_PASSWORD`).
String? profileFieldError(Failure? failure, String field) => switch (failure) {
  ValidationFailure() => failure.errorFor(field),
  _ when failure?.code == ProfileErrorCodes.phoneTaken && field == 'phone' =>
    failure!.message,
  _
      when failure?.code == ProfileErrorCodes.invalidPassword &&
          (field == 'current_password' || field == 'password') =>
    failure!.message,
  _ => null,
};
