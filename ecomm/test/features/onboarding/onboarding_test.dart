import 'package:ecomm/core/storage/preferences.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/onboarding/data/onboarding_storage.dart';
import 'package:ecomm/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:ecomm/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('OnboardingStorage / OnboardingNotifier', () {
    test('isDone : false par défaut, true après markDone', () async {
      final prefs = await _prefs();
      final storage = OnboardingStorage(prefs);
      expect(storage.isDone, isFalse);
      await storage.markDone();
      expect(storage.isDone, isTrue);
      expect(prefs.getBool('onboarding_done'), isTrue);
    });

    test('complete écrit onboarding_done et passe l\'état à true', () async {
      final prefs = await _prefs();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(onboardingDoneProvider), isFalse);
      await container.read(onboardingDoneProvider.notifier).complete();
      expect(container.read(onboardingDoneProvider), isTrue);
      expect(prefs.getBool(OnboardingStorage.key), isTrue);
    });

    test('état initial lu depuis les préférences', () async {
      final prefs = await _prefs({OnboardingStorage.key: true});
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      expect(container.read(onboardingDoneProvider), isTrue);
    });
  });

  group('OnboardingScreen', () {
    late SharedPreferences prefs;
    late int done;

    Future<void> pump(WidgetTester tester) async {
      prefs = await _prefs();
      done = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: OnboardingScreen(onDone: () => done++),
          ),
        ),
      );
    }

    testWidgets('affiche la 1re slide, Suivant et Passer', (tester) async {
      await pump(tester);
      expect(find.text('Bienvenue chez WLADI'), findsOneWidget);
      expect(OnboardingScreen.slides, hasLength(4));
      expect(find.text('Suivant'), findsOneWidget);
      expect(find.text('Passer'), findsOneWidget);
    });

    testWidgets('Passer enregistre le drapeau et appelle onDone', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('onboarding-skip')));
      await tester.pumpAndSettle();
      expect(done, 1);
      expect(prefs.getBool(OnboardingStorage.key), isTrue);
    });

    testWidgets('Suivant x3 puis Commencer termine l\'onboarding', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('Grandir, trié par âge'), findsOneWidget);
      expect(done, 0);
      expect(prefs.getBool(OnboardingStorage.key), isNull);

      await tester.tap(find.byKey(const Key('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('Ils peuvent tout devenir'), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('Livré chez vous'), findsOneWidget);
      // Dernière slide : plus de « Passer », bouton « Commencer ».
      expect(find.text('Passer'), findsNothing);
      expect(find.text('Commencer'), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding-next')));
      await tester.pumpAndSettle();
      expect(done, 1);
      expect(prefs.getBool(OnboardingStorage.key), isTrue);
    });

    testWidgets('Commencer appelle onStart (inscription), pas onDone', (
      tester,
    ) async {
      prefs = await _prefs();
      var started = 0;
      var skippedDone = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: OnboardingScreen(
              onDone: () => skippedDone++,
              onStart: () => started++,
            ),
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(const Key('onboarding-next')));
        await tester.pumpAndSettle();
      }
      expect(started, 1);
      expect(skippedDone, 0);
      expect(prefs.getBool(OnboardingStorage.key), isTrue);
    });

    testWidgets('Passer appelle onDone même avec onStart', (tester) async {
      prefs = await _prefs();
      var started = 0;
      var skippedDone = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: OnboardingScreen(
              onDone: () => skippedDone++,
              onStart: () => started++,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('onboarding-skip')));
      await tester.pumpAndSettle();
      expect(skippedDone, 1);
      expect(started, 0);
    });

    testWidgets('le glissement change de slide', (tester) async {
      await pump(tester);
      await tester.drag(find.byType(PageView), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('Grandir, trié par âge'), findsOneWidget);
    });
  });
}
