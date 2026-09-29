import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../data/unread_notifications_provider.dart';
import '../../domain/notification_entities.dart';
import '../providers/notifications_providers.dart';
import '../widgets/notification_card.dart';

/// Écran Notifications (cloche de l'accueil, menu Profil) : liste paginée,
/// non lues en surbrillance, « Tout marquer comme lu », état vide.
/// Pas de maquette (to-do Figma) : composé avec les widgets existants.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key, required this.onOpenTarget});

  /// Deep-link d'une notification (commande, produit, accueil…).
  final ValueChanged<NotificationTarget> onOpenTarget;

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(notificationsListProvider.notifier).markAllRead();
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Impossible de tout marquer comme lu.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsListProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unread > 0 && async.hasValue)
            TextButton(
              key: const Key('notifications-mark-all'),
              onPressed: () => _markAll(context, ref),
              child: const Text('Tout marquer comme lu'),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.loader,
        onRefresh: () => ref.read(notificationsListProvider.notifier).refresh(),
        child: async.when(
          skipLoadingOnRefresh: false,
          loading: () => const Loader(),
          error: (error, _) => _Scrollable(
            child: ErrorState.fromError(
              error,
              onRetry: () => ref.invalidate(notificationsListProvider),
            ),
          ),
          data: (state) => state.items.isEmpty
              ? const _Scrollable(
                  child: EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'Aucune notification',
                    message:
                        'Le suivi de vos commandes et nos offres apparaîtront ici.',
                  ),
                )
              : _NotificationsList(state: state, onOpenTarget: onOpenTarget),
        ),
      ),
    );
  }
}

/// Permet le pull-to-refresh sur les états vide / erreur.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(height: constraints.maxHeight, child: child),
    ),
  );
}

class _NotificationsList extends ConsumerWidget {
  const _NotificationsList({required this.state, required this.onOpenTarget});

  final NotificationsListState state;
  final ValueChanged<NotificationTarget> onOpenTarget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(notificationsListProvider.notifier);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: state.items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == state.items.length) return _footer(notifier);
        if (state.hasMore && index >= state.items.length - 3) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => notifier.loadMore(),
          );
        }
        final notification = state.items[index];
        return NotificationCard(
          key: ValueKey('notification-${notification.id}'),
          notification: notification,
          onTap: () {
            notifier.markRead(notification);
            final target = notification.target;
            if (target != null) onOpenTarget(target);
          },
        );
      },
    );
  }

  Widget _footer(NotificationsListNotifier notifier) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Loader(size: 24),
      );
    }
    if (state.loadMoreError != null) {
      return Column(
        children: [
          Text(state.loadMoreError!.message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          AppButton.secondary(
            label: 'Réessayer',
            icon: Icons.refresh,
            expand: false,
            size: AppButtonSize.small,
            onPressed: notifier.loadMore,
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
