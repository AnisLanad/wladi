import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/notification_entities.dart';

/// « Il y a 5 min », « Il y a 3 h », « Hier », puis la date.
String relativeTime(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(date);
  if (diff.inMinutes < 1) return 'À l’instant';
  if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
  if (diff.inDays < 2) return 'Hier';
  if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
  return Formatters.date(date);
}

IconData iconFor(NotificationKind kind) => switch (kind) {
  NotificationKind.order => Icons.local_shipping_outlined,
  NotificationKind.promo => Icons.local_offer_outlined,
  NotificationKind.product => Icons.shopping_bag_outlined,
  NotificationKind.system => Icons.notifications_none_rounded,
};

/// Carte de notification (component set « Notification card ») : icône du
/// type, titre, message, date relative ; non lue = fond teinté + pastille.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
    this.now,
  });

  final AppNotification notification;
  final VoidCallback? onTap;

  /// Horloge injectable (tests).
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;
    return Material(
      color: unread ? AppColors.bgMainSubtle : AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(
          color: unread ? AppColors.borderMain : AppColors.borderPrimary,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.bgSecondary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  iconFor(notification.kind),
                  size: 20,
                  color: unread ? AppColors.iconMain : AppColors.iconSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: unread
                          ? AppTypography.body1Bold
                          : AppTypography.body1Medium,
                    ),
                    if (notification.body.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        notification.body,
                        style: AppTypography.body2.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      relativeTime(notification.createdAt, now: now),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              if (unread)
                Container(
                  key: const Key('notification-unread-dot'),
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: 8, top: 4),
                  decoration: const BoxDecoration(
                    color: AppColors.bgMain,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
