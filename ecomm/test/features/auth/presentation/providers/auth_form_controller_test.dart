import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_form_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  test('etat initial : AsyncData(null)', () {
    final state = container.read(authFormControllerProvider(AuthForm.login));
    expect(state, const AsyncData<void>(null));
  });

  test('submit reussi -> AsyncData(null) et retourne true', () async {
    final notifier = container.read(
      authFormControllerProvider(AuthForm.login).notifier,
    );

    final ok = await notifier.submit(() async {});

    expect(ok, isTrue);
    expect(
      container.read(authFormControllerProvider(AuthForm.login)),
      const AsyncData<void>(null),
    );
  });

  test(
    'submit en echec mappe l\'erreur en Failure et retourne false',
    () async {
      final notifier = container.read(
        authFormControllerProvider(AuthForm.login).notifier,
      );

      final ok = await notifier.submit(
        () async => throw const UnauthorizedFailure(
          'mauvais mdp',
          'INVALID_CREDENTIALS',
        ),
      );

      expect(ok, isFalse);
      final state = container.read(authFormControllerProvider(AuthForm.login));
      expect(state.hasError, isTrue);
      expect(state.failure, isA<UnauthorizedFailure>());
      expect(state.failure!.code, 'INVALID_CREDENTIALS');
    },
  );

  test('une erreur non-Failure est mappee en UnknownFailure', () async {
    final notifier = container.read(
      authFormControllerProvider(AuthForm.register).notifier,
    );

    await notifier.submit(() async => throw Exception('boom'));

    final state = container.read(authFormControllerProvider(AuthForm.register));
    expect(state.failure, isA<UnknownFailure>());
  });

  test(
    'clearError repasse en AsyncData(null) uniquement si une erreur est presente',
    () async {
      final notifier = container.read(
        authFormControllerProvider(AuthForm.login).notifier,
      );
      await notifier.submit(() async => throw const NetworkFailure());
      expect(
        container.read(authFormControllerProvider(AuthForm.login)).hasError,
        isTrue,
      );

      notifier.clearError();

      expect(
        container.read(authFormControllerProvider(AuthForm.login)),
        const AsyncData<void>(null),
      );
    },
  );

  test('une soumission en double pendant le chargement est ignoree', () async {
    final notifier = container.read(
      authFormControllerProvider(AuthForm.login).notifier,
    );
    final completer = Completer<void>();
    var callCount = 0;

    final first = notifier.submit(() {
      callCount++;
      return completer.future;
    });
    // Le state est deja `loading` : cette 2e soumission doit etre ignoree.
    final second = await notifier.submit(() async {
      callCount++;
    });

    expect(second, isFalse);
    expect(callCount, 1);

    completer.complete();
    expect(await first, isTrue);
  });
}
