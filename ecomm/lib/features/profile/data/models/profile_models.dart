import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/profile_entities.dart';

part 'profile_models.freezed.dart';
part 'profile_models.g.dart';

@freezed
abstract class UserPreferencesModel with _$UserPreferencesModel {
  // ignore: invalid_annotation_target
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory UserPreferencesModel({
    @Default('fr') String language,
    @Default(true) bool notifyPush,
    @Default(true) bool notifyEmail,
    @Default(false) bool notifySms,
  }) = _UserPreferencesModel;

  const UserPreferencesModel._();

  factory UserPreferencesModel.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesModelFromJson(json);

  factory UserPreferencesModel.fromEntity(UserPreferences prefs) =>
      UserPreferencesModel(
        language: prefs.language.name,
        notifyPush: prefs.notifyPush,
        notifyEmail: prefs.notifyEmail,
        notifySms: prefs.notifySms,
      );

  UserPreferences toEntity() => UserPreferences(
    language: AppLanguage.fromApi(language),
    notifyPush: notifyPush,
    notifyEmail: notifyEmail,
    notifySms: notifySms,
  );
}

@freezed
abstract class ProfileSummaryModel with _$ProfileSummaryModel {
  const factory ProfileSummaryModel({
    @Default(0) int orders,
    @Default(0) int cart,
    @Default(0) int favorites,
  }) = _ProfileSummaryModel;

  const ProfileSummaryModel._();

  factory ProfileSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileSummaryModelFromJson(json);

  ProfileSummary toEntity() =>
      ProfileSummary(orders: orders, cart: cart, favorites: favorites);
}

@freezed
abstract class ContentPageModel with _$ContentPageModel {
  // ignore: invalid_annotation_target
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ContentPageModel({
    required String slug,
    required String title,
    @Default('') String body,
    String? updatedAt,
  }) = _ContentPageModel;

  const ContentPageModel._();

  factory ContentPageModel.fromJson(Map<String, dynamic> json) =>
      _$ContentPageModelFromJson(json);

  ContentPage toEntity() => ContentPage(
    slug: slug,
    title: title,
    body: body,
    updatedAt: updatedAt == null ? null : DateTime.tryParse(updatedAt!),
  );
}
