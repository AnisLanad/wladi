import 'package:ecomm/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('affiche le label avec un asterisque si isRequired', (
    tester,
  ) async {
    await tester.pumpThemed(
      const AppTextField(label: 'Prénom', isRequired: true),
    );

    expect(find.textContaining('Prénom'), findsOneWidget);
    expect(find.textContaining('*'), findsOneWidget);
  });

  testWidgets('n affiche pas d asterisque si isRequired est false', (
    tester,
  ) async {
    await tester.pumpThemed(const AppTextField(label: 'Prénom'));

    expect(find.textContaining('*'), findsNothing);
  });

  testWidgets('affiche errorText', (tester) async {
    await tester.pumpThemed(
      const AppTextField(label: 'Email', errorText: 'Adresse invalide'),
    );

    expect(find.text('Adresse invalide'), findsOneWidget);
  });

  testWidgets('bouton afficher / masquer bascule obscureText', (tester) async {
    await tester.pumpThemed(
      const AppTextField(label: 'Mot de passe', obscureText: true),
    );

    var field = tester.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    field = tester.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('desactive n est pas editable', (tester) async {
    final controller = TextEditingController();
    await tester.pumpThemed(
      AppTextField(label: 'Email', controller: controller, enabled: false),
    );

    await tester.enterText(find.byType(TextField), 'test@test.com');
    await tester.pump();

    expect(controller.text, isEmpty);
  });
}
