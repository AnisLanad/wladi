import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/notifications/data/notifications_repository_impl.dart';
import 'package:ecomm/features/notifications/data/push/firebase_push_service.dart';
import 'package:ecomm/features/notifications/data/unread_notifications_provider.dart';
import 'package:ecomm/features/notifications/domain/notification_entities.dart';
import 'package:ecomm/features/notifications/presentation/providers/push_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../notifications_fixtures.dart';

final _status = StateProvider<AuthStatus>((ref) => AuthStatus.authenticated);

void main() {
  late MockNotificationsRepository repo;
  late FakePushService push;

  ProviderContainer build({AuthStatus status = AuthStatus.authenticated}) {
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWith((ref) => ref.watch(_status)),
        notificationsRepositoryProvider.overrideWithValue(repo),
        pushServiceProvider.overrideWithValue(push),
      ],
    );
    container.read(_status.notifier).state = status;
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    repo = MockNotificationsRepository();
    push = FakePushService();
    when(
      () => repo.registerDevice(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    ).thenAnswer((_) async {});
    when(() => repo.unregisterDevice(any())).thenAnswer((_) async {});
    when(() => repo.unreadCount()).thenAnswer((_) async => 3);
  });

  test('push indisponible : rien n\'est branche', () async {
    push = FakePushService(available: false);
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    expect(push.permissionCalls, 0);
    verifyNever(
      () => repo.registerDevice(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    );
    expect(container.read(pushControllerProvider), isNull);
  });

  test('authentifie : permission puis enregistrement du jeton', () async {
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    expect(push.permissionCalls, 1);
    verify(
      () => repo.registerDevice(token: 'tok-1', platform: 'android'),
    ).called(1);
  });

  test('start n\'est execute qu\'une fois', () async {
    final container = build();
    final controller = container.read(pushControllerProvider.notifier);
    await controller.start();
    await controller.start();
    expect(push.initializeCalls, 1);
  });

  test(
    'invite : pas d\'enregistrement, puis connexion -> enregistre',
    () async {
      final container = build(status: AuthStatus.unauthenticated);
      await container.read(pushControllerProvider.notifier).start();
      verifyNever(
        () => repo.registerDevice(
          token: any(named: 'token'),
          platform: any(named: 'platform'),
        ),
      );
      container.read(_status.notifier).state = AuthStatus.authenticated;
      await pumpEventQueue();
      verify(
        () => repo.registerDevice(token: 'tok-1', platform: 'android'),
      ).called(1);
    },
  );

  test('jeton indisponible : pas d\'enregistrement', () async {
    push.tokenValue = null;
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    verifyNever(
      () => repo.registerDevice(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    );
  });

  test('erreur d\'enregistrement ignoree', () async {
    when(
      () => repo.registerDevice(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    ).thenThrow(Exception('reseau'));
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    expect(container.read(pushControllerProvider), isNull);
  });

  test('renouvellement du jeton -> nouvel enregistrement', () async {
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    push.refresh.add('tok-2');
    await pumpEventQueue();
    verify(
      () => repo.registerDevice(token: 'tok-2', platform: 'android'),
    ).called(1);
  });

  test('renouvellement non authentifie : ignore', () async {
    final container = build(status: AuthStatus.unauthenticated);
    await container.read(pushControllerProvider.notifier).start();
    push.refresh.add('tok-2');
    await pumpEventQueue();
    verifyNever(
      () => repo.registerDevice(
        token: any(named: 'token'),
        platform: any(named: 'platform'),
      ),
    );
  });

  test('message au premier plan : PushReceived + compteur rafraichi', () async {
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    const message = PushMessage(
      title: 'Commande',
      data: {'type': 'order', 'order_id': 'o1'},
    );
    push.foreground.add(message);
    await pumpEventQueue();
    final state = container.read(pushControllerProvider);
    expect(state, isA<PushReceived>());
    expect(state!.message.title, 'Commande');
    expect(container.read(unreadNotificationsProvider), 3);
  });

  test('notification touchee : PushOpened', () async {
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    push.opened.add(
      const PushMessage(data: {'type': 'order', 'order_id': 'o2'}),
    );
    await pumpEventQueue();
    final state = container.read(pushControllerProvider);
    expect(state, isA<PushOpened>());
    expect(state!.message.target, const OrderTarget('o2'));
  });

  test('message de lancement (application terminee) : PushOpened', () async {
    push.initial = const PushMessage(data: {'type': 'product', 'slug': 'tee'});
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    final state = container.read(pushControllerProvider);
    expect(state, isA<PushOpened>());
    expect(state!.message.target, const ProductTarget('tee'));
  });

  test('session expiree : le jeton local est supprime', () async {
    final container = build();
    await container.read(pushControllerProvider.notifier).start();
    container.read(_status.notifier).state = AuthStatus.unauthenticated;
    await pumpEventQueue();
    expect(push.deleteTokenCalls, 1);
  });

  group('unregister', () {
    test('retire le jeton enregistre puis le supprime localement', () async {
      final container = build();
      final controller = container.read(pushControllerProvider.notifier);
      await controller.start();
      await controller.unregister();
      verify(() => repo.unregisterDevice('tok-1')).called(1);
      expect(push.deleteTokenCalls, 1);
    });

    test('sans enregistrement : utilise le jeton courant', () async {
      final container = build(status: AuthStatus.unauthenticated);
      await container.read(pushControllerProvider.notifier).unregister();
      verify(() => repo.unregisterDevice('tok-1')).called(1);
      expect(push.deleteTokenCalls, 1);
    });

    test('erreurs ignorees', () async {
      when(() => repo.unregisterDevice(any())).thenThrow(Exception('x'));
      final container = build();
      final controller = container.read(pushControllerProvider.notifier);
      await controller.start();
      await controller.unregister();
      expect(push.deleteTokenCalls, 1);
    });

    test('compte supprime (remote: false) : aucun appel API, jeton local '
        'supprime', () async {
      final container = build();
      final controller = container.read(pushControllerProvider.notifier);
      await controller.start();
      clearInteractions(repo);
      await controller.unregister(remote: false);
      verifyNever(() => repo.unregisterDevice(any()));
      expect(push.deleteTokenCalls, 1);
    });

    test('pas de jeton : aucun appel API', () async {
      push.tokenValue = null;
      final container = build(status: AuthStatus.unauthenticated);
      await container.read(pushControllerProvider.notifier).unregister();
      verifyNever(() => repo.unregisterDevice(any()));
      expect(push.deleteTokenCalls, 1);
    });
  });
}
