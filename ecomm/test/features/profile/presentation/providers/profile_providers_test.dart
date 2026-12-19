import 'dart:async';

import 'package:dio/dio.dart';
import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/profile/data/profile_repository_impl.dart';
import 'package:ecomm/features/profile/domain/profile_entities.dart';
import 'package:ecomm/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../profile_fixtures.dart';

void main() {
  late MockProfileRepository repository;
  late ProviderContainer container;

  setUpAll(registerProfileFallbacks);

  setUp(() {
    repository = MockProfileRepository();
    container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  group('PreferencesNotifier', () {
    test('build charge les préférences', () async {
      when(
        repository.preferences,
      ).thenAnswer((_) async => const UserPreferences());
      final sub = container.listen(preferencesProvider, (_, _) {});
      addTearDown(sub.close);

      final prefs = await container.read(preferencesProvider.future);
      expect(prefs.language, AppLanguage.fr);
    });

    test('save applique tout de suite puis confirme avec la réponse', () async {
      when(
        repository.preferences,
      ).thenAnswer((_) async => const UserPreferences());
      final completer = Completer<UserPreferences>();
      when(
        () => repository.updatePreferences(any()),
      ).thenAnswer((_) => completer.future);
      final sub = container.listen(preferencesProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(preferencesProvider.future);

      final future = container
          .read(preferencesProvider.notifier)
          .save(const UserPreferences(notifyPush: false));
      // Mise à jour optimiste : visible avant la réponse de l'API.
      expect(container.read(preferencesProvider).value?.notifyPush, isFalse);

      completer.complete(
        const UserPreferences(notifyPush: false, notifySms: true),
      );
      await future;
      expect(container.read(preferencesProvider).value?.notifySms, isTrue);
    });

    test('save : rollback et Failure relancée si l\'API refuse', () async {
      when(
        repository.preferences,
      ).thenAnswer((_) async => const UserPreferences());
      when(
        () => repository.updatePreferences(any()),
      ).thenThrow(const NetworkFailure());
      final sub = container.listen(preferencesProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(preferencesProvider.future);

      await expectLater(
        container
            .read(preferencesProvider.notifier)
            .save(const UserPreferences(notifyEmail: false)),
        throwsA(isA<NetworkFailure>()),
      );
      final state = container.read(preferencesProvider);
      expect(state.value?.notifyEmail, isTrue);
      expect(state.hasError, isFalse);
    });

    test('save : erreur Dio mappée en Failure', () async {
      when(
        repository.preferences,
      ).thenAnswer((_) async => const UserPreferences());
      when(() => repository.updatePreferences(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      final sub = container.listen(preferencesProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(preferencesProvider.future);

      await expectLater(
        container
            .read(preferencesProvider.notifier)
            .save(const UserPreferences(notifySms: true)),
        throwsA(isA<TimeoutFailure>()),
      );
      expect(container.read(preferencesProvider).value?.notifySms, isFalse);
    });
  });

  group('ProfileFormController', () {
    ProfileFormController controller(ProfileForm form) =>
        container.read(profileFormControllerProvider(form).notifier);

    test('submit renvoie le résultat et repasse au repos', () async {
      final sub = container.listen(
        profileFormControllerProvider(ProfileForm.edit),
        (_, _) {},
      );
      addTearDown(sub.close);

      final result = await controller(ProfileForm.edit).submit(() async => 42);
      expect(result, 42);
      final state = container.read(
        profileFormControllerProvider(ProfileForm.edit),
      );
      expect(state.hasError, isFalse);
      expect(state.isLoading, isFalse);
    });

    test('submit : échec -> null et Failure dans l\'état', () async {
      final sub = container.listen(
        profileFormControllerProvider(ProfileForm.password),
        (_, _) {},
      );
      addTearDown(sub.close);

      final result = await controller(
        ProfileForm.password,
      ).submit<int>(() async => throw invalidPassword);
      expect(result, isNull);
      final state = container.read(
        profileFormControllerProvider(ProfileForm.password),
      );
      expect(state.failure, invalidPassword);

      controller(ProfileForm.password).clearError();
      expect(
        container
            .read(profileFormControllerProvider(ProfileForm.password))
            .hasError,
        isFalse,
      );
    });

    test('submit ignoré tant qu\'un envoi est en cours', () async {
      final sub = container.listen(
        profileFormControllerProvider(ProfileForm.contact),
        (_, _) {},
      );
      addTearDown(sub.close);
      final completer = Completer<int>();
      var calls = 0;
      final first = controller(ProfileForm.contact).submit(() {
        calls++;
        return completer.future;
      });
      final second = await controller(ProfileForm.contact).submit(() async {
        calls++;
        return 2;
      });
      expect(second, isNull);
      completer.complete(1);
      expect(await first, 1);
      expect(calls, 1);
    });

    test('chaque formulaire a son propre état', () async {
      final a = container.listen(
        profileFormControllerProvider(ProfileForm.edit),
        (_, _) {},
      );
      final b = container.listen(
        profileFormControllerProvider(ProfileForm.delete),
        (_, _) {},
      );
      addTearDown(a.close);
      addTearDown(b.close);
      await controller(
        ProfileForm.edit,
      ).submit<void>(() async => throw const NetworkFailure());
      expect(
        container
            .read(profileFormControllerProvider(ProfileForm.edit))
            .hasError,
        isTrue,
      );
      expect(
        container
            .read(profileFormControllerProvider(ProfileForm.delete))
            .hasError,
        isFalse,
      );
    });
  });

  group('profileFormMessage / profileFieldError', () {
    const validation = ValidationFailure(
      'Invalide',
      fieldErrors: {
        'first_name': ['Obligatoire', 'Autre'],
      },
      code: 'VALIDATION_ERROR',
    );

    test('profileFormMessage', () {
      expect(profileFormMessage(null), isNull);
      // erreurs de champ, PHONE_TAKEN et INVALID_PASSWORD : pas d'alerte
      expect(profileFormMessage(validation), isNull);
      expect(profileFormMessage(businessPhoneTaken), isNull);
      expect(profileFormMessage(invalidPassword), isNull);
      // le reste s'affiche en alerte
      expect(profileFormMessage(activeOrders), activeOrders.message);
      expect(
        profileFormMessage(const NetworkFailure()),
        const NetworkFailure().message,
      );
      // ValidationFailure sans détail : message global
      expect(profileFormMessage(const ValidationFailure('Oups')), 'Oups');
    });

    test('profileFieldError', () {
      expect(profileFieldError(null, 'phone'), isNull);
      expect(profileFieldError(validation, 'first_name'), 'Obligatoire');
      expect(profileFieldError(validation, 'last_name'), isNull);
      expect(
        profileFieldError(businessPhoneTaken, 'phone'),
        businessPhoneTaken.message,
      );
      expect(profileFieldError(businessPhoneTaken, 'first_name'), isNull);
      expect(
        profileFieldError(invalidPassword, 'current_password'),
        invalidPassword.message,
      );
      expect(
        profileFieldError(invalidPassword, 'password'),
        invalidPassword.message,
      );
      expect(profileFieldError(invalidPassword, 'new_password'), isNull);
      expect(profileFieldError(activeOrders, 'password'), isNull);
    });
  });

  group('providers de lecture', () {
    test('profileSummaryProvider / pages / page', () async {
      when(
        repository.summary,
      ).thenAnswer((_) async => const ProfileSummary(orders: 2));
      when(
        repository.pages,
      ).thenAnswer((_) async => [const ContentPage(slug: 'faq', title: 'FAQ')]);
      when(() => repository.page('faq')).thenAnswer(
        (_) async => const ContentPage(slug: 'faq', title: 'FAQ', body: 'x'),
      );
      final subs = [
        container.listen(profileSummaryProvider, (_, _) {}),
        container.listen(contentPagesProvider, (_, _) {}),
        container.listen(contentPageProvider('faq'), (_, _) {}),
      ];
      addTearDown(() {
        for (final s in subs) {
          s.close();
        }
      });
      expect((await container.read(profileSummaryProvider.future)).orders, 2);
      expect(await container.read(contentPagesProvider.future), hasLength(1));
      expect(
        (await container.read(contentPageProvider('faq').future)).body,
        'x',
      );
    });
  });
}
