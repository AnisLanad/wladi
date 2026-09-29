// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/notification_entities.dart';

part 'notification_models.freezed.dart';
part 'notification_models.g.dart';

/// Ligne de `GET /api/notifications`.
@freezed
abstract class NotificationModel with _$NotificationModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NotificationModel({
    required int id,
    required String type,
    required String title,
    @Default('') String body,
    @Default({}) Map<String, dynamic> data,
    required DateTime createdAt,
    DateTime? readAt,
  }) = _NotificationModel;

  const NotificationModel._();

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  AppNotification toEntity() => AppNotification(
    id: id,
    kind: NotificationKind.fromApi(type),
    title: title,
    body: body,
    data: data,
    createdAt: createdAt,
    readAt: readAt,
  );
}

/// `{ data: [...], meta: { page, limit, total, unread } }`.
NotificationPage notificationPageFromJson(Map<String, dynamic> json) {
  final meta = json['meta'] as Map<String, dynamic>? ?? const {};
  return NotificationPage(
    items: [
      for (final row in json['data'] as List? ?? const [])
        NotificationModel.fromJson(row as Map<String, dynamic>).toEntity(),
    ],
    page: (meta['page'] as num?)?.toInt() ?? 1,
    total: (meta['total'] as num?)?.toInt() ?? 0,
    unread: (meta['unread'] as num?)?.toInt() ?? 0,
  );
}
