import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../data/notifications_repository_impl.dart';
import '../../data/unread_notifications_provider.dart';
import '../../domain/notification_entities.dart';

/// Boîte de réception (pages cumulées).
class NotificationsListState {
  const NotificationsListState({
    required this.page,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final NotificationPage page;
  final bool isLoadingMore;
  final Failure? loadMoreError;

  List<AppNotification> get items => page.items;

  bool get hasMore => page.hasMore;

  NotificationsListState copyWith({
    NotificationPage? page,
    bool? isLoadingMore,
    Failure? loadMoreError,
    bool clearError = false,
  }) => NotificationsListState(
    page: page ?? this.page,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
  );
}

class NotificationsListNotifier
    extends AutoDisposeAsyncNotifier<NotificationsListState> {
  static const pageSize = 20;

  @override
  Future<NotificationsListState> build() async {
    final page = await ref
        .watch(notificationsRepositoryProvider)
        .notifications(limit: pageSize);
    ref.read(unreadNotificationsProvider.notifier).set(page.unread);
    return NotificationsListState(page: page);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        state.isLoading) {
      return;
    }
    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));
    try {
      final next = await ref
          .read(notificationsRepositoryProvider)
          .notifications(page: current.page.page + 1, limit: pageSize);
      final known = {for (final item in current.items) item.id};
      state = AsyncData(
        current.copyWith(
          page: next.copyWith(
            items: [
              ...current.items,
              ...next.items.where((item) => !known.contains(item.id)),
            ],
            // Sans nouvel élément, on considère la liste complète.
            total: next.items.isEmpty ? current.items.length : next.total,
          ),
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: mapToFailure(error),
        ),
      );
    }
  }

  void _replace(AppNotification Function(AppNotification) update) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        page: current.page.copyWith(
          items: [for (final item in current.items) update(item)],
        ),
      ),
    );
  }

  /// Marque une notification comme lue (optimiste ; ignore les erreurs).
  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    final now = DateTime.now();
    _replace(
      (item) => item.id == notification.id ? item.copyWith(readAt: now) : item,
    );
    ref.read(unreadNotificationsProvider.notifier).decrement();
    try {
      await ref.read(notificationsRepositoryProvider).markRead(notification.id);
    } catch (_) {}
  }

  /// « Tout marquer comme lu » ; relance l'erreur pour l'afficher.
  Future<void> markAllRead() async {
    await ref.read(notificationsRepositoryProvider).markAllRead();
    final now = DateTime.now();
    _replace((item) => item.isRead ? item : item.copyWith(readAt: now));
    ref.read(unreadNotificationsProvider.notifier).set(0);
  }
}

final notificationsListProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationsListNotifier,
      NotificationsListState
    >(NotificationsListNotifier.new);
