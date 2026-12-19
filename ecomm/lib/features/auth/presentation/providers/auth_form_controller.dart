import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';

/// Formulaires de la feature auth : chacun a son propre état de soumission.
enum AuthForm {
  login,
  google,
  register,
  verify,
  resend,
  forgot,
  resetCode,
  resetPassword,
}

/// État d'envoi d'un formulaire : `data(null)` au repos, `loading`, ou
/// `error(Failure)` à afficher (alerte + erreurs de champs).
class AuthFormController
    extends AutoDisposeFamilyNotifier<AsyncValue<void>, AuthForm> {
  @override
  AsyncValue<void> build(AuthForm form) => const AsyncData(null);

  /// Exécute [action] ; retourne `true` en cas de succès.
  Future<bool> submit(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    try {
      await action();
      state = const AsyncData(null);
      return true;
    } catch (error, stack) {
      state = AsyncError(mapToFailure(error), stack);
      return false;
    }
  }

  void clearError() {
    if (state.hasError) state = const AsyncData(null);
  }
}

final authFormControllerProvider = NotifierProvider.autoDispose
    .family<AuthFormController, AsyncValue<void>, AuthForm>(
      AuthFormController.new,
    );

extension AuthFormState on AsyncValue<void> {
  Failure? get failure => error is Failure ? error! as Failure : null;
}
