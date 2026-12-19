import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/network/api_client.dart';
import 'package:ecomm/features/auth/data/auth_repository_impl.dart';
import 'package:ecomm/features/auth/domain/auth_repository.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/domain/user.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const testUser = User(id: 'u-1', email: 'sara@example.com');

/// Laisse le temps aux `Future`/microtâches en attente de se résoudre.
Future<void> flush() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const RegisterParams(
        email: 'x@x.com',
        password: 'x',
        firstName: 'x',
        lastName: 'x',
      ),
    );
  });

  late MockAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = MockAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('etat initial : unknown', () {
    // Empeche `restore()` (planifie via microtask) de s'executer avant l'assertion.
    when(repository.hasSession).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return false;
    });

    expect(container.read(authProvider).status, AuthStatus.unknown);
  });

  test('pas de session stockee -> unauthenticated sans appel reseau', () async {
    when(repository.hasSession).thenAnswer((_) async => false);

    container.read(authProvider);
    await flush();

    expect(container.read(authProvider).status, AuthStatus.unauthenticated);
    verifyNever(repository.fetchCurrentUser);
  });

  test('stockage illisible (exception) -> unauthenticated', () async {
    when(repository.hasSession).thenThrow(Exception('keystore invalide'));

    container.read(authProvider);
    await flush();

    expect(container.read(authProvider).status, AuthStatus.unauthenticated);
  });

  test('jetons presents -> authenticated puis utilisateur charge', () async {
    when(repository.hasSession).thenAnswer((_) async => true);
    when(repository.fetchCurrentUser).thenAnswer((_) async => testUser);

    container.read(authProvider);
    await flush();

    final state = container.read(authProvider);
    expect(state.status, AuthStatus.authenticated);
    expect(state.user, testUser);
  });

  test('UnauthorizedFailure sur /me -> unauthenticated', () async {
    when(repository.hasSession).thenAnswer((_) async => true);
    when(repository.fetchCurrentUser).thenThrow(const UnauthorizedFailure());

    container.read(authProvider);
    await flush();

    expect(container.read(authProvider).status, AuthStatus.unauthenticated);
  });

  test(
    'NetworkFailure sur /me -> reste authenticated avec user null',
    () async {
      when(repository.hasSession).thenAnswer((_) async => true);
      when(repository.fetchCurrentUser).thenThrow(const NetworkFailure());

      container.read(authProvider);
      await flush();

      final state = container.read(authProvider);
      expect(state.status, AuthStatus.authenticated);
      expect(state.user, isNull);
    },
  );

  test('evenement de session expiree -> unauthenticated', () async {
    when(repository.hasSession).thenAnswer((_) async => true);
    when(repository.fetchCurrentUser).thenAnswer((_) async => testUser);

    container.read(authProvider);
    await flush();
    expect(container.read(authProvider).status, AuthStatus.authenticated);

    container.read(sessionExpiredEventsProvider).add(null);
    await flush();

    expect(container.read(authProvider).status, AuthStatus.unauthenticated);
  });

  test('signIn ouvre la session avec l\'utilisateur retourne', () async {
    when(repository.hasSession).thenAnswer((_) async => false);
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => testUser);

    container.read(authProvider);
    await flush();

    await container
        .read(authProvider.notifier)
        .signIn(email: 'sara@example.com', password: 'secret123');

    final state = container.read(authProvider);
    expect(state.status, AuthStatus.authenticated);
    expect(state.user, testUser);
  });

  test('verifyEmail ouvre la session avec l\'utilisateur retourne', () async {
    when(repository.hasSession).thenAnswer((_) async => false);
    when(
      () => repository.verifyEmail(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => testUser);

    container.read(authProvider);
    await flush();

    await container
        .read(authProvider.notifier)
        .verifyEmail(email: 'sara@example.com', code: '123456');

    expect(container.read(authProvider).status, AuthStatus.authenticated);
  });

  test('signOut repasse en unauthenticated', () async {
    when(repository.hasSession).thenAnswer((_) async => true);
    when(repository.fetchCurrentUser).thenAnswer((_) async => testUser);
    when(repository.signOut).thenAnswer((_) async {});

    container.read(authProvider);
    await flush();
    expect(container.read(authProvider).status, AuthStatus.authenticated);

    await container.read(authProvider.notifier).signOut();

    expect(container.read(authProvider).status, AuthStatus.unauthenticated);
  });

  group('signInWithGoogle', () {
    setUp(() {
      when(repository.hasSession).thenAnswer((_) async => false);
    });

    test('succes : authenticated + utilisateur, retourne true', () async {
      when(repository.signInWithGoogle).thenAnswer((_) async => testUser);
      container.read(authProvider);
      await flush();

      final ok = await container.read(authProvider.notifier).signInWithGoogle();

      expect(ok, isTrue);
      final state = container.read(authProvider);
      expect(state.status, AuthStatus.authenticated);
      expect(state.user, testUser);
    });

    test('annulation : false, etat inchange', () async {
      when(repository.signInWithGoogle).thenAnswer((_) async => null);
      container.read(authProvider);
      await flush();

      final ok = await container.read(authProvider.notifier).signInWithGoogle();

      expect(ok, isFalse);
      final state = container.read(authProvider);
      expect(state.status, AuthStatus.unauthenticated);
      expect(state.user, isNull);
    });

    test('erreur propagee, etat inchange', () async {
      when(repository.signInWithGoogle).thenAnswer(
        (_) async =>
            throw const UnauthorizedFailure('Refusee.', 'INVALID_SOCIAL_TOKEN'),
      );
      container.read(authProvider);
      await flush();

      await expectLater(
        container.read(authProvider.notifier).signInWithGoogle(),
        throwsA(isA<UnauthorizedFailure>()),
      );
      expect(container.read(authProvider).status, AuthStatus.unauthenticated);
    });
  });
}
