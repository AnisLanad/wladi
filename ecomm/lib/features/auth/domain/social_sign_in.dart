/// Connexion à un fournisseur d'identité externe (Google ; Apple à venir).
///
/// L'identité est prouvée par un jeton Firebase Authentication, échangé
/// ensuite contre une session de l'API (`AuthRepository.signInWithGoogle`).
abstract interface class SocialSignIn {
  /// Initialise le fournisseur à l'avance : sur le web, la fenêtre Google doit
  /// s'ouvrir aussitôt après le clic, sans chargement intermédiaire.
  Future<void> prepare();

  /// Ouvre la connexion Google et retourne le jeton d'identité Firebase, ou
  /// `null` si l'utilisateur annule. Lève une `Failure` en cas d'échec.
  Future<String?> googleIdToken();
}
