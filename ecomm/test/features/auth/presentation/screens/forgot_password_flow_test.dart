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

Future<void> pumpForgot(WidgetTester tester, AuthRepository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: Consumer(
        builder: (context, ref, _) {
          final router = ref.watch(testAuthRouterProvider);
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => router.goNamed('forgot-password'),
          );
          return MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          );
        },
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

  testWidgets('enchainement complet : email -> code -> nouveau mdp -> succes', (
    tester,
  ) async {
    when(() => repository.requestPasswordReset(any())).thenAnswer((_) async {});
    when(
      () => repository.checkResetCode(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => repository.resetPassword(
        email: any(named: 'email'),
        code: any(named: 'code'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});

    await pumpForgot(tester, repository);
    expect(find.text('Mot de passe oublié'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'sara@example.com',
    );
    await tester.tap(find.text('Envoyer le code'));
    await tester.pumpAndSettle();

    verify(() => repository.requestPasswordReset('sara@example.com')).called(1);
    expect(find.text('Saisissez le code'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('otp-input')), '654321');
    await tester.pumpAndSettle();

    verify(
      () =>
          repository.checkResetCode(email: 'sara@example.com', code: '654321'),
    ).called(1);
    expect(
      find.text('Choisissez un mot de passe d’au moins 8 caractères.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).first, 'nouveaumdp123');
    await tester.enterText(find.byType(TextFormField).at(1), 'nouveaumdp123');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    verify(
      () => repository.resetPassword(
        email: 'sara@example.com',
        code: '654321',
        password: 'nouveaumdp123',
      ),
    ).called(1);
    expect(find.text('Mot de passe modifié'), findsOneWidget);

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Bonjour ! Bienvenue chez Lajouzi'), findsOneWidget);
  });

  testWidgets('code de reinitialisation invalide -> erreur 422', (
    tester,
  ) async {
    when(() => repository.requestPasswordReset(any())).thenAnswer((_) async {});
    when(
      () => repository.checkResetCode(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenThrow(const BusinessFailure('Code invalide.', code: 'INVALID_CODE'));

    await pumpForgot(tester, repository);
    await tester.enterText(
      find.byType(TextFormField).first,
      'sara@example.com',
    );
    await tester.tap(find.text('Envoyer le code'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('otp-input')), '000000');
    await tester.pumpAndSettle();

    expect(
      find.text('Code incorrect. Vérifiez-le et réessayez.'),
      findsWidgets,
    );
  });
}
