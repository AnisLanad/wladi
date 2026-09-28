import 'package:ecomm/features/catalog/domain/product_query.dart';
import 'package:ecomm/features/catalog/presentation/widgets/filters_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_app.dart';

void main() {
  void useTallViewport(WidgetTester tester) {
    // Une fenêtre logique haute pour que la liste de filtres se construise
    // en entier (un `ListView` ne monte que les enfants proches du viewport).
    tester.view.physicalSize = const Size(1170, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<ProductQuery?> pumpDrawer(
    WidgetTester tester, {
    ProductQuery initial = const ProductQuery(),
  }) async {
    useTallViewport(tester);
    ProductQuery? applied;
    await tester.pumpThemed(
      FiltersDrawer(initial: initial, onApply: (q) => applied = q),
      overrides: await baseOverrides(),
    );
    await tester.pumpAndSettle();
    return applied;
  }

  testWidgets('Tout effacer est desactive sans filtre actif', (tester) async {
    await pumpDrawer(tester);

    final button = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Tout effacer'));
    expect(button.onPressed, isNull);
  });

  testWidgets('Tout effacer vide les filtres actifs (categorie conservee via reouverture)', (
    tester,
  ) async {
    await pumpDrawer(
      tester,
      initial: const ProductQuery(brands: ['lacoste'], inStockOnly: true),
    );

    final button = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Tout effacer'));
    expect(button.onPressed, isNotNull);

    // Déplie « Disponibilité » pour voir la case à cocher.
    await tester.tap(find.text('Disponibilité'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Tout effacer'));
    await tester.pumpAndSettle();

    // Après clear, la checkbox « en stock » doit être décochée.
    final checkbox = tester.widget<CheckboxListTile>(find.byType(CheckboxListTile));
    expect(checkbox.value, isFalse);
  });

  testWidgets('une borne de prix egale a la limite des facettes est retiree', (
    tester,
  ) async {
    // Fixture facets: minPrice 1800, maxPrice 9800.
    useTallViewport(tester);
    ProductQuery? applied;
    await tester.pumpThemed(
      FiltersDrawer(
        initial: const ProductQuery(minPrice: 1800, maxPrice: 9800),
        onApply: (q) => applied = q,
      ),
      overrides: await baseOverrides(),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Appliquer les filtres'));
    await tester.pumpAndSettle();

    expect(applied, isNotNull);
    expect(applied!.minPrice, isNull);
    expect(applied!.maxPrice, isNull);
  });

  testWidgets('min > max est corrige (bornes echangees) a l\'application', (
    tester,
  ) async {
    useTallViewport(tester);
    ProductQuery? applied;
    await tester.pumpThemed(
      FiltersDrawer(
        initial: const ProductQuery(minPrice: 5000, maxPrice: 2000),
        onApply: (q) => applied = q,
      ),
      overrides: await baseOverrides(),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Appliquer les filtres'));
    await tester.pumpAndSettle();

    expect(applied!.minPrice, 2000);
    expect(applied!.maxPrice, 5000);
  });

  testWidgets('selectionner une note minimale via les etoiles', (tester) async {
    useTallViewport(tester);
    ProductQuery? applied;
    await tester.pumpThemed(
      FiltersDrawer(initial: const ProductQuery(), onApply: (q) => applied = q),
      overrides: await baseOverrides(),
    );
    await tester.pumpAndSettle();

    // 3ème étoile de la ligne « Note minimale » (le premier `InkResponse`
    // est la pastille de couleur « Noir » de la section Couleurs).
    await tester.tap(find.byType(InkResponse).at(3));
    await tester.pumpAndSettle();
    expect(find.text('3 étoiles et plus'), findsOneWidget);

    await tester.tap(find.text('Appliquer les filtres'));
    await tester.pumpAndSettle();

    expect(applied!.minRating, 3);
  });

  testWidgets('Appliquer ferme le tiroir et renvoie la requete complete', (
    tester,
  ) async {
    useTallViewport(tester);
    ProductQuery? applied;
    await tester.pumpThemed(
      FiltersDrawer(
        initial: const ProductQuery(q: 'polo', sort: ProductSort.newest),
        onApply: (q) => applied = q,
      ),
      overrides: await baseOverrides(),
    );
    await tester.pumpAndSettle();

    // « Tailles » est dépliée par défaut : la puce « S » est déjà visible.
    await tester.tap(find.text('S'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Appliquer les filtres'));
    await tester.pumpAndSettle();

    expect(applied!.q, 'polo');
    expect(applied!.sort, ProductSort.newest);
    expect(applied!.sizes, ['S']);
    expect(applied!.activeFilterCount, 1);
  });
}
