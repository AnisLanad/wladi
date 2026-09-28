import 'package:ecomm/core/theme/app_colors.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('appelle onPressed au tap (primary)', (tester) async {
    var tapped = false;
    await tester.pumpThemed(
      AppButton(label: 'Valider', onPressed: () => tapped = true),
    );

    await tester.tap(find.text('Valider'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('est desactive quand onPressed est null', (tester) async {
    await tester.pumpThemed(const AppButton(label: 'Valider', onPressed: null));

    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('isLoading affiche un loader et bloque le tap', (tester) async {
    var tapped = false;
    await tester.pumpThemed(
      AppButton(
        label: 'Valider',
        onPressed: () => tapped = true,
        isLoading: true,
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Valider'), findsNothing);

    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(button.onPressed, isNull);
    expect(tapped, isFalse);
  });

  testWidgets('fond primaire = buttonPrimaryBg quand actif', (tester) async {
    await tester.pumpThemed(AppButton(label: 'Valider', onPressed: () {}));

    final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
    final color = style.backgroundColor!.resolve({});

    expect(color, AppColors.buttonPrimaryBg);
  });

  testWidgets('fond primaire desactive = buttonPrimaryBgDisabled', (
    tester,
  ) async {
    await tester.pumpThemed(const AppButton(label: 'Valider', onPressed: null));

    final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
    final color = style.backgroundColor!.resolve({WidgetState.disabled});

    expect(color, AppColors.buttonPrimaryBgDisabled);
  });

  testWidgets('variante secondary appelle bien onPressed', (tester) async {
    var tapped = false;
    await tester.pumpThemed(
      AppButton.secondary(label: 'Annuler', onPressed: () => tapped = true),
    );

    await tester.tap(find.text('Annuler'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('variante tertiary appelle bien onPressed', (tester) async {
    var tapped = false;
    await tester.pumpThemed(
      AppButton.tertiary(label: 'Ignorer', onPressed: () => tapped = true),
    );

    await tester.tap(find.text('Ignorer'));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
