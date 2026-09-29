import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/user.dart';
import '../../domain/profile_entities.dart';
import '../models/profile_models.dart';

/// Appels HTTP du compte client (lèvent une `Failure`).
class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._api);

  final ApiClient _api;

  User _user(Map<String, dynamic> json) => UserModel.fromJson(json).toEntity();

  static String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Corps du `PATCH /api/users/me`.
  static Map<String, dynamic> profileBody(ProfileUpdate update) => {
    'first_name': update.firstName.trim(),
    'last_name': update.lastName.trim(),
    'phone': (update.phone?.trim().isEmpty ?? true)
        ? null
        : update.phone!.trim(),
    'birth_date': update.birthDate == null ? null : _date(update.birthDate!),
    'gender': update.gender?.name ?? '',
  };

  Future<User> updateProfile(ProfileUpdate update) async => _user(
    await _api.patch<Map<String, dynamic>>(
      ApiEndpoints.usersMe,
      data: profileBody(update),
    ),
  );

  Future<User> uploadAvatar(List<int> bytes, String filename) async => _user(
    await _api.upload<Map<String, dynamic>>(
      ApiEndpoints.usersMeAvatar,
      field: 'avatar',
      bytes: bytes,
      filename: filename,
    ),
  );

  Future<User> removeAvatar() async => _user(
    await _api.delete<Map<String, dynamic>>(ApiEndpoints.usersMeAvatar),
  );

  Future<void> changePassword(String current, String next) =>
      _api.post<Map<String, dynamic>>(
        ApiEndpoints.usersMeChangePassword,
        data: {'current_password': current, 'new_password': next},
      );

  Future<void> deleteAccount(String password) =>
      _api.delete<void>(ApiEndpoints.usersMe, data: {'password': password});

  Future<UserPreferences> preferences() async => UserPreferencesModel.fromJson(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.usersMePreferences),
  ).toEntity();

  Future<UserPreferences> updatePreferences(UserPreferences prefs) async =>
      UserPreferencesModel.fromJson(
        await _api.patch<Map<String, dynamic>>(
          ApiEndpoints.usersMePreferences,
          data: UserPreferencesModel.fromEntity(prefs).toJson(),
        ),
      ).toEntity();

  Future<ProfileSummary> summary() async => ProfileSummaryModel.fromJson(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.usersMeSummary),
  ).toEntity();

  Future<List<ContentPage>> pages() async {
    final json = await _api.get<Map<String, dynamic>>(
      ApiEndpoints.contentPages,
    );
    return [
      for (final item in (json['data'] as List? ?? const []))
        ContentPageModel.fromJson(item as Map<String, dynamic>).toEntity(),
    ];
  }

  Future<ContentPage> page(String slug) async => ContentPageModel.fromJson(
    await _api.get<Map<String, dynamic>>(ApiEndpoints.contentPage(slug)),
  ).toEntity();

  Future<void> contact(ContactRequest request) =>
      _api.post<Map<String, dynamic>>(
        ApiEndpoints.supportContact,
        data: {
          'subject': request.subject.name,
          'message': request.message.trim(),
          if (request.orderNumber?.trim().isNotEmpty ?? false)
            'order_number': request.orderNumber!.trim(),
          if (request.phone?.trim().isNotEmpty ?? false)
            'phone': request.phone!.trim(),
        },
      );
}

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>(
  (ref) => ProfileRemoteDataSource(ref.watch(apiClientProvider)),
);
