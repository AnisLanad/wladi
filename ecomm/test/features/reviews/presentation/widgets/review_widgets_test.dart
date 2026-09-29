import 'package:ecomm/features/reviews/domain/review_entities.dart';
import 'package:ecomm/features/reviews/presentation/widgets/rating_breakdown.dart';
import 'package:ecomm/features/reviews/presentation/widgets/review_card.dart';
import 'package:ecomm/shared/widgets/rating_stars.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../reviews_fixtures.dart';

Future<void> pumpPlain(WidgetTester tester, Widget child) async {
  await initializeDateFormatting('fr');
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group('ReviewCard', () {
    testWidgets(
      'affiche auteur, date, note, titre, commentaire, achat vérifié',
      (tester) async {
        await pumpPlain(tester, ReviewCard(review: review()));
        expect(find.text('Amira K.'), findsOneWidget);
        expect(find.text('12 déc. 2024'), findsOneWidget);
        expect(find.text('Parfait'), findsOneWidget);
        expect(find.text('Très bon produit'), findsOneWidget);
        expect(find.text('Achat vérifié'), findsOneWidget);
        expect(find.byType(RatingStars), findsOneWidget);
        expect(find.byType(ReviewPhotoStrip), findsNothing);
      },
    );

    testWidgets('avis du client : « (vous) »', (tester) async {
      await pumpPlain(tester, ReviewCard(review: review(isMine: true)));
      expect(find.text('Amira K. (vous)'), findsOneWidget);
    });

    testWidgets('titre et commentaire vides masqués', (tester) async {
      await pumpPlain(
        tester,
        ReviewCard(
          review: review(title: '', comment: ''),
        ),
      );
      expect(find.text('Parfait'), findsNothing);
      expect(find.text('Très bon produit'), findsNothing);
    });

    testWidgets('sans achat vérifié : pas de mention', (tester) async {
      final r = review().copyWith(verifiedPurchase: false);
      await pumpPlain(tester, ReviewCard(review: r));
      expect(find.text('Achat vérifié'), findsNothing);
    });

    testWidgets('maxLines tronque le commentaire', (tester) async {
      await pumpPlain(
        tester,
        ReviewCard(review: review(comment: 'mot ' * 200), maxLines: 2),
      );
      final text = tester.widget<Text>(find.textContaining('mot mot'));
      expect(text.maxLines, 2);
      expect(text.overflow, TextOverflow.ellipsis);
    });

    testWidgets('photos : une vignette par image', (tester) async {
      await pumpPlain(
        tester,
        ReviewCard(
          review: review(images: ['http://x/1.png', 'http://x/2.png']),
        ),
      );
      final strip = tester.widget<ReviewPhotoStrip>(
        find.byType(ReviewPhotoStrip),
      );
      expect(strip.urls, hasLength(2));
    });
  });

  group('RatingBreakdown', () {
    const summary = RatingSummary(
      average: 4.25,
      count: 4,
      distribution: {5: 2, 4: 1, 3: 1},
    );

    testWidgets('moyenne, total et 5 barres avec effectifs', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPlain(tester, const RatingBreakdown(summary: summary));
      expect(
        find.text('4.3'),
        findsOneWidget,
      ); // 4.25 arrondi par toStringAsFixed
      expect(find.text('4 avis'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(5));
      final values = tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .map((b) => b.value)
          .toList();
      expect(values, [0.5, 0.25, 0.25, 0, 0]);
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == '5 étoiles : 2 avis',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('tap sur une barre appelle onSelect avec la note', (
      tester,
    ) async {
      final tapped = <int>[];
      await pumpPlain(
        tester,
        RatingBreakdown(summary: summary, onSelect: tapped.add, selected: 4),
      );
      await tester.tap(find.byType(InkWell).at(2)); // 5, 4, 3, 2, 1
      expect(tapped, [3]);
    });

    testWidgets('sans avis : barres vides', (tester) async {
      await pumpPlain(tester, const RatingBreakdown(summary: RatingSummary()));
      expect(find.text('0 avis'), findsOneWidget);
      expect(find.text('0.0'), findsOneWidget);
    });
  });
}
