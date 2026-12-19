import 'user.dart';

/// Données saisies à l'inscription.
class RegisterParams {
  const RegisterParams({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    this.phone,
  });

  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String? phone;
}

/// Contrat d'authentification. Toutes les méthodes lèvent une `Failure`.
///
/// Les méthodes qui ouvrent une session ([signIn], [signInWithGoogle],
/// [verifyEmail]) stockent les jetons ; [signOut] les révoque et les purge.
abstract interface class AuthRepository {
  /// Session stockée localement (sans appel réseau).
  Future<bool> hasSession();

  Future<User> signIn({required String email, required String password});

  /// Connexion ou création du compte avec Google ; `null` si l'utilisateur
  /// annule.
  Future<User?> signInWithGoogle();

  /// Crée le compte ; un code de vérification est envoyé par email.
  Future<void> register(RegisterParams params);

  Future<User> verifyEmail({required String email, required String code});

  Future<void> resendVerificationCode(String email);

  Future<void> requestPasswordReset(String email);

  Future<void> checkResetCode({required String email, required String code});

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  });

  Future<User> fetchCurrentUser();

  Future<void> signOut();

  /// Purge les jetons locaux sans appel réseau.
  Future<void> clearLocalSession();
}
