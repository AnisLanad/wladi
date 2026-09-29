import 'package:ecomm/features/auth/data/auth_repository_impl.dart';
import 'package:ecomm/features/auth/domain/auth_repository.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/domain/user.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const _user = User(id: 'u-1', email: 'sara@example.com');

Future<void> _flush() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late MockAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = MockAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('updateUser remplace l\'utilisateur d\'une session ouverte', () async {
    when(repository.hasSession).thenAnswer((_) async => true);
    when(repository.fetchCurrentUser).thenAnswer((_) async => _user);
    container.read(authProvider);
    await _flush();

    const updated = User(
      id: 'u-1',
      email: 'sara@example.com',
      firstName: 'Sara',
      gender: Gender.female,
    );
    container.read(authProvider.notifier).updateUser(updated);

    final state = container.read(authProvider);
    expect(state.status, AuthStatus.authenticated);
    expect(state.user, updated);
  });

  test('updateUser est ignoré hors session', () async {
    when(repository.hasSession).thenAnswer((_) async => false);
    container.read(authProvider);
    await _flush();

    container.read(authProvider.notifier).updateUser(_user);

    final state = container.read(authProvider);
    expect(state.status, AuthStatus.unauthenticated);
    expect(state.user, isNull);
  });

  test('endSession purge la session locale sans appel de révocation', () async {
    when(repository.hasSession).thenAnswer((_) async => true);
    when(repository.fetchCurrentUser).thenAnswer((_) async => _user);
    when(repository.clearLocalSession).thenAnswer((_) async {});
    container.read(authProvider);
    await _flush();

    await container.read(authProvider.notifier).endSession();

    expect(container.read(authProvider).status, AuthStatus.unauthenticated);
    expect(container.read(authProvider).user, isNull);
    verify(repository.clearLocalSession).called(1);
    verifyNever(repository.signOut);
  });
}
