import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/data/auth_repository_impl.dart';
import 'package:ecomm/features/auth/domain/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/auth_router_test_helper.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

Future<void> pumpRegister(
  WidgetTester tester,
  AuthRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: ref.watch(testAuthRouterProvider),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Rejoint l'ecran d'inscription depuis la connexion.
  await tester.tap(find.text("S'inscrire"));
  await tester.pumpAndSettle();
}

/// Fait defiler le formulaire jusqu'a rendre le finder visible avant d'agir.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

Future<void> _fillValidForm(
  WidgetTester tester, {
  String email = 'sara@example.com',
  String phone = '0555123456',
}) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Prénom'), 'Sara');
  await tester.enterText(find.widgetWithText(TextFormField, 'Nom'), 'Ali');
  await tester.enterText(
    find.widgetWithText(TextFormField, 'votre@email.com'),
    email,
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, '05 55 12 34 56'),
    phone,
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, '8 caractères minimum'),
    'secret123',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Saisissez-le à nouveau'),
    'secret123',
  );
  await _tapVisible(tester, find.byKey(const Key('terms-checkbox')));
  await tester.pump();
}

void main() {
  late MockAuthRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const RegisterParams(
        email: 'fallback@example.com',
        password: 'fallback123',
        firstName: 'F',
        lastName: 'L',
      ),
    );
  });

  setUp(() {
    repository = MockAuthRepository();
    when(repository.hasSession).thenAnswer((_) async => false);
  });

  testWidgets('les CGU sont obligatoires', (tester) async {
    await pumpRegister(tester, repository);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Prénom'),
      'Sara',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Nom'), 'Ali');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'votre@email.com'),
      'sara@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '8 caractères minimum'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Saisissez-le à nouveau'),
      'secret123',
    );

    await _tapVisible(tester, find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(
      find.text('Vous devez accepter les conditions générales'),
      findsOneWidget,
    );
    verifyNever(() => repository.register(any()));
  });

  testWidgets('confirmation differente du mot de passe -> erreur locale', (
    tester,
  ) async {
    await pumpRegister(tester, repository);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Prénom'),
      'Sara',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Nom'), 'Ali');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'votre@email.com'),
      'sara@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '8 caractères minimum'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Saisissez-le à nouveau'),
      'autrechose',
    );
    await _tapVisible(tester, find.byKey(const Key('terms-checkbox')));
    await tester.pump();
    await _tapVisible(tester, find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(find.text('Les mots de passe ne correspondent pas'), findsOneWidget);
  });

  testWidgets('EMAIL_TAKEN affiche l\'erreur sur le champ email', (
    tester,
  ) async {
    when(() => repository.register(any())).thenThrow(
      const ConflictFailure(
        'Un compte existe déjà avec cet email.',
        code: 'EMAIL_TAKEN',
      ),
    );

    await pumpRegister(tester, repository);
    await _fillValidForm(tester);

    await _tapVisible(tester, find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(find.text('Un compte existe déjà avec cet email.'), findsOneWidget);
  });

  testWidgets('le telephone est obligatoire', (tester) async {
    await pumpRegister(tester, repository);
    await _fillValidForm(tester, phone: '');

    await _tapVisible(tester, find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(find.text('Champ obligatoire'), findsOneWidget);
    verifyNever(() => repository.register(any()));
  });

  testWidgets('un telephone invalide est refuse', (tester) async {
    await pumpRegister(tester, repository);
    await _fillValidForm(tester, phone: 'abc');

    await _tapVisible(tester, find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(find.text('Numéro de téléphone invalide'), findsOneWidget);
    verifyNever(() => repository.register(any()));
  });

  testWidgets('succes : navigue vers la verification de l\'email', (
    tester,
  ) async {
    when(() => repository.register(any())).thenAnswer((_) async {});

    await pumpRegister(tester, repository);
    await _fillValidForm(tester);

    await _tapVisible(tester, find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    verify(() => repository.register(any())).called(1);
    expect(find.text('Vérifiez votre email'), findsOneWidget);
  });
}
