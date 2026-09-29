import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/notifications/data/notifications_repository_impl.dart';
import 'package:ecomm/features/notifications/data/unread_notifications_provider.dart';
import 'package:ecomm/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../notifications_fixtures.dart';

void main() {
  late MockNotificationsRepository repo;

  ProviderContainer build({int unread = 0}) {
    when(() => repo.unreadCount()).thenAnswer((_) async => unread);
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWithValue(AuthStatus.authenticated),
        notificationsRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    // Garde le provider auto-dispose en vie pendant le test.
    container.listen(notificationsListProvider, (_, _) {});
    return container;
  }

  setUp(() {
    repo = MockNotificationsRepository();
    when(() => repo.unreadCount()).thenAnswer((_) async => 0);
  });

  test('build : charge la premiere page et met a jour le compteur', () async {
    when(
      () => repo.notifications(limit: any(named: 'limit')),
    ).thenAnswer(
      (_) async => notificationPage(
        [appNotification(id: 1), appNotification(id: 2)],
        unread: 2,
      ),
    );
    final container = build(unread: 2);
    final state = await container.read(notificationsListProvider.future);
    expect(state.items.map((n) => n.id), [1, 2]);
    expect(state.hasMore, isFalse);
    expect(container.read(unreadNotificationsProvider), 2);
  });

  test('build : erreur -> AsyncError', () async {
    when(
      () => repo.notifications(limit: any(named: 'limit')),
    ).thenThrow(const NetworkFailure());
    final container = build();
    await expectLater(
      container.read(notificationsListProvider.future),
      throwsA(isA<NetworkFailure>()),
    );
    expect(container.read(notificationsListProvider).hasError, isTrue);
  });

  group('loadMore', () {
    test('ajoute la page suivante sans doublons', () async {
      when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
        (_) async => notificationPage(
          [appNotification(id: 1), appNotification(id: 2)],
          total: 4,
        ),
      );
      when(
        () => repo.notifications(page: 2, limit: any(named: 'limit')),
      ).thenAnswer(
        (_) async => notificationPage(
          [appNotification(id: 2), appNotification(id: 3)],
          page: 2,
          total: 4,
        ),
      );
      final container = build();
      await container.read(notificationsListProvider.future);
      await container.read(notificationsListProvider.notifier).loadMore();
      final state = container.read(notificationsListProvider).requireValue;
      expect(state.items.map((n) => n.id), [1, 2, 3]);
      expect(state.isLoadingMore, isFalse);
      expect(state.page.page, 2);
    });

    test('rien a charger : pas d\'appel supplementaire', () async {
      when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
        (_) async => notificationPage([appNotification(id: 1)]),
      );
      final container = build();
      await container.read(notificationsListProvider.future);
      await container.read(notificationsListProvider.notifier).loadMore();
      verifyNever(
        () => repo.notifications(page: 2, limit: any(named: 'limit')),
      );
    });

    test('page vide : la liste est consideree complete', () async {
      when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
        (_) async => notificationPage([appNotification(id: 1)], total: 3),
      );
      when(
        () => repo.notifications(page: 2, limit: any(named: 'limit')),
      ).thenAnswer((_) async => notificationPage([], page: 2, total: 3));
      final container = build();
      await container.read(notificationsListProvider.future);
      await container.read(notificationsListProvider.notifier).loadMore();
      expect(
        container.read(notificationsListProvider).requireValue.hasMore,
        isFalse,
      );
    });

    test('erreur : garde la liste et expose loadMoreError', () async {
      when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
        (_) async => notificationPage([appNotification(id: 1)], total: 3),
      );
      when(
        () => repo.notifications(page: 2, limit: any(named: 'limit')),
      ).thenThrow(const NetworkFailure());
      final container = build();
      await container.read(notificationsListProvider.future);
      await container.read(notificationsListProvider.notifier).loadMore();
      final state = container.read(notificationsListProvider).requireValue;
      expect(state.items, hasLength(1));
      expect(state.isLoadingMore, isFalse);
      expect(state.loadMoreError, isA<NetworkFailure>());
    });
  });

  group('markRead', () {
    setUp(() {
      when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
        (_) async => notificationPage([
          appNotification(id: 1),
          appNotification(id: 2, readAt: DateTime(2026, 9, 1)),
        ], unread: 1),
      );
    });

    test('optimiste : marque lue et decremente le compteur', () async {
      when(() => repo.markRead(1)).thenAnswer(
        (_) async => appNotification(id: 1, readAt: DateTime(2026, 9, 2)),
      );
      final container = build(unread: 1);
      final state = await container.read(notificationsListProvider.future);
      final notifier = container.read(notificationsListProvider.notifier);
      final future = notifier.markRead(state.items.first);
      // Etat mis a jour avant la reponse reseau.
      final during = container.read(notificationsListProvider).requireValue;
      expect(during.items.first.isRead, isTrue);
      expect(container.read(unreadNotificationsProvider), 0);
      await future;
      verify(() => repo.markRead(1)).called(1);
    });

    test('deja lue : aucun appel', () async {
      final container = build(unread: 1);
      final state = await container.read(notificationsListProvider.future);
      await container
          .read(notificationsListProvider.notifier)
          .markRead(state.items.last);
      verifyNever(() => repo.markRead(any()));
      expect(container.read(unreadNotificationsProvider), 1);
    });

    test('erreur reseau ignoree, etat conserve', () async {
      when(() => repo.markRead(1)).thenThrow(const NetworkFailure());
      final container = build(unread: 1);
      final state = await container.read(notificationsListProvider.future);
      await container
          .read(notificationsListProvider.notifier)
          .markRead(state.items.first);
      expect(
        container
            .read(notificationsListProvider)
            .requireValue
            .items
            .first
            .isRead,
        isTrue,
      );
    });
  });

  group('markAllRead', () {
    setUp(() {
      when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
        (_) async => notificationPage([
          appNotification(id: 1),
          appNotification(id: 2),
        ], unread: 2),
      );
    });

    test('marque tout lu et remet le compteur a 0', () async {
      when(() => repo.markAllRead()).thenAnswer((_) async => 2);
      final container = build(unread: 2);
      await container.read(notificationsListProvider.future);
      expect(container.read(unreadNotificationsProvider), 2);
      await container.read(notificationsListProvider.notifier).markAllRead();
      final state = container.read(notificationsListProvider).requireValue;
      expect(state.items.every((n) => n.isRead), isTrue);
      expect(container.read(unreadNotificationsProvider), 0);
    });

    test('erreur relancee, etat inchange', () async {
      when(() => repo.markAllRead()).thenThrow(const NetworkFailure());
      final container = build(unread: 2);
      await container.read(notificationsListProvider.future);
      await expectLater(
        container.read(notificationsListProvider.notifier).markAllRead(),
        throwsA(isA<NetworkFailure>()),
      );
      final state = container.read(notificationsListProvider).requireValue;
      expect(state.items.any((n) => n.isRead), isFalse);
      expect(container.read(unreadNotificationsProvider), 2);
    });
  });

  test('refresh : recharge depuis l\'API', () async {
    var calls = 0;
    when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer((_) async {
      calls++;
      return notificationPage([appNotification(id: calls)]);
    });
    final container = build();
    await container.read(notificationsListProvider.future);
    await container.read(notificationsListProvider.notifier).refresh();
    expect(calls, 2);
    expect(
      container.read(notificationsListProvider).requireValue.items.single.id,
      2,
    );
  });
}
