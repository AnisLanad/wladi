import 'package:ecomm/features/profile/presentation/screens/change_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../profile_fixtures.dart';

void main() {
  late MockProfileRepository repository;
  var changed = 0;

  setUp(() {
    repository = MockProfileRepository();
    changed = 0;
  });

  Future<void> pump(WidgetTester tester) => pumpScreen(
    tester,
    ChangePasswordScreen(onChanged: () => changed++),
    repository: repository,
  );

  Finder field(int i) => find.byType(TextFormField).at(i);

  Future<void> fill(
    WidgetTester tester, {
    String current = 'ancien123',
    String next = 'nouveau123',
    String confirm = 'nouveau123',
  }) async {
    await tester.enterText(field(0), current);
    await tester.enterText(field(1), next);
    await tester.enterText(field(2), confirm);
  }

  testWidgets('champs vides : erreurs locales', (tester) async {
    await pump(tester);
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text('Champ obligatoire'), findsNWidgets(3));
    verifyNever(
      () => repository.changePassword(
        currentPassword: any(named: 'currentPassword'),
        newPassword: any(named: 'newPassword'),
      ),
    );
  });

  testWidgets('confirmation différente refusée', (tester) async {
    await pump(tester);
    await fill(tester, confirm: 'autre12345');
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text('Les mots de passe ne correspondent pas'), findsOneWidget);
  });

  testWidgets('nouveau mot de passe trop court / identique à l\'actuel', (
    tester,
  ) async {
    await pump(tester);
    await fill(tester, next: 'court', confirm: 'court');
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text('Au moins 8 caractères'), findsOneWidget);

    await fill(
      tester,
      current: 'meme12345',
      next: 'meme12345',
      confirm: 'meme12345',
    );
    await tapVisible(tester, find.text('Enregistrer'));
    expect(
      find.text('Le nouveau mot de passe doit être différent'),
      findsOneWidget,
    );
  });

  testWidgets('succès : appel du dépôt, snackbar et onChanged', (tester) async {
    when(
      () => repository.changePassword(
        currentPassword: any(named: 'currentPassword'),
        newPassword: any(named: 'newPassword'),
      ),
    ).thenAnswer((_) async {});
    await pump(tester);
    await fill(tester);
    await tapVisible(tester, find.text('Enregistrer'));
    verify(
      () => repository.changePassword(
        currentPassword: 'ancien123',
        newPassword: 'nouveau123',
      ),
    ).called(1);
    expect(changed, 1);
    expect(find.text('Mot de passe modifié.'), findsOneWidget);
  });

  testWidgets('INVALID_PASSWORD affiché sur le champ actuel', (tester) async {
    when(
      () => repository.changePassword(
        currentPassword: any(named: 'currentPassword'),
        newPassword: any(named: 'newPassword'),
      ),
    ).thenAnswer((_) async => throw invalidPassword);
    await pump(tester);
    await fill(tester);
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text(invalidPassword.message), findsOneWidget);
    expect(changed, 0);
  });

  group('compte Google (hasPassword: false)', () {
    Future<void> pumpGoogle(WidgetTester tester) => pumpScreen(
      tester,
      ChangePasswordScreen(hasPassword: false, onChanged: () => changed++),
      repository: repository,
    );

    testWidgets('pas de champ actuel, titre « Définir un mot de passe »', (
      tester,
    ) async {
      await pumpGoogle(tester);
      expect(find.text('Mot de passe actuel'), findsNothing);
      expect(find.text('Définir un mot de passe'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('envoie currentPassword vide', (tester) async {
      when(
        () => repository.changePassword(
          currentPassword: any(named: 'currentPassword'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenAnswer((_) async {});
      await pumpGoogle(tester);
      await tester.enterText(field(0), 'nouveau123');
      await tester.enterText(field(1), 'nouveau123');
      await tapVisible(tester, find.text('Enregistrer'));
      verify(
        () => repository.changePassword(
          currentPassword: '',
          newPassword: 'nouveau123',
        ),
      ).called(1);
      expect(changed, 1);
      expect(find.text('Mot de passe défini.'), findsOneWidget);
    });
  });

  testWidgets('hasPassword: true (defaut) garde le champ actuel', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Mot de passe actuel'), findsOneWidget);
    expect(find.text('Changer le mot de passe'), findsOneWidget);
  });
}
