import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/data/auth_repository_impl.dart';
import 'package:ecomm/features/auth/domain/auth_repository.dart';
import 'package:ecomm/features/auth/domain/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/auth_router_test_helper.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const testUser = User(id: 'u-1', email: 'sara@example.com', isVerified: true);

Future<void> pumpVerify(WidgetTester tester, AuthRepository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: Consumer(
        builder: (context, ref, _) {
          final router = ref.watch(testAuthRouterProvider);
          // Rejoint directement l'ecran de verification.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            router.goNamed(
              'verify-email',
              queryParameters: {'email': 'sara@example.com'},
            );
          });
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
    when(
      () => repository.resendVerificationCode(any()),
    ).thenAnswer((_) async {});
  });

  testWidgets('saisir les 6 chiffres soumet automatiquement', (tester) async {
    when(
      () => repository.verifyEmail(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => testUser);

    await pumpVerify(tester, repository);

    await tester.enterText(find.byKey(const Key('otp-input')), '123456');
    await tester.pumpAndSettle();

    verify(
      () => repository.verifyEmail(email: 'sara@example.com', code: '123456'),
    ).called(1);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('INVALID_CODE affiche l\'erreur et vide le champ', (
    tester,
  ) async {
    when(
      () => repository.verifyEmail(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenThrow(
      const BusinessFailure(
        'Code incorrect. Vérifiez-le et réessayez.',
        code: 'INVALID_CODE',
      ),
    );

    await pumpVerify(tester, repository);

    await tester.enterText(find.byKey(const Key('otp-input')), '000000');
    await tester.pumpAndSettle();

    expect(
      find.text('Code incorrect. Vérifiez-le et réessayez.'),
      findsOneWidget,
    );
    final field = tester.widget<TextField>(find.byKey(const Key('otp-input')));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('le bouton renvoyer est desactive pendant le compte a rebours', (
    tester,
  ) async {
    await pumpVerify(tester, repository);

    expect(find.text('Renvoyer le code dans 60 s'), findsOneWidget);
    final button = find.ancestor(
      of: find.text('Renvoyer le code dans 60 s'),
      matching: find.byType(TextButton),
    );
    expect(tester.widget<TextButton>(button).onPressed, isNull);
  });
}
