import 'package:ecomm/shared/widgets/app_text_field.dart';
import 'package:ecomm/shared/widgets/radio_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  group('RadioCard', () {
    testWidgets('titre, sous-titre et badge', (t) async {
      await t.pumpThemed(
        const RadioCard(
          title: 'Domicile',
          subtitle: '2–4 jours',
          badge: '600 DA',
          selected: false,
        ),
      );
      expect(find.text('Domicile'), findsOneWidget);
      expect(find.text('2–4 jours'), findsOneWidget);
      expect(find.text('600 DA'), findsOneWidget);
    });

    testWidgets('sans sous-titre ni badge', (t) async {
      await t.pumpThemed(const RadioCard(title: 'Seul', selected: false));
      expect(find.text('Seul'), findsOneWidget);
    });

    testWidgets('onTap appelé quand actif', (t) async {
      var taps = 0;
      await t.pumpThemed(
        RadioCard(title: 'Domicile', selected: false, onTap: () => taps++),
      );
      await t.tap(find.text('Domicile'));
      expect(taps, 1);
    });

    testWidgets('désactivée : onTap ignoré', (t) async {
      var taps = 0;
      await t.pumpThemed(
        RadioCard(
          title: 'Domicile',
          selected: true,
          enabled: false,
          onTap: () => taps++,
        ),
      );
      await t.tap(find.text('Domicile'));
      expect(taps, 0);
    });
  });

  group('AppTextField : readOnly / onTap / prefixText', () {
    testWidgets('readOnly : la saisie est refusée, onTap déclenché', (t) async {
      var taps = 0;
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await t.pumpThemed(
        AppTextField(
          controller: controller,
          label: 'Wilaya',
          readOnly: true,
          onTap: () => taps++,
        ),
      );
      await t.tap(find.byType(TextFormField));
      expect(taps, 1);
      expect(t.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    });

    testWidgets('prefixText toujours visible sans focus', (t) async {
      await t.pumpThemed(
        const AppTextField(label: 'Tél', prefixText: 'DZ +213 | '),
      );
      expect(find.text('DZ +213 | '), findsOneWidget);
    });

    testWidgets('sans prefixText : pas de préfixe', (t) async {
      await t.pumpThemed(const AppTextField(label: 'Tél'));
      expect(find.text('DZ +213 | '), findsNothing);
    });
  });
}
