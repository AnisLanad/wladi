/// Erreurs métier exposées à la couche présentation.
///
/// Chaque [Failure] porte un [message] prêt à afficher. Le mapping depuis
/// les erreurs réseau / API est dans `failure_mapper.dart`.
sealed class Failure implements Exception {
  const Failure(this.message, {this.code});

  final String message;

  /// Code renvoyé par l'API (`error.code`), s'il existe.
  final String? code;

  @override
  String toString() => '$runtimeType(${code ?? '-'}: $message)';
}

/// Pas de connexion ou serveur injoignable.
final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Connexion impossible. Vérifiez votre accès à internet.',
  ]);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'Le serveur met trop de temps à répondre. Réessayez.',
  ]);
}

/// 401 : session absente ou expirée.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Votre session a expiré. Veuillez vous reconnecter.',
    String? code,
  ]) : super(code: code);
}

/// 403
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure([
    super.message = "Vous n'avez pas accès à cette ressource.",
    String? code,
  ]) : super(code: code);
}

/// 404
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Élément introuvable.', String? code])
    : super(code: code);
}

/// 400 `VALIDATION_ERROR` : [fieldErrors] associe chaque champ à ses messages.
final class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    this.fieldErrors = const {},
    super.code,
  });

  final Map<String, List<String>> fieldErrors;

  /// Premier message d'erreur d'un champ, pour `AppTextField.errorText`.
  String? errorFor(String field) {
    final errors = fieldErrors[field];
    return (errors == null || errors.isEmpty) ? null : errors.first;
  }
}

/// 409
final class ConflictFailure extends Failure {
  const ConflictFailure(super.message, {super.code});
}

/// 422 : règle métier (stock insuffisant, coupon expiré, ...).
final class BusinessFailure extends Failure {
  const BusinessFailure(super.message, {super.code, this.details = const {}});

  /// `error.details` de l'API (ex. `missing` pour un code promo sous le seuil).
  final Map<String, dynamic> details;
}

/// 429
final class TooManyRequestsFailure extends Failure {
  const TooManyRequestsFailure([
    super.message = 'Trop de tentatives. Patientez quelques instants.',
    String? code,
  ]) : super(code: code);
}

/// 5xx
final class ServerFailure extends Failure {
  const ServerFailure([
    super.message =
        'Une erreur est survenue côté serveur. Réessayez plus tard.',
    String? code,
  ]) : super(code: code);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Une erreur inattendue est survenue.']);
}
