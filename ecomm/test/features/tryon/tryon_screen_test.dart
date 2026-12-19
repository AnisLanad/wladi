import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/tryon/data/tryon_repository_impl.dart';
import 'package:ecomm/features/tryon/domain/tryon_entities.dart';
import 'package:ecomm/features/tryon/domain/tryon_repository.dart';
import 'package:ecomm/features/tryon/presentation/providers/tryon_providers.dart';
import 'package:ecomm/features/tryon/presentation/screens/tryon_screen.dart';
import 'package:ecomm/features/tryon/presentation/widgets/tryon_candidate_tile.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:ecomm/shared/widgets/selectable_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockTryOnRepository extends Mock implements TryOnRepository {}

const _mannequins = [
  TryOnMannequin(ageRange: '0-2', label: '0–2 ans'),
  TryOnMannequin(ageRange: '3-5', label: '3–5 ans'),
  TryOnMannequin(ageRange: '6-9', label: '6–9 ans'),
  TryOnMannequin(ageRange: '10-13', label: '10–13 ans'),
  TryOnMannequin(ageRange: '14-18', label: '14–18 ans'),
];

TryOnConfig _config({
  bool enabled = true,
  TryOnQuota? quota = const TryOnQuota(limit: 5, used: 1, remaining: 4),
  String defaultMannequin = '6-9',
  List<TryOnMannequin> mannequins = _mannequins,
}) => TryOnConfig(
  enabled: enabled,
  mannequins: mannequins,
  defaultMannequin: defaultMannequin,
  quota: quota,
);

const _top = TryOnCandidate(productId: 'top', name: 'T-shirt rayé', slot: TryOnSlot.top);
const _bottom = TryOnCandidate(productId: 'bot', name: 'Jean slim', slot: TryOnSlot.bottom);
const _dress = TryOnCandidate(productId: 'dress', name: 'Robe fleurie', slot: TryOnSlot.fullBody);
const _shoes = TryOnCandidate(productId: 'shoes', name: 'Baskets', slot: TryOnSlot.shoes);

