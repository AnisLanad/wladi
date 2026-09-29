import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/user.dart';
import '../domain/profile_entities.dart';
import '../domain/profile_repository.dart';
import 'datasources/profile_remote_datasource.dart';

class RemoteProfileRepository implements ProfileRepository {
  RemoteProfileRepository(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<User> updateProfile(ProfileUpdate update) =>
      _remote.updateProfile(update);

  @override
  Future<User> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) => _remote.uploadAvatar(bytes, filename);

  @override
  Future<User> removeAvatar() => _remote.removeAvatar();

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _remote.changePassword(currentPassword, newPassword);

  @override
  Future<void> deleteAccount({required String password}) =>
      _remote.deleteAccount(password);

  @override
  Future<UserPreferences> preferences() => _remote.preferences();

  @override
  Future<UserPreferences> updatePreferences(UserPreferences preferences) =>
      _remote.updatePreferences(preferences);

  @override
  Future<ProfileSummary> summary() => _remote.summary();

  @override
  Future<List<ContentPage>> pages() => _remote.pages();

  @override
  Future<ContentPage> page(String slug) => _remote.page(slug);

  @override
  Future<void> contact(ContactRequest request) => _remote.contact(request);
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => RemoteProfileRepository(ref.watch(profileRemoteDataSourceProvider)),
);
