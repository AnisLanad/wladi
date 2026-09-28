import 'package:ecomm/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_app.dart';

void main() {
  testWidgets('affiche le nom et l\'email de l\'utilisateur', (tester) async {
    await tester.pumpThemed(
      const ProfileScreen(displayName: 'Sara Ali', email: 'sara@example.com'),
    );

    expect(find.text('Sara Ali'), findsOneWidget);
    expect(find.text('sara@example.com'), findsOneWidget);
  });

  testWidgets('confirmer la deconnexion appelle onSignOut', (tester) async {
    var signedOut = false;

    await tester.pumpThemed(
      ProfileScreen(
        displayName: 'Sara Ali',
        email: 'sara@example.com',
        onSignOut: () async => signedOut = true,
      ),
    );

    await tester.tap(find.text('Se déconnecter').first);
    await tester.pumpAndSettle();

    expect(find.text('Se déconnecter ?'), findsOneWidget);

    await tester.tap(find.text('Se déconnecter').last);
    await tester.pumpAndSettle();

    expect(signedOut, isTrue);
  });

  testWidgets('annuler la deconnexion n\'appelle pas onSignOut', (
    tester,
  ) async {
    var signedOut = false;

    await tester.pumpThemed(
      ProfileScreen(
        displayName: 'Sara Ali',
        email: 'sara@example.com',
        onSignOut: () async => signedOut = true,
      ),
    );

    await tester.tap(find.text('Se déconnecter').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(signedOut, isFalse);
  });

  testWidgets('sans onSignOut, aucun bouton de deconnexion', (tester) async {
    await tester.pumpThemed(
      const ProfileScreen(displayName: 'Sara Ali', email: 'sara@example.com'),
    );

    expect(find.text('Se déconnecter'), findsNothing);
  });
}
