import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/domain/user.dart';

part 'profile_entities.freezed.dart';

/// Langue des communications (emails, notifications) — l'interface de l'app
/// reste en français tant que la traduction n'est pas livrée.
enum AppLanguage {
  fr('Français'),
  en('English');

  const AppLanguage(this.label);

  final String label;

  static AppLanguage fromApi(String? value) =>
      AppLanguage.values.where((l) => l.name == value).firstOrNull ??
      AppLanguage.fr;
}

/// Préférences du client (`/api/users/me/preferences`).
@freezed
abstract class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    @Default(AppLanguage.fr) AppLanguage language,
    @Default(true) bool notifyPush,
    @Default(true) bool notifyEmail,
    @Default(false) bool notifySms,
  }) = _UserPreferences;
}

/// Compteurs de l'écran Profil (Figma 34).
@freezed
abstract class ProfileSummary with _$ProfileSummary {
  const factory ProfileSummary({
    @Default(0) int orders,
    @Default(0) int cart,
    @Default(0) int favorites,
  }) = _ProfileSummary;
}

/// Modification du profil : seuls les champs fournis sont envoyés.
@freezed
abstract class ProfileUpdate with _$ProfileUpdate {
  const factory ProfileUpdate({
    required String firstName,
    required String lastName,
    String? phone,
    DateTime? birthDate,
    Gender? gender,
  }) = _ProfileUpdate;
}

/// Page de contenu administrable (CGU, FAQ, confidentialité...).
@freezed
abstract class ContentPage with _$ContentPage {
  const factory ContentPage({
    required String slug,
    required String title,
    @Default('') String body,
    DateTime? updatedAt,
  }) = _ContentPage;
}

/// Slugs des pages système référencées par l'app.
abstract final class ContentSlugs {
  static const faq = 'faq';
  static const about = 'about';
  static const terms = 'terms';
  static const privacyPolicy = 'privacy-policy';
  static const returnRefundPolicy = 'return-refund-policy';
  static const safetyPrivacy = 'safety-privacy';
  static const legalNotice = 'legal-notice';

  /// Marche à suivre pour supprimer son compte (URL publique exigée par Google Play).
  static const accountDeletion = 'account-deletion';
}

/// Sujets du formulaire « Nous contacter ».
enum SupportSubject {
  order('Commande'),
  payment('Paiement'),
  delivery('Livraison'),
  product('Produit'),
  account('Compte'),
  other('Autre');

  const SupportSubject(this.label);

  final String label;
}

@freezed
abstract class ContactRequest with _$ContactRequest {
  const factory ContactRequest({
    required SupportSubject subject,
    required String message,
    String? orderNumber,
    String? phone,
  }) = _ContactRequest;
}
