/// État de session global, lu par le routeur pour les redirections.
enum AuthStatus {
  /// Session en cours de restauration (splash affiché).
  unknown,
  unauthenticated,
  authenticated,
}
