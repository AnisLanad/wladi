import 'package:ecomm/app.dart';
import 'package:ecomm/core/storage/token_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('les 5 onglets de la bottom nav sont presents', (tester) async {
    final storage = MockTokenStorage();
    when(storage.read).thenAnswer((_) async => null);

    await tester.pumpWidget(
      ProviderScope(
        overrides: await baseOverrides(tokenStorage: storage),
        child: const LajouziApp(),
      ),
    );
    await tester.pumpAndSettle();

    for (final label in [
      'Accueil',
      'Catégories',
      'Recherche',
      'Panier',
      'Profil',
    ]) {
      expect(find.text(label), findsWidgets);
    }
  });

  testWidgets('taper « Panier » affiche l ecran Panier', (tester) async {
    final storage = MockTokenStorage();
    when(storage.read).thenAnswer((_) async => null);

    await tester.pumpWidget(
      ProviderScope(
        overrides: await baseOverrides(tokenStorage: storage),
        child: const LajouziApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Panier').last);
    await tester.pumpAndSettle();

    expect(find.text('Cet écran arrive bientôt.'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Panier'), findsOneWidget);
  });

  testWidgets('taper « Profil » en invite redirige vers l ecran Connexion', (
    tester,
  ) async {
    final storage = MockTokenStorage();
    when(storage.read).thenAnswer((_) async => null);

    await tester.pumpWidget(
      ProviderScope(
        overrides: await baseOverrides(tokenStorage: storage),
        child: const LajouziApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();

    expect(find.text('Bonjour ! Bienvenue chez Lajouzi'), findsOneWidget);
  });

  testWidgets('avec des jetons presents, « Profil » affiche l ecran Profil', (
    tester,
  ) async {
    final storage = MockTokenStorage();
    when(
      storage.read,
    ).thenAnswer((_) async => const StoredTokens(access: 'a', refresh: 'r'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: await baseOverrides(tokenStorage: storage),
        child: const LajouziApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Profil'), findsOneWidget);
  });
}
