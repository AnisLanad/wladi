import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/data/auth_repository_impl.dart';
import 'package:ecomm/features/auth/data/social/firebase_social_sign_in.dart';
import 'package:ecomm/features/auth/domain/auth_repository.dart';
import 'package:ecomm/features/auth/domain/social_sign_in.dart';
import 'package:ecomm/features/auth/domain/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/auth_router_test_helper.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSocialSignIn extends Mock implements SocialSignIn {}

SocialSignIn quietSocial() {
  final social = MockSocialSignIn();
  when(social.prepare).thenAnswer((_) async {});
  return social;
}

const testUser = User(id: 'u-1', email: 'sara@example.com', isVerified: true);

Future<void> pumpLogin(
  WidgetTester tester,
  AuthRepository repository, {
  SocialSignIn? social,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        socialSignInProvider.overrideWithValue(social ?? quietSocial()),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: ref.watch(testAuthRouterProvider),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
    when(repository.hasSession).thenAnswer((_) async => false);
  });

  testWidgets(
    'validation locale : champs vides -> messages, aucun appel reseau',
    (tester) async {
      await pumpLogin(tester, repository);

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Champ obligatoire'), findsWidgets);
      verifyNever(
        () => repository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    },
  );

  testWidgets('succes : appelle signIn avec l\'email normalise', (
    tester,
  ) async {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => testUser);

    await pumpLogin(tester, repository);

    await tester.enterText(
      find.byType(TextFormField).first,
      ' Sara@Example.com ',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    verify(
      () => repository.signIn(email: 'sara@example.com', password: 'secret123'),
    ).called(1);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('INVALID_CREDENTIALS affiche l\'alerte d\'erreur', (
    tester,
  ) async {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      const UnauthorizedFailure(
        'Email ou mot de passe incorrect.',
        'INVALID_CREDENTIALS',
      ),
    );

    await pumpLogin(tester, repository);

    await tester.enterText(
      find.byType(TextFormField).first,
      'sara@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'mauvais123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Email ou mot de passe incorrect.'), findsOneWidget);
  });

  testWidgets('EMAIL_NOT_VERIFIED navigue vers l\'ecran de verification', (
    tester,
  ) async {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      const ForbiddenFailure(
        'Votre email n\'est pas encore vérifié.',
        'EMAIL_NOT_VERIFIED',
      ),
    );

    await pumpLogin(tester, repository);

    await tester.enterText(
      find.byType(TextFormField).first,
      'sara@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Vérifiez votre email'), findsOneWidget);
  });
}
