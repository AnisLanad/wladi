import 'package:ecomm/features/catalog/domain/product_query.dart';
import 'package:ecomm/features/catalog/presentation/widgets/sort_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> openSheet(
    WidgetTester tester, {
    required ProductSort selected,
    bool includeRelevance = false,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showSortSheet(
              context,
              selected: selected,
              includeRelevance: includeRelevance,
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('masque "Pertinence" sans recherche texte', (tester) async {
    await openSheet(tester, selected: ProductSort.newest);

    expect(find.text('Pertinence'), findsNothing);
    expect(find.text('Nouveautés'), findsOneWidget);
  });

  testWidgets('affiche "Pertinence" quand includeRelevance', (tester) async {
    await openSheet(
      tester,
      selected: ProductSort.relevance,
      includeRelevance: true,
    );

    expect(find.text('Pertinence'), findsOneWidget);
  });

  testWidgets('coche visuellement le tri selectionne', (tester) async {
    await openSheet(tester, selected: ProductSort.priceAsc);

    final tile = tester.widget<ListTile>(
      find.ancestor(
        of: find.text('Prix croissant'),
        matching: find.byType(ListTile),
      ),
    );
    expect(tile.selected, isTrue);
    expect(tile.trailing, isNotNull);
  });

  testWidgets('taper une option ferme la feuille avec ce tri', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    ProductSort? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await showSortSheet(
                context,
                selected: ProductSort.newest,
              );
            },
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Prix décroissant'));
    await tester.pumpAndSettle();

    expect(result, ProductSort.priceDesc);
    expect(find.text('Trier par'), findsNothing);
  });
}
