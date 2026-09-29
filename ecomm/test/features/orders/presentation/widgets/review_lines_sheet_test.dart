import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:ecomm/features/orders/presentation/widgets/review_lines_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

OrderLine line(String id, String name, {String? status, bool can = true}) =>
    OrderLine(
      productId: id,
      name: name,
      quantity: 1,
      unitPrice: 1000,
      lineTotal: 1000,
      reviewStatus: status,
      canReview: can,
    );

void main() {
  test('reviewStatusLabel : un libellé par état', () {
    expect(reviewStatusLabel(null), 'À noter');
    expect(reviewStatusLabel('pending'), 'Avis en validation');
    expect(reviewStatusLabel('approved'), 'Avis publié');
    expect(reviewStatusLabel('rejected'), 'Avis refusé');
    expect(reviewStatusLabel('autre'), 'À noter');
  });

  testWidgets(
    'la feuille liste les articles avec leur état et renvoie le choix',
    (tester) async {
      OrderLine? chosen;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  chosen = await showReviewLinesSheet(context, [
                    line('p1', 'Tee'),
                    line('p2', 'Jean', status: 'approved', can: false),
                  ]),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Quel produit souhaitez-vous noter ?'), findsOneWidget);
      expect(find.text('À noter'), findsOneWidget);
      expect(find.text('Avis publié'), findsOneWidget);
      expect(find.byIcon(Icons.star_outline), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('review-line-p2')));
      await tester.pumpAndSettle();
      expect(chosen?.productId, 'p2');
    },
  );

  testWidgets('fermer la feuille sans choisir renvoie null', (tester) async {
    OrderLine? chosen = line('x', 'x');
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              chosen = await showReviewLinesSheet(context, [line('p1', 'Tee')]);
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    expect(chosen, isNull);
  });
}
