import 'package:ecomm/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('affiche le titre et le message', (tester) async {
    await tester.pumpThemed(
      const EmptyState(title: 'Panier vide', message: 'Ajoutez un article'),
    );

    expect(find.text('Panier vide'), findsOneWidget);
    expect(find.text('Ajoutez un article'), findsOneWidget);
  });

  testWidgets('affiche le bouton d action si label et callback fournis', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpThemed(
      EmptyState(
        title: 'Panier vide',
        actionLabel: 'Voir le catalogue',
        onAction: () => tapped = true,
      ),
    );

    expect(find.text('Voir le catalogue'), findsOneWidget);

    await tester.tap(find.text('Voir le catalogue'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('n affiche pas de bouton sans actionLabel/onAction', (
    tester,
  ) async {
    await tester.pumpThemed(const EmptyState(title: 'Panier vide'));

    expect(find.byType(TextButton), findsNothing);
  });
}
