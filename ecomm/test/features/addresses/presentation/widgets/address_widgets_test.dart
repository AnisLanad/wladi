import 'package:ecomm/features/addresses/presentation/widgets/address_card.dart';
import 'package:ecomm/features/addresses/presentation/widgets/search_select_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_app.dart';
import '../../addresses_fixtures.dart';

void main() {
  group('normalizeSearch', () {
    test('minuscules, accents et apostrophes retirés', () {
      expect(normalizeSearch('  Béjaïa '), 'bejaia');
      expect(normalizeSearch('Aïn Défla'), 'ain defla');
      expect(normalizeSearch("M'Sila"), 'msila');
      expect(normalizeSearch('Tébessa'), 'tebessa');
      expect(normalizeSearch('Bordj Bou Arréridj'), 'bordj bou arreridj');
    });
  });

  group('AddressCard', () {
    testWidgets('contenu de base sans badge ni menu', (t) async {
      await t.pumpThemed(AddressCard(address: addr('a')));
      expect(find.text('Amine Benali'), findsOneWidget);
      expect(find.textContaining('12 rue Didouche Mourad'), findsOneWidget);
      expect(find.text('0550 12 34 56'), findsOneWidget);
      expect(find.text('Par défaut'), findsNothing);
      expect(find.text('Wilaya non livrée'), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('badges par défaut / non livrée', (t) async {
      await t.pumpThemed(
        AddressCard(address: addr('a', isDefault: true, isDeliverable: false)),
      );
      expect(find.text('Par défaut'), findsOneWidget);
      expect(find.text('Wilaya non livrée'), findsOneWidget);
    });

    testWidgets('sélectionnée sans menu : coche', (t) async {
      await t.pumpThemed(AddressCard(address: addr('a'), selected: true));
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('menu : chaque action appelle son callback', (t) async {
      final calls = <String>[];
      await t.pumpThemed(
        AddressCard(
          address: addr('a'),
          onEdit: () => calls.add('edit'),
          onDelete: () => calls.add('delete'),
          onSetDefault: () => calls.add('default'),
          onTap: () => calls.add('tap'),
        ),
      );
      for (final label in ['Modifier', 'Supprimer', 'Définir par défaut']) {
        await t.tap(find.byIcon(Icons.more_vert));
        await t.pumpAndSettle();
        await t.tap(find.text(label));
        await t.pumpAndSettle();
      }
      await t.tap(find.text('Amine Benali'));
      expect(calls, ['edit', 'delete', 'default', 'tap']);
    });
  });

  group('showSearchSelectSheet', () {
    final items = [for (var i = 1; i <= 12; i++) 'Item $i', 'Béjaïa'];

    Future<void> open(
      WidgetTester t,
      List<String> list,
      void Function(String?) onResult, {
      String? selected,
    }) async {
      t.view.physicalSize = const Size(440, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpThemed(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async => onResult(
              await showSearchSelectSheet<String>(
                context,
                title: 'Titre',
                items: list,
                labelOf: (s) => s,
                selected: selected,
              ),
            ),
            child: const Text('OUVRIR'),
          ),
        ),
      );
      await t.tap(find.text('OUVRIR'));
      await t.pumpAndSettle();
    }

    testWidgets('choisir un élément le renvoie', (t) async {
      String? result;
      await open(t, items, (r) => result = r);
      expect(find.text('Titre'), findsOneWidget);
      await t.tap(find.text('Item 3'));
      await t.pumpAndSettle();
      expect(result, 'Item 3');
    });

    testWidgets('recherche insensible aux accents, filtre la liste', (t) async {
      await open(t, items, (_) {});
      await t.enterText(find.byType(TextField), 'bejaia');
      await t.pumpAndSettle();
      expect(find.text('Béjaïa'), findsOneWidget);
      expect(find.text('Item 1'), findsNothing);
    });

    testWidgets('aucun résultat : état vide', (t) async {
      await open(t, items, (_) {});
      await t.enterText(find.byType(TextField), 'zzzz');
      await t.pumpAndSettle();
      expect(find.text('Aucun résultat'), findsOneWidget);
    });

    testWidgets('petite liste (8 ou moins) : pas de champ de recherche', (
      t,
    ) async {
      await open(t, ['A', 'B', 'C'], (_) {});
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('élément sélectionné marqué d\'une coche', (t) async {
      await open(t, ['A', 'B', 'C'], (_) {}, selected: 'B');
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('fermer sans choisir renvoie null', (t) async {
      String? result = 'init';
      await open(t, ['A', 'B'], (r) => result = r);
      await t.tapAt(const Offset(5, 5)); // barrière
      await t.pumpAndSettle();
      expect(result, isNull);
    });
  });
}
