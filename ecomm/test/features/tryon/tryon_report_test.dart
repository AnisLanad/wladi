import 'dart:async';
import 'dart:io';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/tryon/data/tryon_repository_impl.dart';
import 'package:ecomm/features/tryon/domain/tryon_entities.dart';
import 'package:ecomm/features/tryon/domain/tryon_repository.dart';
import 'package:ecomm/features/tryon/presentation/providers/tryon_providers.dart';
import 'package:ecomm/features/tryon/presentation/screens/tryon_screen.dart';
import 'package:ecomm/features/tryon/presentation/widgets/tryon_preview.dart';
import 'package:ecomm/features/tryon/presentation/widgets/tryon_report_sheet.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockTryOnRepository extends Mock implements TryOnRepository {}

const _mannequins = [
  TryOnMannequin(ageRange: '6-9', label: '6–9 ans'),
  TryOnMannequin(ageRange: '3-5', label: '3–5 ans'),
];

const _config = TryOnConfig(
  enabled: true,
  mannequins: _mannequins,
  defaultMannequin: '6-9',
  quota: TryOnQuota(limit: 5, used: 1, remaining: 4),
);

const _top = TryOnCandidate(
  productId: 'top',
  name: 'T-shirt rayé',
  slot: TryOnSlot.top,
);

TryOnResult _rendered({bool reported = false}) => TryOnResult(
  id: 'r1',
  status: TryOnStatus.succeeded,
  imageUrl: 'http://localhost/r1.webp',
  mannequin: '6-9',
  reported: reported,
  quota: const TryOnQuota(limit: 5, used: 2, remaining: 3),
);

const _signaler = 'Signaler';
const _signale = 'Signalé';
const _sheetTitle = 'Signaler cette image';
const _sendLabel = 'Envoyer le signalement';
const _thanks = 'Merci, votre signalement a été envoyé à notre équipe.';

