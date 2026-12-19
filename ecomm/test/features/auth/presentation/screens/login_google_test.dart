import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/auth/domain/social_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'login_screen_test.dart';

void main() {
  late MockAuthRepository repository;
  late MockSocialSignIn social;

  setUp(() {
    repository = MockAuthRepository();
    social = MockSocialSignIn();
    when(repository.hasSession).thenAnswer((_) async => false);
    when(social.prepare).thenAnswer((_) async {});
  });

  final googleButton = find.byKey(const Key('login-google'));

  Future<void> pump(WidgetTester tester) =>
      pumpLogin(tester, repository, social: social);

  testWidgets('affiche le separateur « ou » et le bouton Google', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('ou'), findsOneWidget);
    expect(find.text('Continuer avec Google'), findsOneWidget);
    expect(googleButton, findsOneWidget);
  });

  testWidgets('prepare() est appele a l\'ouverture', (tester) async {
    await pump(tester);

    verify(social.prepare).called(1);
  });

  testWidgets('tap : signInWithGoogle appele, session ouverte', (tester) async {
    when(repository.signInWithGoogle).thenAnswer((_) async => testUser);
    await pump(tester);

    await tester.tap(googleButton);
    await tester.pumpAndSettle();

    verify(repository.signInWithGoogle).called(1);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets(
    'chargement : bouton desactive (pas de double appel), formulaire desactive',
    (tester) async {
      final completer = Completer<Null>();
      when(repository.signInWithGoogle).thenAnswer((_) => completer.future);
      await pump(tester);

      await tester.tap(googleButton);
      await tester.pump();
      await tester.tap(googleButton);
      await tester.pump();

      verify(repository.signInWithGoogle).called(1);
      expect(
        find.descendant(
          of: googleButton,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      final fields = tester.widgetList<TextField>(find.byType(TextField));
      expect(fields, isNotEmpty);
      expect(fields.every((f) => f.enabled == false), isTrue);

      completer.complete();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Failure : son message s\'affiche dans l\'alerte', (
    tester,
  ) async {
    when(repository.signInWithGoogle).thenAnswer(
      (_) async => throw const UnauthorizedFailure(
        'Connexion avec Google refusée. Réessayez.',
        'INVALID_SOCIAL_TOKEN',
      ),
    );
    await pump(tester);

    await tester.tap(googleButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Connexion avec Google refusée. Réessayez.'),
      findsOneWidget,
    );
  });

  testWidgets('annulation : aucune erreur affichee', (tester) async {
    when(repository.signInWithGoogle).thenAnswer((_) async => null);
    await pump(tester);

    await tester.tap(googleButton);
    await tester.pumpAndSettle();

    verify(repository.signInWithGoogle).called(1);
    expect(find.text('HOME'), findsNothing);
    expect(find.textContaining('refusée'), findsNothing);
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('soumettre le formulaire email efface l\'erreur Google', (
    tester,
  ) async {
    when(
      repository.signInWithGoogle,
    ).thenAnswer((_) async => throw const NetworkFailure());
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => throw const NetworkFailure('Autre erreur.'));
    await pump(tester);

    await tester.tap(googleButton);
    await tester.pumpAndSettle();
    expect(find.text(const NetworkFailure().message), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'sara@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text(const NetworkFailure().message), findsNothing);
  });

  test('SocialSignIn est une interface mockable', () {
    expect(social, isA<SocialSignIn>());
  });
}
