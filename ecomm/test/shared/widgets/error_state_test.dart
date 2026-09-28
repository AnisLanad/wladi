import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/shared/widgets/error_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets(
    'ErrorState.fromError avec NetworkFailure affiche le titre hors-ligne',
    (tester) async {
      var retried = false;
      await tester.pumpThemed(
        ErrorState.fromError(
          const NetworkFailure(),
          onRetry: () => retried = true,
        ),
      );

      expect(find.text('Vous êtes hors ligne'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);

      await tester.tap(find.text('Réessayer'));
      await tester.pump();

      expect(retried, isTrue);
    },
  );

  testWidgets(
    'ErrorState.fromError avec une autre erreur garde le titre generique',
    (tester) async {
      await tester.pumpThemed(
        ErrorState.fromError(const ServerFailure(), onRetry: () {}),
      );

      expect(find.text('Oups, un problème est survenu'), findsOneWidget);
    },
  );

  testWidgets('sans onRetry, pas de bouton Reessayer', (tester) async {
    await tester.pumpThemed(ErrorState.fromError(const ServerFailure()));

    expect(find.text('Réessayer'), findsNothing);
  });
}
