import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/profile/domain/profile_entities.dart';
import 'package:ecomm/features/profile/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../profile_fixtures.dart';

void main() {
  late MockProfileRepository repository;

  setUpAll(registerProfileFallbacks);

  setUp(() {
    repository = MockProfileRepository();
    when(
      repository.preferences,
    ).thenAnswer((_) async => const UserPreferences());
  });

  bool switchValue(WidgetTester tester, String key) =>
      tester.widget<Switch>(find.byKey(Key(key))).value;

  testWidgets('affiche les préférences chargées', (tester) async {
    when(repository.preferences).thenAnswer(
      (_) async => const UserPreferences(
        language: AppLanguage.en,
        notifyEmail: false,
        notifySms: true,
      ),
    );
    await pumpScreen(tester, const SettingsScreen(), repository: repository);
    expect(find.text('English'), findsOneWidget);
    expect(switchValue(tester, 'settings-push'), isTrue);
    expect(switchValue(tester, 'settings-email'), isFalse);
    expect(switchValue(tester, 'settings-sms'), isTrue);
  });

  testWidgets('un switch envoie les préférences modifiées', (tester) async {
    when(
      () => repository.updatePreferences(any()),
    ).thenAnswer((_) async => const UserPreferences(notifySms: true));
    await pumpScreen(tester, const SettingsScreen(), repository: repository);

    await tapVisible(tester, find.byKey(const Key('settings-sms')));

    final sent =
        verify(() => repository.updatePreferences(captureAny())).captured.single
            as UserPreferences;
    expect(sent.notifySms, isTrue);
    expect(sent.notifyPush, isTrue);
    expect(switchValue(tester, 'settings-sms'), isTrue);
  });

  testWidgets('échec de l\'API : switch restauré et message affiché', (
    tester,
  ) async {
    when(
      () => repository.updatePreferences(any()),
    ).thenAnswer((_) async => throw const NetworkFailure());
    await pumpScreen(tester, const SettingsScreen(), repository: repository);

    await tapVisible(tester, find.byKey(const Key('settings-push')));

    expect(switchValue(tester, 'settings-push'), isTrue);
    expect(find.text(const NetworkFailure().message), findsOneWidget);
  });

  testWidgets('changement de langue via la feuille', (tester) async {
    when(
      () => repository.updatePreferences(any()),
    ).thenAnswer((_) async => const UserPreferences(language: AppLanguage.en));
    await pumpScreen(tester, const SettingsScreen(), repository: repository);

    await tapVisible(tester, find.byKey(const Key('settings-language')));
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    final sent =
        verify(() => repository.updatePreferences(captureAny())).captured.single
            as UserPreferences;
    expect(sent.language, AppLanguage.en);
  });

  testWidgets('préférences en erreur : message et Réessayer', (tester) async {
    when(repository.preferences).thenAnswer((_) async => throw Exception('x'));
    await pumpScreen(tester, const SettingsScreen(), repository: repository);
    expect(find.text('Préférences indisponibles.'), findsOneWidget);
    expect(switchValue(tester, 'settings-push'), isFalse);

    when(
      repository.preferences,
    ).thenAnswer((_) async => const UserPreferences());
    await tapVisible(tester, find.text('Réessayer'));
    expect(find.text('Préférences indisponibles.'), findsNothing);
    expect(switchValue(tester, 'settings-push'), isTrue);
  });

  testWidgets('les entrées appellent leurs callbacks', (tester) async {
    final taps = <String>[];
    await pumpScreen(
      tester,
      SettingsScreen(
        onChangePassword: () => taps.add('password'),
        onOpenAddresses: () => taps.add('addresses'),
        onOpenHelp: () => taps.add('help'),
        onContact: () => taps.add('contact'),
        onOpenPage: taps.add,
      ),
      repository: repository,
    );
    await tapVisible(tester, find.byKey(const Key('settings-password')));
    await tapVisible(tester, find.byKey(const Key('settings-addresses')));
    await tapVisible(tester, find.byKey(const Key('settings-help')));
    await tapVisible(tester, find.byKey(const Key('settings-contact')));
    await tapVisible(tester, find.text('Conditions générales'));
    await tapVisible(tester, find.text('Politique de confidentialité'));
    await tapVisible(tester, find.text('Mentions légales'));
    await tapVisible(tester, find.text('Suppression du compte'));
    expect(taps, [
      'password',
      'addresses',
      'help',
      'contact',
      'terms',
      'privacy-policy',
      'legal-notice',
      'account-deletion',
    ]);
  });

  testWidgets('déconnexion : confirmation puis onSignOut', (tester) async {
    var signedOut = 0;
    await pumpScreen(
      tester,
      SettingsScreen(onSignOut: () async => signedOut++),
      repository: repository,
    );
    await tapVisible(tester, find.byKey(const Key('settings-sign-out')));
    expect(find.text('Se déconnecter ?'), findsOneWidget);
    expect(signedOut, 0);

    // Annuler ne déconnecte pas.
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(signedOut, 0);

    await tapVisible(tester, find.byKey(const Key('settings-sign-out')));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Se déconnecter'),
      ),
    );
    await tester.pumpAndSettle();
    expect(signedOut, 1);
  });

  testWidgets('suppression du compte : dialog mot de passe puis callback', (
    tester,
  ) async {
    var deleted = 0;
    when(
      () => repository.deleteAccount(password: any(named: 'password')),
    ).thenAnswer((_) async {});
    await pumpScreen(
      tester,
      SettingsScreen(onAccountDeleted: () async => deleted++),
      repository: repository,
    );
    await tapVisible(tester, find.byKey(const Key('settings-delete-account')));
    expect(find.text('Supprimer mon compte ?'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('delete-account-password')),
        matching: find.byType(TextFormField),
      ),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('delete-account-confirm')));
    await tester.pumpAndSettle();

    verify(() => repository.deleteAccount(password: 'secret123')).called(1);
    expect(deleted, 1);
    expect(find.text('Supprimer mon compte ?'), findsNothing);
  });

  testWidgets('suppression annulée : pas de callback', (tester) async {
    var deleted = 0;
    await pumpScreen(
      tester,
      SettingsScreen(onAccountDeleted: () async => deleted++),
      repository: repository,
    );
    await tapVisible(tester, find.byKey(const Key('settings-delete-account')));
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(deleted, 0);
    verifyNever(
      () => repository.deleteAccount(password: any(named: 'password')),
    );
  });

  testWidgets('hasPassword: false affiche « Définir un mot de passe »', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const SettingsScreen(hasPassword: false),
      repository: repository,
    );
    expect(find.text('Définir un mot de passe'), findsOneWidget);
    expect(find.text('Changer le mot de passe'), findsNothing);
  });

  testWidgets('hasPassword: true affiche « Changer le mot de passe »', (
    tester,
  ) async {
    await pumpScreen(tester, const SettingsScreen(), repository: repository);
    expect(find.text('Changer le mot de passe'), findsOneWidget);
    expect(find.text('Définir un mot de passe'), findsNothing);
  });
}
