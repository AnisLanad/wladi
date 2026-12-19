/// Validateurs de formulaire (retournent `null` si la valeur est valide).
abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? required(
    String? value, {
    String message = 'Champ obligatoire',
  }) => (value == null || value.trim().isEmpty) ? message : null;

  static String? email(String? value) {
    final missing = required(value);
    if (missing != null) return missing;
    return _email.hasMatch(value!.trim()) ? null : 'Adresse email invalide';
  }

  static String? minLength(String? value, int min) {
    final missing = required(value);
    if (missing != null) return missing;
    return value!.length >= min ? null : 'Au moins $min caractères';
  }

  /// Règles alignées sur les validateurs Django (8 car. min, pas que des
  /// chiffres) ; le serveur applique en plus la liste des mots de passe courants.
  static String? password(String? value) {
    final short = minLength(value, 8);
    if (short != null) return short;
    return RegExp(r'^\d+$').hasMatch(value!)
        ? 'Le mot de passe ne peut pas contenir que des chiffres'
        : null;
  }

  static String? confirmPassword(String? value, String password) {
    final missing = required(value);
    if (missing != null) return missing;
    return value == password ? null : 'Les mots de passe ne correspondent pas';
  }

  /// Téléphone optionnel : 8 à 15 chiffres, `+` initial autorisé.
  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final digits = value.replaceAll(RegExp(r'[\s.-]'), '');
    return RegExp(r'^\+?\d{8,15}$').hasMatch(digits)
        ? null
        : 'Numéro de téléphone invalide';
  }

  /// Téléphone obligatoire (inscription Wladi) : mêmes règles que
  /// [optionalPhone].
  static String? phone(String? value) =>
      required(value) ?? optionalPhone(value);

  static String? otp(String? value, {int length = 6}) =>
      (value != null && RegExp('^\\d{$length}\$').hasMatch(value))
      ? null
      : 'Saisissez les $length chiffres du code';
}
