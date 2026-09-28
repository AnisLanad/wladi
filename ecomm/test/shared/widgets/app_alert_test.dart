import 'package:ecomm/core/theme/app_colors.dart';
import 'package:ecomm/shared/widgets/app_alert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

Color _backgroundOf(WidgetTester tester) =>
    (tester.widget<Container>(find.byType(Container)).decoration
            as BoxDecoration)
        .color!;

void main() {
  testWidgets('success : fond alertSuccessBg, titre et message affiches', (
    tester,
  ) async {
    await tester.pumpThemed(
      const AppAlert.success(title: 'Bravo', message: 'Commande validee'),
    );

    expect(find.text('Bravo'), findsOneWidget);
    expect(find.text('Commande validee'), findsOneWidget);
    expect(_backgroundOf(tester), AppColors.alertSuccessBg);
  });

  testWidgets('warning : fond alertWarningBg', (tester) async {
    await tester.pumpThemed(const AppAlert.warning(message: 'Stock faible'));

    expect(find.text('Stock faible'), findsOneWidget);
    expect(_backgroundOf(tester), AppColors.alertWarningBg);
  });

  testWidgets('error : fond alertErrorBg', (tester) async {
    await tester.pumpThemed(const AppAlert.error(message: 'Echec du paiement'));

    expect(find.text('Echec du paiement'), findsOneWidget);
    expect(_backgroundOf(tester), AppColors.alertErrorBg);
  });

  testWidgets('onClose est appele au tap sur la croix', (tester) async {
    var closed = false;
    await tester.pumpThemed(
      AppAlert.error(message: 'Erreur', onClose: () => closed = true),
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(closed, isTrue);
  });

  testWidgets('pas de croix si onClose est null', (tester) async {
    await tester.pumpThemed(const AppAlert.error(message: 'Erreur'));

    expect(find.byIcon(Icons.close), findsNothing);
  });
}
