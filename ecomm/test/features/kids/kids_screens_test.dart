import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/kids/data/kids_repository_impl.dart';
import 'package:ecomm/features/kids/domain/kids_entities.dart';
import 'package:ecomm/features/kids/domain/kids_repository.dart';
import 'package:ecomm/features/kids/presentation/screens/children_screen.dart';
import 'package:ecomm/features/kids/presentation/screens/interests_screen.dart';
import 'package:ecomm/features/kids/presentation/screens/setup_steps_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockKidsRepository extends Mock implements KidsRepository {}

const _interests = [
  Interest(slug: 'music', name: 'Musique', tone: InterestTone.pink),
  Interest(slug: 'books', name: 'Livres', tone: InterestTone.green),
  Interest(slug: 'sports', name: 'Sport', tone: InterestTone.yellow),
];

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  KidsRepository repo,
) async {
  tester.view.physicalSize = const Size(1170, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [kidsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(theme: AppTheme.light, home: screen),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late MockKidsRepository repo;

  setUpAll(() {
    registerFallbackValue(<Child>[]);
    registerFallbackValue(<String>{});
  });

  setUp(() {
    repo = MockKidsRepository();
    when(() => repo.children()).thenAnswer((_) async => const []);
    when(() => repo.myInterests()).thenAnswer((_) async => <String>{});
    when(() => repo.interests()).thenAnswer((_) async => _interests);
  });

  Finder chip(String label) => find.text(label);

  group('ChildrenScreen', () {
    late int done;
    late int skipped;

    Future<void> pumpScreen(WidgetTester tester, {bool setup = true}) {
      done = 0;
      skipped = 0;
      return _pump(
        tester,
        ChildrenScreen(
          onDone: () => done++,
          onSkip: setup ? () => skipped++ : null,
          setup: setup,
        ),
        repo,
      );
    }

    testWidgets('étape 3 : titre, étiquette d\'étape et une fiche vide', (
      tester,
    ) async {
      await pumpScreen(tester);
      expect(find.text('Pour qui achetons-nous ?'), findsOneWidget);
      expect(find.text('Étape 3 sur 4'), findsOneWidget);
      expect(find.text('Enfant 1'), findsOneWidget);
      // Une seule fiche en parcours d'inscription : pas de bouton retirer.
      expect(find.byTooltip('Retirer cet enfant'), findsNothing);
    });

    testWidgets(
      'hors parcours : titre « Mes enfants », Enregistrer, sans étape',
      (tester) async {
        await pumpScreen(tester, setup: false);
        expect(find.text('Mes enfants'), findsOneWidget);
        expect(find.textContaining('Étape'), findsNothing);
        expect(find.text('Enregistrer'), findsOneWidget);
        expect(find.byKey(const Key('children-skip')), findsNothing);
      },
    );

    testWidgets('pré-remplit depuis les enfants existants', (tester) async {
      when(() => repo.children()).thenAnswer(
        (_) async => const [
          Child(
            id: '1',
            firstName: 'Lina',
            gender: ChildGender.girl,
            ageRange: AgeRange.kid,
          ),
          Child(gender: ChildGender.boy, ageRange: AgeRange.baby),
        ],
      );
      await pumpScreen(tester);
      expect(find.text('Enfant 1'), findsOneWidget);
      expect(find.text('Enfant 2'), findsOneWidget);
      expect(find.text('Lina'), findsOneWidget);
    });

    testWidgets('Passer appelle onSkip sans enregistrer', (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('children-skip')));
      await tester.pump();
      expect(skipped, 1);
      verifyNever(() => repo.saveChildren(any()));
    });

    testWidgets('ajouter un enfant ajoute une fiche', (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('add-child')));
      await tester.pumpAndSettle();
      expect(find.text('Enfant 2'), findsOneWidget);
      expect(find.byTooltip('Retirer cet enfant'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Retirer cet enfant').first);
      await tester.pumpAndSettle();
      expect(find.text('Enfant 2'), findsNothing);
    });

    testWidgets('le bouton d\'ajout disparaît à 10 enfants', (tester) async {
      await pumpScreen(tester);
      for (var i = 0; i < 9; i++) {
        await tester.ensureVisible(find.byKey(const Key('add-child')));
        await tester.tap(find.byKey(const Key('add-child')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const Key('add-child')), findsNothing);
    });

    testWidgets('fiche entièrement vide ignorée : PUT liste vide + onDone', (
      tester,
    ) async {
      when(() => repo.saveChildren(any())).thenAnswer((_) async => const []);
      await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('children-continue')));
      await tester.pumpAndSettle();

      verify(() => repo.saveChildren(const [])).called(1);
      expect(done, 1);
    });

    testWidgets('fiche à moitié remplie bloque avec un message', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Garçon'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('children-continue')));
      await tester.pumpAndSettle();

      expect(
        find.text('Choisissez le genre et la tranche d’âge.'),
        findsOneWidget,
      );
      verifyNever(() => repo.saveChildren(any()));
      expect(done, 0);
    });

    testWidgets('fiche complète : envoie genre, âge et prénom', (tester) async {
      when(() => repo.saveChildren(any())).thenAnswer((_) async => const []);
      await pumpScreen(tester);
      await tester.enterText(find.byType(TextFormField), '  Yacine ');
      await tester.tap(find.text('Garçon'));
      await tester.pump();
      await tester.tap(find.text('6–9 ans'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('children-continue')));
      await tester.pumpAndSettle();

      final saved =
          verify(() => repo.saveChildren(captureAny())).captured.single
              as List<Child>;
      expect(saved, const [
        Child(
          firstName: 'Yacine',
          gender: ChildGender.boy,
          ageRange: AgeRange.kid,
        ),
      ]);
      expect(done, 1);
    });

    testWidgets('échec API : erreur affichée, pas de onDone', (tester) async {
      when(
        () => repo.saveChildren(any()),
      ).thenThrow(const ConflictFailure('Trop d\'enfants'));
      await pumpScreen(tester);
      await tester.tap(find.text('Fille'));
      await tester.pump();
      await tester.tap(find.text('0–2 ans'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('children-continue')));
      await tester.pumpAndSettle();

      expect(find.text('Trop d\'enfants'), findsOneWidget);
      expect(done, 0);
    });

    testWidgets('échec de chargement : repart d\'une fiche vide', (
      tester,
    ) async {
      when(() => repo.children()).thenThrow(const NetworkFailure());
      await pumpScreen(tester);
      expect(find.text('Enfant 1'), findsOneWidget);
    });
  });

  group('InterestsScreen', () {
    late int done;
    late int skipped;

    Future<void> pumpScreen(WidgetTester tester, {bool setup = true}) {
      done = 0;
      skipped = 0;
      return _pump(
        tester,
        InterestsScreen(
          onDone: () => done++,
          onSkip: setup ? () => skipped++ : null,
          setup: setup,
        ),
        repo,
      );
    }

    testWidgets('étape 4 : affiche les puces du référentiel', (tester) async {
      await pumpScreen(tester);
      expect(find.text('Qu’est-ce qui leur plaît ?'), findsOneWidget);
      expect(find.text('Étape 4 sur 4'), findsOneWidget);
      for (final i in _interests) {
        expect(find.byKey(Key('interest-${i.slug}')), findsOneWidget);
      }
    });

    testWidgets('hors parcours : titre profil', (tester) async {
      await pumpScreen(tester, setup: false);
      expect(find.text('Centres d’intérêt'), findsOneWidget);
      expect(find.byKey(const Key('interests-skip')), findsNothing);
    });

    testWidgets('sélection / désélection puis envoi des slugs', (tester) async {
      when(() => repo.saveInterests(any())).thenAnswer((_) async => {'x'});
      await pumpScreen(tester);
      await tester.tap(chip('Musique'));
      await tester.tap(chip('Livres'));
      await tester.tap(chip('Sport'));
      await tester.tap(chip('Livres')); // désélection
      await tester.pump();
      await tester.tap(find.byKey(const Key('interests-continue')));
      await tester.pumpAndSettle();

      final sent =
          verify(() => repo.saveInterests(captureAny())).captured.single
              as Set<String>;
      expect(sent, {'music', 'sports'});
      expect(done, 1);
    });

    testWidgets('pré-sélectionne les centres d\'intérêt existants', (
      tester,
    ) async {
      when(() => repo.myInterests()).thenAnswer((_) async => {'books'});
      when(() => repo.saveInterests(any())).thenAnswer((_) async => {'books'});
      await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('interests-continue')));
      await tester.pumpAndSettle();
      final sent =
          verify(() => repo.saveInterests(captureAny())).captured.single
              as Set<String>;
      expect(sent, {'books'});
    });

    testWidgets('Passer appelle onSkip sans enregistrer', (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('interests-skip')));
      await tester.pump();
      expect(skipped, 1);
      verifyNever(() => repo.saveInterests(any()));
    });

    testWidgets('aucun choix : envoie un ensemble vide', (tester) async {
      when(() => repo.saveInterests(any())).thenAnswer((_) async => <String>{});
      await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('interests-continue')));
      await tester.pumpAndSettle();
      verify(() => repo.saveInterests(<String>{})).called(1);
      expect(done, 1);
    });

    testWidgets('échec d\'enregistrement : message, pas de onDone', (
      tester,
    ) async {
      when(
        () => repo.saveInterests(any()),
      ).thenThrow(const NetworkFailure('Hors ligne'));
      await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('interests-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Hors ligne'), findsOneWidget);
      expect(done, 0);
    });

    testWidgets('échec du référentiel : état d\'erreur avec réessai', (
      tester,
    ) async {
      var calls = 0;
      when(() => repo.interests()).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const NetworkFailure('Pas de réseau');
        return _interests;
      });
      await pumpScreen(tester);
      expect(find.text('Pas de réseau'), findsOneWidget);

      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('interest-music')), findsOneWidget);
    });
  });

  group('écrans de fin de parcours', () {
    testWidgets('notifications : activer puis passer à la suite', (
      tester,
    ) async {
      var enabled = 0;
      var next = 0;
      await _pump(
        tester,
        SetupNotificationsScreen(
          onEnable: () async => enabled++,
          onNext: () => next++,
        ),
        repo,
      );
      await tester.tap(find.byKey(const Key('setup-notifications-enable')));
      await tester.pumpAndSettle();
      expect(enabled, 1);
      expect(next, 1);
    });

    testWidgets('notifications : « Plus tard » passe sans activer', (
      tester,
    ) async {
      var enabled = 0;
      var next = 0;
      await _pump(
        tester,
        SetupNotificationsScreen(
          onEnable: () async => enabled++,
          onNext: () => next++,
        ),
        repo,
      );
      await tester.tap(find.text('Plus tard'));
      expect(enabled, 0);
      expect(next, 1);
    });

    testWidgets('adresse : ajouter / plus tard', (tester) async {
      var add = 0;
      var next = 0;
      await _pump(
        tester,
        SetupAddressScreen(onAddAddress: () => add++, onNext: () => next++),
        repo,
      );
      await tester.tap(find.byKey(const Key('setup-address-add')));
      await tester.tap(find.text('Plus tard'));
      expect(add, 1);
      expect(next, 1);
    });

    testWidgets('fin : « C\'est parti »', (tester) async {
      var finished = 0;
      await _pump(tester, SetupDoneScreen(onFinish: () => finished++), repo);
      expect(find.text('Tout est prêt !'), findsOneWidget);
      await tester.tap(find.byKey(const Key('setup-done')));
      expect(finished, 1);
    });
  });
}
