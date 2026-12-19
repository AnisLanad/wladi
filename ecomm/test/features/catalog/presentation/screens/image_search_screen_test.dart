import 'dart:typed_data';

import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/media/photo_picker.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/catalog/domain/catalog_entities.dart';
import 'package:ecomm/features/catalog/domain/image_search.dart';
import 'package:ecomm/features/catalog/domain/image_search_repository.dart';
import 'package:ecomm/features/catalog/presentation/screens/image_search_screen.dart';
import 'package:ecomm/features/catalog/presentation/widgets/catalog_product_card.dart';
import 'package:ecomm/shared/widgets/app_alert.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:ecomm/shared/widgets/error_state.dart';
import 'package:ecomm/shared/widgets/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../../helpers/fake_catalog_repository.dart';
import '../../../../helpers/fake_image_search_repository.dart';
import '../../../../helpers/fake_photo_picker.dart';
import '../../../../helpers/test_app.dart';

/// Dépôt dont la recherche attend un [Completer].
class _GatedRepository extends FakeImageSearchRepository {
  _GatedRepository({super.config});

  final gate = Completer<ImageSearchResult>();

  @override
  Future<ImageSearchResult> search(
    List<int> bytes, {
    required String filename,
  }) {
    searches.add((length: bytes.length, filename: filename));
    return gate.future;
  }
}

const _quota = ImageSearchQuota(limit: 10, used: 5, remaining: 5);

ImageSearchResult _result({
  ImageSearchMatch match = ImageSearchMatch.similar,
  int count = 2,
  Category? category = CatalogFixtures.polos,
  ImageSearchQuota? quota,
}) => ImageSearchResult(
  products: [for (var i = 1; i <= count; i++) CatalogFixtures.product(i)],
  match: match,
  category: category,
  quota: quota,
);

