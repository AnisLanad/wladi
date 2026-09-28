import '../../../core/errors/failure.dart';

/// Codes d'erreur métier renvoyés par `/api/auth/*`.
abstract final class AuthErrorCodes {
  static const invalidCredentials = 'INVALID_CREDENTIALS';
  static const emailNotVerified = 'EMAIL_NOT_VERIFIED';
  static const emailTaken = 'EMAIL_TAKEN';
  static const phoneTaken = 'PHONE_TAKEN';
  static const invalidCode = 'INVALID_CODE';
  static const codeExpired = 'CODE_EXPIRED';
  static const tooManyAttempts = 'TOO_MANY_ATTEMPTS';
  static const otpCooldown = 'OTP_COOLDOWN';
}

/// Message global à afficher pour une erreur de formulaire, ou `null` si
/// l'erreur est affichée sur un champ (validation, email / téléphone pris).
String? authFormMessage(Failure? failure) {
  if (failure == null) return null;
  return switch (failure.code) {
    AuthErrorCodes.invalidCredentials => 'Email ou mot de passe incorrect.',
    AuthErrorCodes.invalidCode => 'Code incorrect. Vérifiez-le et réessayez.',
    AuthErrorCodes.codeExpired => 'Ce code a expiré. Demandez-en un nouveau.',
    AuthErrorCodes.tooManyAttempts =>
      'Trop de tentatives. Demandez un nouveau code.',
    AuthErrorCodes.emailTaken || AuthErrorCodes.phoneTaken => null,
    _ when failure is ValidationFailure && failure.fieldErrors.isNotEmpty =>
      null,
    _ => failure.message,
  };
}

/// Erreur serveur associée à un champ du formulaire.
String? authFieldError(Failure? failure, String field) => switch (failure) {
  ValidationFailure() => failure.errorFor(field),
  _ when failure?.code == AuthErrorCodes.emailTaken && field == 'email' =>
    failure!.message,
  _ when failure?.code == AuthErrorCodes.phoneTaken && field == 'phone' =>
    failure!.message,
  _ => null,
};
