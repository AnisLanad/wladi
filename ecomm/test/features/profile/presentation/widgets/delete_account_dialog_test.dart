import 'package:ecomm/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../profile_fixtures.dart';

void main() {
  late MockProfileRepository repository;
  bool? result;

  setUp(() {
    repository = MockProfileRepository();
    result = null;
  });

  Future<void> open(WidgetTester tester, {bool hasPassword = true}) async {
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => result = await showDeleteAccountDialog(
                context,
                hasPassword: hasPassword,
              ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
      repository: repository,
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(
    WidgetTester tester, [
    String password = 'secret123',
  ]) async {
    if (password.isNotEmpty) {
      await tester.enterText(find.byType(TextFormField), password);
    }
    await tester.tap(find.byKey(const Key('delete-account-confirm')));
    await tester.pumpAndSettle();
  }

  testWidgets('mot de passe vide : validation locale, aucun appel', (
    tester,
  ) async {
    await open(tester);
    await submit(tester, '');
    expect(find.text('Champ obligatoire'), findsOneWidget);
    verifyNever(
      () => repository.deleteAccount(password: any(named: 'password')),
    );
  });

  testWidgets('succès : ferme le dialog avec true', (tester) async {
    when(
      () => repository.deleteAccount(password: any(named: 'password')),
    ).thenAnswer((_) async {});
    await open(tester);
    await submit(tester);
    expect(result, isTrue);
    expect(find.byType(DeleteAccountDialog), findsNothing);
  });

  testWidgets('Annuler ferme avec false', (tester) async {
    await open(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('ACTIVE_ORDERS : alerte affichée, dialog reste ouvert', (
    tester,
  ) async {
    when(
      () => repository.deleteAccount(password: any(named: 'password')),
    ).thenAnswer((_) async => throw activeOrders);
    await open(tester);
    await submit(tester);
    expect(find.text(activeOrders.message), findsOneWidget);
    expect(find.byType(DeleteAccountDialog), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('INVALID_PASSWORD : erreur sur le champ mot de passe', (
    tester,
  ) async {
    when(
      () => repository.deleteAccount(password: any(named: 'password')),
    ).thenAnswer((_) async => throw invalidPassword);
    await open(tester);
    await submit(tester);
    expect(find.text(invalidPassword.message), findsOneWidget);
    expect(find.byType(DeleteAccountDialog), findsOneWidget);
  });

  testWidgets('hasPassword: true affiche le champ mot de passe', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const Key('delete-account-password')), findsOneWidget);
  });

  testWidgets('compte Google : pas de champ, envoie password vide', (
    tester,
  ) async {
    when(
      () => repository.deleteAccount(password: any(named: 'password')),
    ).thenAnswer((_) async {});
    await open(tester, hasPassword: false);
    expect(find.byKey(const Key('delete-account-password')), findsNothing);
    expect(find.byType(TextFormField), findsNothing);

    await submit(tester, '');

    verify(() => repository.deleteAccount(password: '')).called(1);
    expect(result, isTrue);
  });
}
