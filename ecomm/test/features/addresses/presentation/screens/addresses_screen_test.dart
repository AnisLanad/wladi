import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/addresses/data/addresses_repository_impl.dart';
import 'package:ecomm/features/addresses/domain/address_entities.dart';
import 'package:ecomm/features/addresses/domain/addresses_repository.dart';
import 'package:ecomm/features/addresses/presentation/screens/addresses_screen.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../addresses_fixtures.dart';

class MockAddressesRepository extends Mock implements AddressesRepository {}

void main() {
  late MockAddressesRepository repo;
  Address? popped;

  setUp(() {
    repo = MockAddressesRepository();
    popped = null;
  });

  Future<void> pump(
    WidgetTester tester, {
    bool selectMode = false,
    String? selectedId,
  }) async {
    tester.view.physicalSize = const Size(440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () async {
                    popped = await context.push<Address>('/list');
                  },
                  child: const Text('OUVRIR'),
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/list',
          builder: (_, _) =>
              AddressesScreen(selectMode: selectMode, selectedId: selectedId),
        ),
        GoRoute(
          name: AppRoutes.addressNew,
          path: '/new',
          builder: (_, _) => const Scaffold(body: Text('PAGE NOUVELLE')),
        ),
        GoRoute(
          name: AppRoutes.addressEdit,
          path: '/edit/:id',
          builder: (_, state) =>
              Scaffold(body: Text('PAGE EDIT ${state.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWithValue(AuthStatus.authenticated),
          addressesRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.tap(find.text('OUVRIR'));
    await tester.pump();
  }

  void stub(List<Address> list) =>
      when(() => repo.addresses()).thenAnswer((_) async => list);

  testWidgets('chargement puis liste : badge « Par défaut » et texte', (
    t,
  ) async {
    final completer = Completer<List<Address>>();
    when(() => repo.addresses()).thenAnswer((_) => completer.future);
    await pump(t);
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    completer.complete([
      addr('a', isDefault: true),
      addr('b', firstName: 'Sara'),
    ]);
    await t.pumpAndSettle();
    expect(find.text('Mes adresses'), findsOneWidget);
    expect(find.text('Par défaut'), findsOneWidget);
    expect(find.text('Amine Benali'), findsOneWidget);
    expect(find.text('Sara Benali'), findsOneWidget);
    expect(find.text('0550 12 34 56'), findsNWidgets(2));
    expect(find.text('Ajouter une adresse'), findsOneWidget);
  });

  testWidgets(
    'état vide : invitation à ajouter, navigation vers le formulaire',
    (t) async {
      stub([]);
      await pump(t);
      await t.pumpAndSettle();
      expect(find.text('Aucune adresse enregistrée'), findsOneWidget);
      await t.tap(find.text('Ajouter une adresse'));
      await t.pumpAndSettle();
      expect(find.text('PAGE NOUVELLE'), findsOneWidget);
    },
  );

  testWidgets('erreur : message et bouton Réessayer qui recharge', (t) async {
    when(
      () => repo.addresses(),
    ).thenAnswer((_) async => throw const NetworkFailure());
    await pump(t);
    await t.pumpAndSettle();
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    stub([addr('a', isDefault: true)]);
    await t.tap(find.text('Réessayer'));
    await t.pumpAndSettle();
    expect(find.text('Amine Benali'), findsOneWidget);
  });

  testWidgets('wilaya non livrée : badge affiché', (t) async {
    stub([addr('a', isDefault: true, isDeliverable: false)]);
    await pump(t);
    await t.pumpAndSettle();
    expect(find.text('Wilaya non livrée'), findsOneWidget);
  });

  testWidgets(
    'menu : « Définir par défaut » absent sur la défaut, présent sinon',
    (t) async {
      stub([addr('a', isDefault: true), addr('b')]);
      await pump(t);
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.more_vert).first);
      await t.pumpAndSettle();
      expect(find.text('Définir par défaut'), findsNothing);
      expect(find.text('Modifier'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);
      await t.tapAt(const Offset(5, 5)); // ferme le menu
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.more_vert).last);
      await t.pumpAndSettle();
      expect(find.text('Définir par défaut'), findsOneWidget);
    },
  );

  testWidgets('menu Définir par défaut : appelle l\'API et confirme', (
    t,
  ) async {
    stub([addr('a', isDefault: true), addr('b')]);
    when(() => repo.setDefault('b')).thenAnswer((_) async => addr('b'));
    await pump(t);
    await t.pumpAndSettle();
    stub([addr('b', isDefault: true), addr('a')]);
    await t.tap(find.byIcon(Icons.more_vert).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Définir par défaut'));
    await t.pumpAndSettle();
    verify(() => repo.setDefault('b')).called(1);
    expect(find.text('Adresse par défaut mise à jour.'), findsOneWidget);
  });

  testWidgets('menu Modifier : ouvre l\'édition avec l\'id', (t) async {
    stub([addr('a', isDefault: true)]);
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Modifier'));
    await t.pumpAndSettle();
    expect(find.text('PAGE EDIT a'), findsOneWidget);
  });

  testWidgets('toucher la carte ouvre aussi l\'édition (hors sélection)', (
    t,
  ) async {
    stub([addr('a', isDefault: true)]);
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.text('Amine Benali'));
    await t.pumpAndSettle();
    expect(find.text('PAGE EDIT a'), findsOneWidget);
  });

  testWidgets('suppression : confirmation, retrait, message', (t) async {
    stub([addr('a', isDefault: true), addr('b', firstName: 'Sara')]);
    when(() => repo.delete('b')).thenAnswer((_) async {});
    await pump(t);
    await t.pumpAndSettle();
    stub([addr('a', isDefault: true)]);
    await t.tap(find.byIcon(Icons.more_vert).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Supprimer'));
    await t.pumpAndSettle();
    expect(find.text('Supprimer cette adresse ?'), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, 'Supprimer'));
    await t.pumpAndSettle();
    verify(() => repo.delete('b')).called(1);
    expect(find.text('Sara Benali'), findsNothing);
    expect(find.text('Adresse supprimée.'), findsOneWidget);
  });

  testWidgets('suppression annulée : aucun appel', (t) async {
    stub([addr('a', isDefault: true)]);
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Supprimer'));
    await t.pumpAndSettle();
    await t.tap(find.text('Annuler'));
    await t.pumpAndSettle();
    verifyNever(() => repo.delete(any()));
    expect(find.text('Amine Benali'), findsOneWidget);
  });

  testWidgets('suppression en échec : liste restaurée et message d\'erreur', (
    t,
  ) async {
    stub([addr('a', isDefault: true), addr('b', firstName: 'Sara')]);
    when(() => repo.delete('b')).thenAnswer(
      (_) async => throw const ServerFailure('Suppression impossible.'),
    );
    await pump(t);
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.more_vert).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Supprimer'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(TextButton, 'Supprimer'));
    await t.pumpAndSettle();
    expect(find.text('Sara Benali'), findsOneWidget);
    expect(find.text('Suppression impossible.'), findsOneWidget);
  });

  testWidgets('limite de 20 adresses : bouton désactivé', (t) async {
    stub([for (var i = 0; i < 20; i++) addr('a$i', isDefault: i == 0)]);
    await pump(t);
    await t.pumpAndSettle();
    expect(find.text('Limite de 20 adresses atteinte'), findsOneWidget);
    expect(find.text('Ajouter une adresse'), findsNothing);
  });

  group('mode sélection', () {
    testWidgets('titre, pas de menu, toucher renvoie l\'adresse', (t) async {
      stub([addr('a', isDefault: true), addr('b', firstName: 'Sara')]);
      await pump(t, selectMode: true, selectedId: 'a');
      await t.pumpAndSettle();
      expect(find.text('Choisir une adresse'), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsNothing);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await t.tap(find.text('Sara Benali'));
      await t.pumpAndSettle();
      expect(popped?.id, 'b');
      expect(find.text('OUVRIR'), findsOneWidget);
    });

    testWidgets('adresse non livrable : message, pas de retour', (t) async {
      stub([addr('a', isDefault: true, isDeliverable: false)]);
      await pump(t, selectMode: true);
      await t.pumpAndSettle();
      await t.tap(find.text('Amine Benali'));
      await t.pumpAndSettle();
      expect(popped, isNull);
      expect(find.textContaining('n’est plus livrée'), findsOneWidget);
      expect(find.text('Choisir une adresse'), findsOneWidget);
    });
  });
}