void main() {
  late MockTryOnRepository repo;

  setUp(() {
    repo = MockTryOnRepository();
    when(() => repo.config()).thenAnswer((_) async => _config());
  });

  Future<void> pump(
    WidgetTester tester, {
    List<TryOnCandidate>? candidates = const [_top, _bottom],
    Set<String> preselected = const {},
    VoidCallback? onBackToCart,
  }) async {
    tester.view.physicalSize = const Size(440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => TryOnScreen(
            candidates: candidates,
            preselected: preselected,
            onBackToCart: onBackToCart,
          ),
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
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
  }

  void stubCreate(TryOnResult Function() build) {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => build());
  }

  Set<String> selectedIds(WidgetTester tester) => {
    for (final tile in tester.widgetList<TryOnCandidateTile>(
      find.byType(TryOnCandidateTile),
    ))
      if (tile.selected) tile.candidate.productId,
  };

  testWidgets('chargement : candidates null -> loader', (tester) async {
    await pump(tester, candidates: null);
    await tester.pump();
    expect(find.text('Essayage virtuel'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(TryOnCandidateTile), findsNothing);
  });

  testWidgets('chargement des réglages : loader puis contenu', (tester) async {
    final gate = Completer<TryOnConfig>();
    when(() => repo.config()).thenAnswer((_) => gate.future);
    await pump(tester);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    gate.complete(_config());
    await tester.pumpAndSettle();
    expect(find.byType(TryOnCandidateTile), findsNWidgets(2));
  });

  testWidgets('erreur de réglages : message et Réessayer', (tester) async {
    var calls = 0;
    when(() => repo.config()).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const NetworkFailure();
      return _config();
    });
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Vous êtes hors ligne'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.byType(TryOnCandidateTile), findsNWidgets(2));
  });

  testWidgets('fonction désactivée : message d\'indisponibilité', (tester) async {
    when(() => repo.config()).thenAnswer((_) async => _config(enabled: false));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text(TryOnScreen.unavailableMessage), findsOneWidget);
    expect(find.byType(TryOnCandidateTile), findsNothing);
    expect(find.text('Voir le rendu'), findsNothing);
  });

  testWidgets('aucun mannequin : traité comme indisponible', (tester) async {
    when(() => repo.config()).thenAnswer((_) async => _config(mannequins: const []));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text(TryOnScreen.unavailableMessage), findsOneWidget);
  });

  testWidgets('panier sans article essayable : retour au panier', (tester) async {
    var back = 0;
    await pump(tester, candidates: const [], onBackToCart: () => back++);
    await tester.pumpAndSettle();
    expect(find.text('Aucun article à essayer'), findsOneWidget);
    await tester.tap(find.text('Retour au panier'));
    expect(back, 1);
  });

  testWidgets('panier sans article essayable et sans callback : pas de bouton', (
    tester,
  ) async {
    await pump(tester, candidates: const []);
    await tester.pumpAndSettle();
    expect(find.text('Aucun article à essayer'), findsOneWidget);
    expect(find.text('Retour au panier'), findsNothing);
  });

  testWidgets('sélection de départ : articles cochés dans le panier', (
    tester,
  ) async {
    await pump(tester, preselected: const {'bot'});
    await tester.pumpAndSettle();
    expect(selectedIds(tester), {'bot'});
    expect(find.text('1/4'), findsOneWidget);
  });

  testWidgets('sélection de départ : aucun coché -> tous (compatibles)', (
    tester,
  ) async {
    await pump(tester, candidates: const [_top, _bottom, _shoes]);
    await tester.pumpAndSettle();
    expect(selectedIds(tester), {'top', 'bot', 'shoes'});
    expect(find.text('3/4'), findsOneWidget);
  });

  testWidgets('puces d\'âge : 5 tranches, défaut = mannequin par défaut', (
    tester,
  ) async {
    when(() => repo.config()).thenAnswer((_) async => _config(defaultMannequin: '3-5'));
    await pump(tester);
    await tester.pumpAndSettle();
    final chips = tester.widgetList<SelectableChip>(find.byType(SelectableChip)).toList();
    expect(chips.map((c) => c.label), ['0–2 ans', '3–5 ans', '6–9 ans', '10–13 ans', '14–18 ans']);
    expect(chips.where((c) => c.selected).map((c) => c.label), ['3–5 ans']);
    await tester.tap(find.text('14–18 ans'));
    await tester.pump();
    final after = tester.widgetList<SelectableChip>(find.byType(SelectableChip));
    expect(after.where((c) => c.selected).map((c) => c.label), ['14–18 ans']);
  });

  testWidgets('une robe retire le haut et le bas ; un haut retire la robe', (
    tester,
  ) async {
    await pump(tester, candidates: const [_top, _bottom, _dress, _shoes]);
    await tester.pumpAndSettle();
    expect(selectedIds(tester), {'top', 'bot', 'shoes'});
    await tester.tap(find.text('Robe fleurie'));
    await tester.pump();
    expect(selectedIds(tester), {'dress', 'shoes'});
    await tester.tap(find.text('T-shirt rayé'));
    await tester.pump();
    expect(selectedIds(tester), {'top', 'shoes'});
  });

  testWidgets('retirer un article le désélectionne ; vide -> bouton inactif', (
    tester,
  ) async {
    await pump(tester, candidates: const [_top]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('T-shirt rayé'));
    await tester.pump();
    expect(selectedIds(tester), isEmpty);
    final button = tester.widget<AppButton>(find.widgetWithText(AppButton, 'Voir le rendu'));
    expect(button.onPressed, isNull);
  });

  testWidgets('libellé du quota selon les essais restants', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text("4 essais restants aujourd'hui"), findsOneWidget);
  });

  testWidgets('quota : 1 restant et épuisé', (tester) async {
    when(() => repo.config()).thenAnswer(
      (_) async => _config(quota: const TryOnQuota(limit: 5, used: 4, remaining: 1)),
    );
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text("1 essai restant aujourd'hui"), findsOneWidget);
  });

  testWidgets('quota épuisé : message dédié', (tester) async {
    when(() => repo.config()).thenAnswer(
      (_) async => _config(quota: const TryOnQuota(limit: 5, used: 5, remaining: 0)),
    );
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining("Plus d'essai disponible"), findsOneWidget);
  });

  testWidgets('quota null (invité) : aucun libellé de quota', (tester) async {
    when(() => repo.config()).thenAnswer((_) async => _config(quota: null));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('essai'), findsNothing);
  });

  testWidgets('« Voir le rendu » : envoie les articles cochés (rendu sans image = échec)', (
    tester,
  ) async {
    stubCreate(
      () => const TryOnResult(
        id: 'r1',
        status: TryOnStatus.succeeded,
        // Pas d'URL réelle : évite tout chargement réseau d'image.
        mannequin: '6-9',
        quota: TryOnQuota(limit: 5, used: 2, remaining: 3),
      ),
    );
    await pump(tester, preselected: const {'top', 'bot'});
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le rendu'));
    await tester.pumpAndSettle();
    verify(
      () => repo.create(productIds: ['top', 'bot'], mannequin: '6-9'),
    ).called(1);
    // Rendu sans image : traité en échec, bouton « Réessayer ».
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('succès : rendu terminé, quota mis à jour, bouton masqué', (
    tester,
  ) async {
    stubCreate(
      () => const TryOnResult(
        id: 'r1',
        status: TryOnStatus.succeeded,
        imageUrl: 'http://localhost/r1.webp',
        mannequin: '6-9',
        quota: TryOnQuota(limit: 5, used: 2, remaining: 3),
      ),
    );
    await pump(tester, candidates: const [_top]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le rendu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    verify(() => repo.create(productIds: ['top'], mannequin: '6-9')).called(1);
    expect(find.text("3 essais restants aujourd'hui"), findsOneWidget);
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.onPressed, isNull, reason: 'rendu affiché : rien à relancer');
    tester.takeException();
  });

  testWidgets('pendant la génération : chargement, article et âge figés', (
    tester,
  ) async {
    final gate = Completer<TryOnResult>();
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) => gate.future);
    await pump(tester, candidates: const [_top]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le rendu'));
    await tester.pump();
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.isLoading, isTrue);
    final tile = tester.widget<TryOnCandidateTile>(find.byType(TryOnCandidateTile));
    expect(tile.enabled, isFalse);

    // Le mannequin ne change pas pendant un rendu (puces sous IgnorePointer,
    // `enabled` reste vrai : pas de style barré).
    final chips = tester.widgetList<SelectableChip>(find.byType(SelectableChip));
    expect(chips.every((c) => c.enabled), isTrue);
    await tester.tap(find.text('14–18 ans'), warnIfMissed: false);
    await tester.pump();
    final after = tester.widgetList<SelectableChip>(find.byType(SelectableChip));
    expect(after.where((c) => c.selected).map((c) => c.label), ['6–9 ans']);

    gate.complete(const TryOnResult(id: 'r', status: TryOnStatus.failed, mannequin: '6-9'));
    await tester.pumpAndSettle();
  });

  testWidgets('échec : alerte d\'erreur et « Réessayer » relance', (tester) async {
    var calls = 0;
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const ServerFailure('Le rendu a échoué', 'X');
      return const TryOnResult(id: 'r', status: TryOnStatus.failed, mannequin: '6-9');
    });
    await pump(tester, candidates: const [_top]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le rendu'));
    await tester.pumpAndSettle();
    expect(find.text('Le rendu a échoué'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
    expect(find.text('Voir le rendu'), findsNothing);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('Le rendu a échoué'), findsNothing);
  });

  testWidgets('quota dépassé (429) : message affiché', (tester) async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenThrow(const TooManyRequestsFailure('Plus d\'essais pour aujourd\'hui', 'TRYON_QUOTA_EXCEEDED'));
    await pump(tester, candidates: const [_top]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir le rendu'));
    await tester.pumpAndSettle();
    expect(find.text('Plus d\'essais pour aujourd\'hui'), findsOneWidget);
  });

  testWidgets('avertissement IA toujours affiché', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('Image générée par intelligence artificielle'), findsOneWidget);
  });
}
