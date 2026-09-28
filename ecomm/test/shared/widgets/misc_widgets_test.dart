import 'package:ecomm/core/theme/app_colors.dart';
import 'package:ecomm/shared/widgets/app_card.dart';
import 'package:ecomm/shared/widgets/app_divider.dart';
import 'package:ecomm/shared/widgets/loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  group('Loader', () {
    testWidgets('affiche un CircularProgressIndicator', (tester) async {
      await tester.pumpThemed(const Loader());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('AppCard', () {
    testWidgets('declenche onTap', (tester) async {
      var tapped = false;
      await tester.pumpThemed(
        AppCard(onTap: () => tapped = true, child: const Text('Contenu')),
      );

      await tester.tap(find.text('Contenu'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('selected applique la bordure de marque', (tester) async {
      await tester.pumpThemed(
        const AppCard(selected: true, child: Text('Contenu')),
      );

      final material = tester.widget<Material>(
        find.byWidgetPredicate(
          (w) => w is Material && w.shape is RoundedRectangleBorder,
        ),
      );
      final shape = material.shape as RoundedRectangleBorder;
      expect(shape.side.color, AppColors.borderMain);
    });

    testWidgets('non selected utilise la bordure primaire', (tester) async {
      await tester.pumpThemed(const AppCard(child: Text('Contenu')));

      final material = tester.widget<Material>(
        find.byWidgetPredicate(
          (w) => w is Material && w.shape is RoundedRectangleBorder,
        ),
      );
      final shape = material.shape as RoundedRectangleBorder;
      expect(shape.side.color, AppColors.borderPrimary);
    });
  });

  group('AppDivider', () {
    testWidgets('rendu simple', (tester) async {
      await tester.pumpThemed(const AppDivider());

      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('thick modifie la hauteur et la couleur', (tester) async {
      await tester.pumpThemed(const AppDivider(thick: true));

      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.height, 8);
      expect(divider.color, AppColors.bgSecondary);
    });
  });
}
