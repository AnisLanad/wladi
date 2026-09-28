import 'package:ecomm/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets("l'app démarre sur l'accueil avec la bottom nav", (tester) async {
    final storage = MockTokenStorage();
    when(storage.read).thenAnswer((_) async => null);

    await tester.pumpWidget(
      ProviderScope(
        overrides: await baseOverrides(tokenStorage: storage),
        child: const LajouziApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accueil'), findsWidgets);
    expect(find.text('Panier'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
