import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/notifications/data/notifications_repository_impl.dart';
import 'package:ecomm/features/notifications/data/unread_notifications_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../notifications_fixtures.dart';

void main() {
  late MockNotificationsRepository repo;

  ProviderContainer build(AuthStatus status) {
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWithValue(status),
        notificationsRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() => repo = MockNotificationsRepository());

  test('non authentifie : 0 et aucun appel', () async {
    final container = build(AuthStatus.unauthenticated);
    expect(container.read(unreadNotificationsProvider), 0);
    await Future<void>.delayed(Duration.zero);
    verifyNever(() => repo.unreadCount());
    await container.read(unreadNotificationsProvider.notifier).refresh();
    verifyNever(() => repo.unreadCount());
  });

  test('authentifie : charge le compteur au demarrage', () async {
    when(() => repo.unreadCount()).thenAnswer((_) async => 4);
    final container = build(AuthStatus.authenticated);
    expect(container.read(unreadNotificationsProvider), 0);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(unreadNotificationsProvider), 4);
  });

  test('refresh : erreur reseau garde la valeur courante', () async {
    when(() => repo.unreadCount()).thenAnswer((_) async => 3);
    final container = build(AuthStatus.authenticated);
    final notifier = container.read(unreadNotificationsProvider.notifier);
    await notifier.refresh();
    expect(container.read(unreadNotificationsProvider), 3);
    when(() => repo.unreadCount()).thenThrow(Exception('reseau'));
    await notifier.refresh();
    expect(container.read(unreadNotificationsProvider), 3);
  });

  test('set et decrement bornes a 0', () {
    when(() => repo.unreadCount()).thenAnswer((_) async => 0);
    final container = build(AuthStatus.authenticated);
    final notifier = container.read(unreadNotificationsProvider.notifier);
    notifier.set(2);
    expect(container.read(unreadNotificationsProvider), 2);
    notifier.decrement();
    expect(container.read(unreadNotificationsProvider), 1);
    notifier.decrement();
    notifier.decrement();
    expect(container.read(unreadNotificationsProvider), 0);
    notifier.set(-5);
    expect(container.read(unreadNotificationsProvider), 0);
  });
}
