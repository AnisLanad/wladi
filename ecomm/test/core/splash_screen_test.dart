import 'package:ecomm/core/presentation/splash_screen.dart';
import 'package:ecomm/core/theme/app_colors.dart';
import 'package:ecomm/shared/widgets/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('fond bleu Wladi, icône + mot-symbole blancs et loader', (
    tester,
  ) async {
    await tester.pumpThemed(const SplashScreen());

    final scaffold = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(SplashScreen),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.backgroundColor, AppColors.bgMain);

    final logos = tester.widgetList<AppLogo>(find.byType(AppLogo)).toList();
    expect(logos, hasLength(2));
    final mark = logos.singleWhere((l) => l.markOnly);
    // Même taille que l'icône du splash natif (transition sans saut).
    expect(mark.height, 96);
    expect(logos.every((l) => l.color == AppColors.iconInverse), isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Wladi'), findsNothing);
  });
}
