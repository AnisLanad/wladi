import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/auth_status.dart';
import '../../domain/user.dart';

/// Session courante : statut (lu par le routeur) + utilisateur chargé.
class AuthState {
  const AuthState({required this.status, this.user});

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);

  final AuthStatus status;

  /// `null` tant que `/api/auth/me` n'a pas répondu après une restauration.
  final User? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}

/// Restaure la session au démarrage, ouvre / ferme la session, et repasse
/// à `unauthenticated` quand le refresh token est refusé.
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final sub = ref
        .watch(sessionExpiredEventsProvider)
        .stream
        .listen((_) => state = const AuthState.unauthenticated());
    ref.onDispose(sub.cancel);

    Future.microtask(restore);
    return const AuthState.unknown();
  }

  Future<void> restore() async {
    final repository = ref.read(authRepositoryProvider);
    try {
      if (!await repository.hasSession()) {
        state = const AuthState.unauthenticated();
        return;
      }
    } catch (_) {
      // Stockage illisible (ex. clé Keystore invalidée) : on repart de zéro.
      state = const AuthState.unauthenticated();
      return;
    }

    // Jetons présents : on entre tout de suite (hors-ligne toléré), le profil
    // est chargé en arrière-plan.
    state = const AuthState(status: AuthStatus.authenticated);
    await refreshUser();
  }

  /// Recharge l'utilisateur. Un 401 définitif est géré par l'intercepteur
  /// (événement de session expirée) ; une erreur réseau est ignorée.
  Future<void> refreshUser() async {
    try {
      final user = await ref.read(authRepositoryProvider).fetchCurrentUser();
      if (state.isAuthenticated) {
        state = AuthState(status: AuthStatus.authenticated, user: user);
      }
    } on UnauthorizedFailure {
      state = const AuthState.unauthenticated();
    } on Failure {
      // Réseau / serveur indisponible : on garde la session.
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    final user = await ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password);
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  /// Connexion / inscription avec Google ; `false` si l'utilisateur annule.
  Future<bool> signInWithGoogle() async {
    final user = await ref.read(authRepositoryProvider).signInWithGoogle();
    if (user == null) return false;
    state = AuthState(status: AuthStatus.authenticated, user: user);
    return true;
  }

  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    final user = await ref
        .read(authRepositoryProvider)
        .verifyEmail(email: email, code: code);
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  /// Remplace l'utilisateur affiché après une modification du profil
  /// (Module 9 : nom, téléphone, avatar...).
  void updateUser(User user) {
    if (state.isAuthenticated) {
      state = AuthState(status: AuthStatus.authenticated, user: user);
    }
  }

  /// Fin de session locale sans appel de révocation (compte supprimé : les
  /// jetons sont déjà révoqués côté serveur).
  Future<void> endSession() async {
    await ref.read(authRepositoryProvider).clearLocalSession();
    state = const AuthState.unauthenticated();
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthState.unauthenticated();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// Statut seul : évite de reconstruire le routeur quand l'utilisateur change.
final authStatusProvider = Provider<AuthStatus>(
  (ref) => ref.watch(authProvider.select((s) => s.status)),
);

final currentUserProvider = Provider<User?>(
  (ref) => ref.watch(authProvider.select((s) => s.user)),
);
