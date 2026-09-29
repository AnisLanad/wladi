import '../../auth/domain/user.dart';
import 'profile_entities.dart';

/// Compte du client (Module 9). Toutes les méthodes lèvent une `Failure`
/// (400 validation, 409 `PHONE_TAKEN`, 422 `INVALID_PASSWORD` /
/// `ACTIVE_ORDERS`...).
abstract interface class ProfileRepository {
  Future<User> updateProfile(ProfileUpdate update);

  Future<User> uploadAvatar({
    required List<int> bytes,
    required String filename,
  });

  Future<User> removeAvatar();

  /// Les autres sessions du compte sont révoquées par l'API.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Anonymise le compte ; les jetons sont révoqués côté serveur.
  Future<void> deleteAccount({required String password});

  Future<UserPreferences> preferences();

  Future<UserPreferences> updatePreferences(UserPreferences preferences);

  Future<ProfileSummary> summary();

  Future<List<ContentPage>> pages();

  Future<ContentPage> page(String slug);

  Future<void> contact(ContactRequest request);
}