void main() {
  late FakePhotoPicker picker;

  setUp(
    () => picker = FakePhotoPicker(
      photo: PickedPhoto(bytes: testPngBytes, name: 'p.png'),
    ),
  );

  /// Monte l'écran sous un routeur minimal ; [destination] reçoit le nom de la
  /// route atteinte.
  Future<GoRouter> pump(WidgetTester tester, ImageSearchRepository repo) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('accueil')),
        GoRoute(
          path: '/image-search',
          name: AppRoutes.imageSearch,
          builder: (_, _) => const ImageSearchScreen(),
        ),
        GoRoute(
          path: '/search',
          name: AppRoutes.search,
          builder: (_, _) => const Text('ECRAN-RECHERCHE'),
        ),
        GoRoute(
          path: '/search/results',
          name: AppRoutes.searchResults,
          builder: (_, state) => Text(
            'RESULTATS ${state.uri.queryParameters['category']} '
            '${state.uri.queryParameters['title']}',
          ),
        ),
      ],
      initialLocation: '/image-search',
    );
    addTearDown(router.dispose);
    final overrides = await baseOverrides(imageSearchRepository: repo);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...overrides,
          photoPickerProvider.overrideWithValue(picker),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> choosePhoto(WidgetTester tester) async {
    await tester.tap(find.text('Choisir dans la galerie'));
    await tester.pumpAndSettle();
  }

  group('intro', () {
    testWidgets('titre, boutons, confidentialité et quota', (tester) async {
      await pump(
        tester,
        FakeImageSearchRepository(
          config: const ImageSearchConfig(enabled: true, quota: _quota),
        ),
      );
      expect(find.text('Recherche par image'), findsOneWidget);
      expect(find.text('Trouvez un article en photo'), findsOneWidget);
      expect(find.text('Prendre une photo'), findsOneWidget);
      expect(find.text('Choisir dans la galerie'), findsOneWidget);
      expect(find.textContaining('n’est pas conservée'), findsOneWidget);
      expect(find.text('Encore 5 recherches aujourd’hui.'), findsOneWidget);
    });

    testWidgets('quota de 1 : singulier', (tester) async {
      await pump(
        tester,
        FakeImageSearchRepository(
          config: const ImageSearchConfig(
            enabled: true,
            quota: ImageSearchQuota(limit: 10, used: 9, remaining: 1),
          ),
        ),
      );
      expect(find.text('Encore 1 recherche aujourd’hui.'), findsOneWidget);
    });

    testWidgets('sans quota : pas de ligne de quota', (tester) async {
      await pump(tester, FakeImageSearchRepository());
      expect(find.textContaining('Encore'), findsNothing);
      expect(find.textContaining('Limite du jour'), findsNothing);
    });

    testWidgets('quota épuisé : boutons désactivés', (tester) async {
      await pump(
        tester,
        FakeImageSearchRepository(
          config: const ImageSearchConfig(
            enabled: true,
            quota: ImageSearchQuota(limit: 10, used: 10, remaining: 0),
          ),
        ),
      );
      expect(
        find.text('Limite du jour atteinte : revenez demain.'),
        findsOneWidget,
      );
      final buttons = tester.widgetList<AppButton>(find.byType(AppButton));
      expect(buttons, hasLength(2));
      expect(buttons.every((b) => b.onPressed == null), isTrue);
      await tester.tap(find.text('Prendre une photo'), warnIfMissed: false);
      await tester.pump();
      expect(picker.sources, isEmpty);
    });

    testWidgets('fonction désactivée : état indisponible + texte', (
      tester,
    ) async {
      final router = await pump(
        tester,
        FakeImageSearchRepository(
          config: const ImageSearchConfig(enabled: false),
        ),
      );
      expect(find.text('Recherche par image indisponible'), findsOneWidget);
      expect(find.text('Prendre une photo'), findsNothing);
      await tester.tap(find.text('Rechercher par texte'));
      await tester.pumpAndSettle();
      expect(find.text('ECRAN-RECHERCHE'), findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/search');
    });
  });

  group('recherche', () {
    testWidgets('pendant la recherche : skeletons, boutons absents', (
      tester,
    ) async {
      final repo = _GatedRepository(
        config: const ImageSearchConfig(enabled: true, quota: _quota),
      );
      await pump(tester, repo);
      await tester.tap(find.text('Choisir dans la galerie'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(ProductCardSkeleton), findsWidgets);
      expect(find.text('Recherche des articles ressemblants…'), findsOneWidget);
      expect(find.text('Votre photo'), findsOneWidget);
      final change = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Changer'),
      );
      expect(change.onPressed, isNull);

      repo.gate.complete(_result());
      await tester.pumpAndSettle();
      expect(find.byType(ProductCardSkeleton), findsNothing);
    });

    testWidgets('similar : articles ressemblants + Voir plus', (tester) async {
      final repo = FakeImageSearchRepository(
        result: _result(
          quota: const ImageSearchQuota(limit: 10, used: 6, remaining: 4),
        ),
      );
      await pump(tester, repo);
      await choosePhoto(tester);
      expect(find.text('Articles ressemblants'), findsOneWidget);
      expect(find.text('2 articles'), findsOneWidget);
      expect(find.byType(CatalogProductCard), findsNWidgets(2));
      expect(find.text('Aucun article identique'), findsNothing);
      expect(find.text('Votre photo'), findsOneWidget);
      expect(find.text('Encore 4 recherches aujourd’hui.'), findsOneWidget);
      expect(repo.searches.single.filename, 'p.png');
      expect(find.text('Voir plus dans Polos'), findsOneWidget);
    });

    testWidgets('« Voir plus » ouvre les résultats de la catégorie', (
      tester,
    ) async {
      await pump(tester, FakeImageSearchRepository(result: _result()));
      await choosePhoto(tester);
      final button = find.text('Voir plus dans Polos');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('RESULTATS mens-polos Polos'), findsOneWidget);
    });

    testWidgets('sans catégorie : pas de « Voir plus »', (tester) async {
      await pump(
        tester,
        FakeImageSearchRepository(result: _result(count: 1, category: null)),
      );
      await choosePhoto(tester);
      expect(find.text('1 article'), findsOneWidget);
      expect(find.textContaining('Voir plus'), findsNothing);
    });

    testWidgets('approximate : bandeau + articles les plus proches', (
      tester,
    ) async {
      await pump(
        tester,
        FakeImageSearchRepository(
          result: _result(match: ImageSearchMatch.approximate),
        ),
      );
      await choosePhoto(tester);
      expect(find.text('Aucun article identique'), findsOneWidget);
      expect(find.text('Articles les plus proches'), findsOneWidget);
      expect(find.text('Articles ressemblants'), findsNothing);
      expect(find.byType(CatalogProductCard), findsNWidgets(2));
    });

    testWidgets('none : aucun article ressemblant + recherche texte', (
      tester,
    ) async {
      await pump(
        tester,
        FakeImageSearchRepository(result: const ImageSearchResult()),
      );
      await choosePhoto(tester);
      expect(find.text('Aucun article ressemblant'), findsOneWidget);
      expect(find.byType(CatalogProductCard), findsNothing);
      await tester.tap(find.text('Rechercher par texte'));
      await tester.pumpAndSettle();
      expect(find.text('ECRAN-RECHERCHE'), findsOneWidget);
    });

    testWidgets('annulation du picker : l\'intro reste affichée', (
      tester,
    ) async {
      picker.photo = null;
      final repo = FakeImageSearchRepository();
      await pump(tester, repo);
      await choosePhoto(tester);
      expect(find.text('Trouvez un article en photo'), findsOneWidget);
      expect(repo.searches, isEmpty);
    });

    testWidgets('bouton « Prendre une photo » utilise la caméra', (
      tester,
    ) async {
      await pump(tester, FakeImageSearchRepository(result: _result()));
      await tester.tap(find.text('Prendre une photo'));
      await tester.pumpAndSettle();
      expect(picker.sources, [PhotoSource.camera]);
    });
  });

  group('erreurs', () {
    testWidgets('réessayable : ErrorState, « Réessayer » relance', (
      tester,
    ) async {
      final repo = FakeImageSearchRepository(
        result: _result(),
        error: const NetworkFailure(),
      );
      await pump(tester, repo);
      await choosePhoto(tester);
      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.byType(AppAlert), findsNothing);
      expect(repo.searches, hasLength(1));

      repo.error = null;
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(repo.searches, hasLength(2));
      expect(repo.searches.last.filename, 'p.png');
      expect(find.byType(ErrorState), findsNothing);
      expect(find.text('Articles ressemblants'), findsOneWidget);
    });

    testWidgets('accès refusé : alerte « Accès refusé »', (tester) async {
      picker
        ..photo = null
        ..error = const PhotoAccessDenied(PhotoSource.gallery);
      await pump(tester, FakeImageSearchRepository());
      await choosePhoto(tester);
      expect(find.byType(AppAlert), findsOneWidget);
      expect(find.text('Accès refusé'), findsOneWidget);
      expect(find.textContaining('accès aux photos'), findsOneWidget);
      expect(find.byType(ErrorState), findsNothing);
    });

    testWidgets('photo invalide : « Photo non prise en charge »', (
      tester,
    ) async {
      await pump(
        tester,
        FakeImageSearchRepository(
          error: const ValidationFailure(
            'Invalide',
            fieldErrors: {
              'image': ['Format non pris en charge.'],
            },
          ),
        ),
      );
      await choosePhoto(tester);
      expect(find.text('Photo non prise en charge'), findsOneWidget);
      expect(find.text('Format non pris en charge.'), findsOneWidget);
      expect(find.byType(ErrorState), findsNothing);
    });

    testWidgets('quota dépassé : « Limite du jour atteinte », boutons off', (
      tester,
    ) async {
      await pump(
        tester,
        FakeImageSearchRepository(
          config: const ImageSearchConfig(enabled: true, quota: _quota),
          error: const TooManyRequestsFailure(
            'Plus de recherche aujourd’hui.',
            'IMAGE_SEARCH_QUOTA_EXCEEDED',
          ),
        ),
      );
      await choosePhoto(tester);
      expect(find.text('Limite du jour atteinte'), findsOneWidget);
      expect(find.text('Plus de recherche aujourd’hui.'), findsOneWidget);
      expect(find.byType(ErrorState), findsNothing);
    });

    testWidgets('erreur définitive inconnue : « Recherche impossible »', (
      tester,
    ) async {
      await pump(
        tester,
        FakeImageSearchRepository(
          error: const BusinessFailure('Refusé', code: 'IMAGE_SEARCH_REJECTED'),
        ),
      );
      await choosePhoto(tester);
      expect(find.text('Recherche impossible'), findsOneWidget);
    });
  });

  group('aperçu', () {
    testWidgets('« Changer » ouvre la feuille de source et relance', (
      tester,
    ) async {
      final repo = FakeImageSearchRepository(result: _result());
      await pump(tester, repo);
      await choosePhoto(tester);
      expect(find.text('Votre photo'), findsOneWidget);
      expect(find.text('Trouvez un article en photo'), findsNothing);

      await tester.tap(find.text('Changer'));
      await tester.pumpAndSettle();
      expect(find.text('Prendre une photo'), findsOneWidget);
      expect(find.text('Choisir dans la galerie'), findsOneWidget);

      await tester.tap(find.text('Prendre une photo'));
      await tester.pumpAndSettle();
      expect(picker.sources, [PhotoSource.gallery, PhotoSource.camera]);
      expect(repo.searches, hasLength(2));
    });

    testWidgets('feuille fermée sans choix : aucune nouvelle recherche', (
      tester,
    ) async {
      final repo = FakeImageSearchRepository(result: _result());
      await pump(tester, repo);
      await choosePhoto(tester);
      await tester.tap(find.text('Changer'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10)); // barrière de la feuille
      await tester.pumpAndSettle();
      expect(picker.sources, hasLength(1));
      expect(repo.searches, hasLength(1));
    });

    testWidgets('aperçu illisible : case de remplacement, pas de débordement', (
      tester,
    ) async {
      picker.photo = PickedPhoto(
        bytes: Uint8List.fromList(List.filled(64, 7)),
        name: 'abime.jpg',
      );
      final repo = FakeImageSearchRepository(result: _result());
      await pump(tester, repo);
      await tester.tap(find.text('Choisir dans la galerie'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final preview = find.byWidgetPredicate(
        (widget) => widget is Image && widget.semanticLabel == 'Votre photo',
      );
      expect(
        find.descendant(
          of: preview,
          matching: find.byIcon(Icons.image_outlined),
        ),
        findsOneWidget,
      );
      expect(find.text('Votre photo'), findsOneWidget);
      expect(repo.searches.single.filename, 'abime.jpg');
    });

    testWidgets('« Changer » désactivé quand le quota est épuisé', (
      tester,
    ) async {
      await pump(
        tester,
        FakeImageSearchRepository(
          result: _result(
            quota: const ImageSearchQuota(limit: 10, used: 10, remaining: 0),
          ),
        ),
      );
      await choosePhoto(tester);
      final change = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Changer'),
      );
      expect(change.onPressed, isNull);
    });
  });
}
