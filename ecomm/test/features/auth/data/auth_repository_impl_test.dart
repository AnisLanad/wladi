import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/storage/token_storage.dart';
import 'package:ecomm/features/auth/data/auth_repository_impl.dart';
import 'package:ecomm/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ecomm/features/auth/data/models/user_model.dart';
import 'package:ecomm/features/auth/domain/auth_repository.dart';
import 'package:ecomm/features/auth/domain/social_sign_in.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockTokenStorage extends Mock implements TokenStorage {}

class MockSocialSignIn extends Mock implements SocialSignIn {}

void main() {
  late MockAuthRemoteDataSource remote;
  late MockTokenStorage tokens;
  late MockSocialSignIn social;
  late AuthRepositoryImpl repository;

  const userJson = UserModel(
    id: 'u-1',
    email: 'sara@example.com',
    role: 'customer',
  );
  const session = AuthSessionModel(
    access: 'access-1',
    refresh: 'refresh-1',
    user: userJson,
  );

  setUpAll(() {
    registerFallbackValue(
      const StoredTokens(
        access: 'fallback-access',
        refresh: 'fallback-refresh',
      ),
    );
  });

  setUp(() {
    remote = MockAuthRemoteDataSource();
    tokens = MockTokenStorage();
    social = MockSocialSignIn();
    repository = AuthRepositoryImpl(remote, tokens, social);
    when(() => tokens.save(any())).thenAnswer((_) async {});
    when(tokens.clear).thenAnswer((_) async {});
  });

  group('signIn', () {
    test(
      'normalise l\'email, stocke les jetons et retourne l\'utilisateur',
      () async {
        when(
          () => remote.login('sara@example.com', 'secret123'),
        ).thenAnswer((_) async => session);

        final user = await repository.signIn(
          email: ' Sara@Example.com ',
          password: 'secret123',
        );

        expect(user.email, 'sara@example.com');
        // `StoredTokens` n'a pas d'`==` : on capture l'argument plutot que de
        // comparer par egalite de valeur.
        final saved =
            verify(() => tokens.save(captureAny())).captured.single
                as StoredTokens;
        expect(saved.access, 'access-1');
        expect(saved.refresh, 'refresh-1');
      },
    );
  });

  group('verifyEmail', () {
    test('stocke les jetons et retourne l\'utilisateur', () async {
      when(
        () => remote.verifyEmail('sara@example.com', '123456'),
      ).thenAnswer((_) async => session);

      final user = await repository.verifyEmail(
        email: 'sara@example.com',
        code: '123456',
      );

      expect(user.id, 'u-1');
      verify(() => tokens.save(any())).called(1);
    });
  });

  group('register', () {
    test('n\'envoie pas le champ phone quand il est vide', () async {
      when(() => remote.register(any())).thenAnswer((_) async {});

      await repository.register(
        const RegisterParams(
          email: 'Sara@Example.com',
          password: 'secret123',
          firstName: 'Sara',
          lastName: 'Ali',
          phone: '',
        ),
      );

      final body =
          verify(() => remote.register(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(body.containsKey('phone'), isFalse);
      expect(body['email'], 'sara@example.com');
      expect(body['first_name'], 'Sara');
      expect(body['last_name'], 'Ali');
    });

    test('envoie le telephone trim quand il est renseigne', () async {
      when(() => remote.register(any())).thenAnswer((_) async {});

      await repository.register(
        const RegisterParams(
          email: 'sara@example.com',
          password: 'secret123',
          firstName: 'Sara',
          lastName: 'Ali',
          phone: ' 0555123456 ',
        ),
      );

      final body =
          verify(() => remote.register(captureAny())).captured.single
              as Map<String, dynamic>;
      expect(body['phone'], '0555123456');
    });
  });

  group('signOut', () {
    test('purge d\'abord puis revoque le refresh token', () async {
      when(tokens.readRefresh).thenAnswer((_) async => 'refresh-1');
      when(() => remote.logout(any())).thenAnswer((_) async {});

      await repository.signOut();

      verifyInOrder([tokens.clear, () => remote.logout('refresh-1')]);
    });

    test('ignore les erreurs reseau lors de la revocation', () async {
      when(tokens.readRefresh).thenAnswer((_) async => 'refresh-1');
      when(
        () => remote.logout(any()),
      ).thenThrow(Exception('reseau indisponible'));

      await expectLater(repository.signOut(), completes);
      verify(tokens.clear).called(1);
    });

    test('n\'appelle pas logout si aucun refresh n\'est stocke', () async {
      when(tokens.readRefresh).thenAnswer((_) async => null);

      await repository.signOut();

      verifyNever(() => remote.logout(any()));
    });
  });

  group('signInWithGoogle', () {
    test(
      'jeton obtenu : googleLogin, jetons stockes, utilisateur retourne',
      () async {
        when(social.googleIdToken).thenAnswer((_) async => 'firebase-jwt');
        when(
          () => remote.googleLogin('firebase-jwt'),
        ).thenAnswer((_) async => session);

        final user = await repository.signInWithGoogle();

        expect(user?.id, 'u-1');
        verify(() => remote.googleLogin('firebase-jwt')).called(1);
        final saved =
            verify(() => tokens.save(captureAny())).captured.single
                as StoredTokens;
        expect(saved.access, 'access-1');
        expect(saved.refresh, 'refresh-1');
      },
    );

    test('annulation : null, aucun appel reseau, rien de stocke', () async {
      when(social.googleIdToken).thenAnswer((_) async => null);

      expect(await repository.signInWithGoogle(), isNull);

      verifyNever(() => remote.googleLogin(any()));
      verifyNever(() => tokens.save(any()));
    });

    test('Failure du SocialSignIn propagee, rien de stocke', () async {
      when(social.googleIdToken).thenThrow(const NetworkFailure());

      await expectLater(
        repository.signInWithGoogle(),
        throwsA(isA<NetworkFailure>()),
      );
      verifyNever(() => remote.googleLogin(any()));
      verifyNever(() => tokens.save(any()));
    });

    test('Failure de l\'API propagee, rien de stocke', () async {
      when(social.googleIdToken).thenAnswer((_) async => 'firebase-jwt');
      when(() => remote.googleLogin(any())).thenThrow(
        const UnauthorizedFailure('Refusee.', 'INVALID_SOCIAL_TOKEN'),
      );

      await expectLater(
        repository.signInWithGoogle(),
        throwsA(isA<UnauthorizedFailure>()),
      );
      verifyNever(() => tokens.save(any()));
    });
  });

  group('fetchCurrentUser', () {
    test('retourne l\'entite mappee depuis /me', () async {
      when(remote.me).thenAnswer((_) async => userJson);

      final user = await repository.fetchCurrentUser();

      expect(user.email, 'sara@example.com');
    });
  });

  group('hasSession', () {
    test('true si des jetons sont stockes', () async {
      when(
        tokens.read,
      ).thenAnswer((_) async => const StoredTokens(access: 'a', refresh: 'r'));

      expect(await repository.hasSession(), isTrue);
    });

    test('false si aucun jeton n\'est stocke', () async {
      when(tokens.read).thenAnswer((_) async => null);

      expect(await repository.hasSession(), isFalse);
    });
  });
}