void main() {
  late MockTryOnRepository repo;

  setUpAll(() async {
    registerFallbackValue(TryOnReportReason.other);
    // Vraie police de l'app : la police de test (Ahem) élargit chaque glyphe à
    // 1 em et fausse les tests de débordement.
    final loader = FontLoader('Nunito Sans');
    for (final weight in ['Light', 'Regular', 'Medium', 'Bold', 'Black']) {
      loader.addFont(
        File('assets/fonts/NunitoSans-$weight.ttf')
            .readAsBytes()
            .then((bytes) => ByteData.view(Uint8List.fromList(bytes).buffer)),
      );
    }
    await loader.load();
  });

  setUp(() {
    repo = MockTryOnRepository();
    when(() => repo.config()).thenAnswer((_) async => _config);
    when(
      () => repo.report(
        any(),
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(440, 1400),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const TryOnScreen(candidates: [_top]),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tryOnRepositoryProvider.overrideWithValue(repo),
          tryOnPollingProvider.overrideWithValue(
            const TryOnPolling(
              interval: Duration(milliseconds: 10),
              timeout: Duration(milliseconds: 200),
            ),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void stubCreate(TryOnResult result) {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => result);
  }

  /// Affiche un rendu terminé (l'image réseau échoue en test : exception
  /// ignorée comme dans `tryon_screen_test.dart`).
  Future<void> showRender(WidgetTester tester) async {
    await tester.tap(find.text('Voir le rendu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.text(_signaler));
    await tester.pumpAndSettle();
    tester.takeException();
  }

  AppButton sendButton(WidgetTester tester) => tester.widget<AppButton>(
    find.descendant(
      of: find.byType(TryOnReportSheet),
      matching: find.byType(AppButton),
    ),
  );

  void stubReportThrows(Failure failure) => when(
    () => repo.report(
      any(),
      reason: any(named: 'reason'),
      comment: any(named: 'comment'),
    ),
  ).thenAnswer((_) async => throw failure);

  group('bouton Signaler', () {
    testWidgets('absent avant le rendu', (tester) async {
      stubCreate(_rendered());
      await pump(tester);
      expect(find.text(_signaler), findsNothing);
      expect(find.text(_signale), findsNothing);
      expect(find.text('Généré par IA'), findsNothing);
    });

    testWidgets('absent pendant l\'attente du rendu', (tester) async {
      final gate = Completer<TryOnResult>();
      when(
        () => repo.create(
          productIds: any(named: 'productIds'),
          mannequin: any(named: 'mannequin'),
        ),
      ).thenAnswer(
        (_) async => const TryOnResult(
          id: 'r1',
          status: TryOnStatus.pending,
          mannequin: '6-9',
        ),
      );
      when(() => repo.result('r1')).thenAnswer((_) => gate.future);
      await pump(tester);
      await tester.tap(find.text('Voir le rendu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.text(_signaler), findsNothing);
      expect(find.text('Généré par IA'), findsNothing);
      gate.complete(
        const TryOnResult(id: 'r1', status: TryOnStatus.failed, mannequin: '6-9'),
      );
      await tester.pumpAndSettle();
      expect(find.text(_signaler), findsNothing);
    });

    testWidgets('présent à côté de « Généré par IA » une fois l\'image affichée',
        (tester) async {
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      expect(find.text('Généré par IA'), findsOneWidget);
      expect(find.text(_signaler), findsOneWidget);
      expect(find.text(_signale), findsNothing);
      // Même rangée : alignés verticalement (centre à centre).
      final badge = tester.getCenter(find.text('Généré par IA'));
      final report = tester.getCenter(find.text(_signaler));
      expect((badge.dy - report.dy).abs(), lessThan(1));
      expect(report.dx, greaterThan(badge.dx));
    });

    testWidgets('rendu déjà signalé : « Signalé » directement, pas d\'ouverture',
        (tester) async {
      stubCreate(_rendered(reported: true));
      await pump(tester);
      await showRender(tester);
      expect(find.text(_signale), findsOneWidget);
      expect(find.text(_signaler), findsNothing);
      await tester.tap(find.text(_signale));
      await tester.pumpAndSettle();
      expect(find.text(_sheetTitle), findsNothing);
      verifyNever(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      );
    });

    testWidgets('zone tactile d\'au moins 48 px de haut', (tester) async {
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      final target = find.ancestor(
        of: find.text(_signaler),
        matching: find.byType(GestureDetector),
      );
      expect(target, findsOneWidget);
      expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
    });

    testWidgets('libellé d\'accessibilité et rôle bouton', (tester) async {
      final handle = tester.ensureSemantics();
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      // Nœud à part : un lecteur d'écran atteint le bouton sans passer par
      // la description de l'image.
      final node = tester.getSemantics(find.text(_signaler));
      expect(node.label, "Signaler l'image générée par IA");
      expect(node.flagsCollection.isImage, isFalse);
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });
  });

  group('feuille de signalement', () {
    testWidgets('un appui ouvre la feuille ; envoi désactivé sans motif', (
      tester,
    ) async {
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      await openSheet(tester);
      expect(find.text(_sheetTitle), findsOneWidget);
      for (final reason in TryOnReportReason.values) {
        expect(find.text(reason.label), findsOneWidget, reason: reason.code);
      }
      expect(find.text('Commentaire (facultatif)'), findsOneWidget);
      expect(sendButton(tester).onPressed, isNull);

      await tester.tap(find.text(TryOnReportReason.distorted.label));
      await tester.pump();
      expect(sendButton(tester).onPressed, isNotNull);
    });

    testWidgets('envoi motif + commentaire : fermeture, merci, « Signalé »', (
      tester,
    ) async {
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      await openSheet(tester);
      await tester.tap(find.text(TryOnReportReason.inappropriate.label));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '  Image choquante ');
      await tester.tap(find.text(_sendLabel));
      await tester.pumpAndSettle();
      tester.takeException();

      verify(
        () => repo.report(
          'r1',
          reason: TryOnReportReason.inappropriate,
          // L'épuration (trim) est faite par le dépôt réel ; le mock reçoit la
          // saisie brute.
          comment: '  Image choquante ',
        ),
      ).called(1);
      expect(find.text(_sheetTitle), findsNothing);
      expect(find.text(_thanks), findsOneWidget);
      expect(find.text(_signale), findsOneWidget);
      expect(find.text(_signaler), findsNothing);

      // Plus d'ouverture possible.
      await tester.tap(find.text(_signale));
      await tester.pumpAndSettle();
      expect(find.text(_sheetTitle), findsNothing);
      verifyNever(() => repo.result(any()));
    });

    testWidgets('envoi sans commentaire : chaîne vide', (tester) async {
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      await openSheet(tester);
      await tester.tap(find.text(TryOnReportReason.other.label));
      await tester.pump();
      await tester.tap(find.text(_sendLabel));
      await tester.pumpAndSettle();
      tester.takeException();
      verify(
        () => repo.report('r1', reason: TryOnReportReason.other, comment: ''),
      ).called(1);
      expect(find.text(_signale), findsOneWidget);
    });

    testWidgets('erreur serveur : message dans la feuille, saisie conservée, '
        'nouvel essai possible', (tester) async {
      stubCreate(_rendered());
      stubReportThrows(const ServerFailure('Service indisponible', 'X'));
      await pump(tester);
      await showRender(tester);
      await openSheet(tester);
      await tester.tap(find.text(TryOnReportReason.inaccurate.label));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Mauvaise couleur');
      await tester.tap(find.text(_sendLabel));
      await tester.pumpAndSettle();
      tester.takeException();

      expect(find.text(_sheetTitle), findsOneWidget);
      expect(find.text('Service indisponible'), findsOneWidget);
      expect(find.text('Mauvaise couleur'), findsOneWidget);
      expect(find.text(_thanks), findsNothing);
      // Motif conservé : le bouton reste actif.
      expect(sendButton(tester).onPressed, isNotNull);
      expect(sendButton(tester).isLoading, isFalse);

      // Nouvel essai : succès.
      when(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).thenAnswer((_) async {});
      await tester.tap(find.text(_sendLabel));
      await tester.pumpAndSettle();
      tester.takeException();
      verify(
        () => repo.report(
          'r1',
          reason: TryOnReportReason.inaccurate,
          comment: 'Mauvaise couleur',
        ),
      ).called(2);
      expect(find.text(_sheetTitle), findsNothing);
      expect(find.text(_thanks), findsOneWidget);
      expect(find.text(_signale), findsOneWidget);
    });

    testWidgets('pendant l\'envoi : bouton en chargement, un seul appel', (
      tester,
    ) async {
      final gate = Completer<void>();
      when(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).thenAnswer((_) => gate.future);
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      await openSheet(tester);
      await tester.tap(find.text(TryOnReportReason.other.label));
      await tester.pump();
      await tester.tap(find.text(_sendLabel));
      await tester.pump();
      expect(sendButton(tester).isLoading, isTrue);
      await tester.tap(
        find.descendant(
          of: find.byType(TryOnReportSheet),
          matching: find.byType(AppButton),
        ),
        warnIfMissed: false,
      );
      await tester.pump();
      verify(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).called(1);
      gate.complete();
      await tester.pumpAndSettle();
      tester.takeException();
      expect(find.text(_signale), findsOneWidget);
    });

    testWidgets('fermer la feuille sans envoyer ne change rien', (tester) async {
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      await openSheet(tester);
      await tester.tap(find.text(TryOnReportReason.other.label));
      await tester.pump();
      // Appui sur le fond assombri.
      await tester.tapAt(const Offset(220, 40));
      await tester.pumpAndSettle();
      tester.takeException();
      expect(find.text(_sheetTitle), findsNothing);
      expect(find.text(_thanks), findsNothing);
      expect(find.text(_signaler), findsOneWidget);
      expect(find.text(_signale), findsNothing);
      verifyNever(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      );

      // Réouverture : feuille neuve, sans motif.
      await openSheet(tester);
      expect(find.text(_sheetTitle), findsOneWidget);
      expect(sendButton(tester).onPressed, isNull);
    });

    testWidgets('commentaire limité à 500 caractères', (tester) async {
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), 'a' * 600);
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text.length, TryOnReportSheet.maxCommentLength);
      expect(TryOnReportSheet.maxCommentLength, 500);
    });

    testWidgets('état conservé en changeant de mannequin puis en revenant', (
      tester,
    ) async {
      stubCreate(_rendered());
      await pump(tester);
      await showRender(tester);
      await openSheet(tester);
      await tester.tap(find.text(TryOnReportReason.other.label));
      await tester.pump();
      await tester.tap(find.text(_sendLabel));
      await tester.pumpAndSettle();
      tester.takeException();
      expect(find.text(_signale), findsOneWidget);

      await tester.tap(find.text('3–5 ans'));
      await tester.pump();
      tester.takeException();
      expect(find.text(_signale), findsNothing);
      await tester.tap(find.text('6–9 ans'));
      await tester.pump();
      tester.takeException();
      expect(find.text(_signale), findsOneWidget);
      expect(find.text(_signaler), findsNothing);
    });
  });

  group('petits écrans', () {
    testWidgets('320 px de large, échelle de texte 2.0 : écran sans débordement',
        (tester) async {
      stubCreate(_rendered());
      await pump(tester, size: const Size(320, 1800), textScale: 2);
      await tester.tap(find.text('Voir le rendu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // Seules les erreurs d'image réseau sont tolérées.
      final error = tester.takeException();
      expect(error?.toString() ?? '', isNot(contains('overflowed')), reason: '$error');
      expect(find.text(_signaler), findsOneWidget);
      expect(find.text('Généré par IA'), findsOneWidget);
    });

    testWidgets('320 px, échelle 2.0 : feuille complète sans débordement', (
      tester,
    ) async {
      stubCreate(_rendered());
      await pump(tester, size: const Size(320, 640), textScale: 2);
      await tester.tap(find.text('Voir le rendu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      tester.takeException();
      await openSheet(tester);
      expect(find.text(_sheetTitle), findsOneWidget);
      // Le contenu défile : le bouton d'envoi est atteignable.
      await tester.scrollUntilVisible(
        find.text(_sendLabel),
        100,
        scrollable: find
            .descendant(
              of: find.byType(TryOnReportSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text(_sendLabel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('aperçu seul à 320 px, échelle 2.0 : pastilles repliées',
        (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SizedBox(
              width: 288,
              child: TryOnPreview(
                mannequinUrl: null,
                resultUrl: 'http://localhost/r1.webp',
                onReport: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final error = tester.takeException();
      expect('$error', isNot(contains('overflowed')));
      expect(find.text(_signaler), findsOneWidget);
      expect(find.text('Généré par IA'), findsOneWidget);
      final report = tester.getRect(find.text(_signaler));
      expect(report.right, lessThanOrEqualTo(288 + 8));
    });
  });
}
