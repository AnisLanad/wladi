import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/media/photo_picker.dart';
import 'package:ecomm/features/catalog/data/image_search_repository_impl.dart';
import 'package:ecomm/features/catalog/domain/image_search.dart';
import 'package:ecomm/features/catalog/domain/image_search_repository.dart';
import 'package:ecomm/features/catalog/presentation/providers/image_search_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_catalog_repository.dart';
import '../../../../helpers/fake_image_search_repository.dart';
import '../../../../helpers/fake_photo_picker.dart';

/// Dépôt dont chaque recherche attend un [Completer] (ordre contrôlé).
class _GatedRepository implements ImageSearchRepository {
  final pending = <Completer<ImageSearchResult>>[];
  final names = <String>[];
  var configCalls = 0;
  ImageSearchConfig config = const ImageSearchConfig(enabled: true);

  @override
  Future<ImageSearchConfig> getConfig() async {
    configCalls++;
    return config;
  }

  @override
  Future<ImageSearchResult> search(
    List<int> bytes, {
    required String filename,
  }) {
    names.add(filename);
    final completer = Completer<ImageSearchResult>();
    pending.add(completer);
    return completer.future;
  }
}

PickedPhoto _photo([String name = 'a.jpg']) =>
    PickedPhoto(bytes: testPngBytes, name: name);

ImageSearchResult _result({
  ImageSearchQuota? quota = const ImageSearchQuota(
    limit: 10,
    used: 1,
    remaining: 9,
  ),
}) => ImageSearchResult(
  products: [CatalogFixtures.product(1)],
  match: ImageSearchMatch.similar,
  quota: quota,
);

void main() {
  late FakePhotoPicker picker;
  late FakeImageSearchRepository repo;

  ProviderContainer makeContainer(ImageSearchRepository repository) {
    final container = ProviderContainer(
      overrides: [
        photoPickerProvider.overrideWithValue(picker),
        imageSearchRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Garde le provider autoDispose en vie.
  ProviderSubscription<ImageSearchState> keep(ProviderContainer c) =>
      c.listen(imageSearchControllerProvider, (_, _) {});

  setUp(() {
    picker = FakePhotoPicker(photo: _photo());
    repo = FakeImageSearchRepository(result: _result());
  });

  test('état initial : idle, rien à réessayer', () {
    final c = makeContainer(repo);
    keep(c);
    final state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.idle);
    expect(state.isBusy, isFalse);
    expect(state.canRetry, isFalse);
    expect(state.photo, isNull);
  });

  test('picker annulé : état inchangé, aucune recherche', () async {
    picker.photo = null;
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.gallery);
    expect(c.read(imageSearchControllerProvider), const ImageSearchState());
    expect(repo.searches, isEmpty);
    expect(picker.sources, [PhotoSource.gallery]);
  });

  test('succès : done, résultat, quota mis à jour, nom transmis', () async {
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.camera);
    final state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.done);
    expect(state.result!.products, hasLength(1));
    expect(state.quota!.remaining, 9);
    expect(state.photo!.name, 'a.jpg');
    expect(repo.searches.single.filename, 'a.jpg');
    expect(picker.sources, [PhotoSource.camera]);
  });

  test('succès sans quota dans la réponse : ancien quota conservé', () async {
    final c = makeContainer(repo);
    keep(c);
    final controller = c.read(imageSearchControllerProvider.notifier);
    await controller.pickAndSearch(PhotoSource.camera);
    repo.result = _result(quota: null);
    await controller.pickAndSearch(PhotoSource.camera);
    expect(c.read(imageSearchControllerProvider).quota!.remaining, 9);
  });

  test('PhotoAccessDenied : failed, code dédié, pas de retry', () async {
    picker.error = const PhotoAccessDenied(PhotoSource.camera);
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.camera);
    final state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.failed);
    expect(state.errorCode, ImageSearchController.accessDeniedCode);
    expect(state.errorCode, 'PHOTO_ACCESS_DENIED');
    expect(state.errorMessage, contains('appareil photo'));
    expect(state.canRetry, isFalse);
    expect(repo.searches, isEmpty);
  });

  test('exception du picker : IMAGE_SEARCH_INVALID_PHOTO', () async {
    picker.error = Exception('boom');
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.gallery);
    final state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.failed);
    expect(state.errorCode, 'IMAGE_SEARCH_INVALID_PHOTO');
    expect(state.errorMessage, ImageSearchController.pickerErrorMessage);
    expect(state.canRetry, isFalse);
  });

  test('ValidationFailure : message du champ image, pas de retry', () async {
    repo.error = const ValidationFailure(
      'Données invalides',
      fieldErrors: {
        'image': ['Photo trop lourde (8 Mo max).'],
      },
    );
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.gallery);
    final state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.failed);
    expect(state.errorMessage, 'Photo trop lourde (8 Mo max).');
    expect(state.errorCode, 'IMAGE_SEARCH_INVALID_PHOTO');
    expect(state.canRetry, isFalse);
  });

  test('ValidationFailure sans champ image : message général', () async {
    repo.error = const ValidationFailure('Données invalides');
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.gallery);
    expect(
      c.read(imageSearchControllerProvider).errorMessage,
      'Données invalides',
    );
  });

  test('ServerFailure : réessayable ; retry renvoie la même photo', () async {
    repo.error = const ServerFailure();
    final c = makeContainer(repo);
    keep(c);
    final controller = c.read(imageSearchControllerProvider.notifier);
    await controller.pickAndSearch(PhotoSource.gallery);
    var state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.failed);
    expect(state.canRetry, isTrue);

    repo.error = null;
    await controller.retry();
    state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.done);
    expect(state.errorMessage, isNull);
    expect(repo.searches, hasLength(2));
    expect(repo.searches.last.filename, 'a.jpg');
    expect(picker.sources, hasLength(1));
  });

  test('NetworkFailure : réessayable', () async {
    repo.error = const NetworkFailure();
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.gallery);
    final state = c.read(imageSearchControllerProvider);
    expect(state.canRetry, isTrue);
    expect(state.errorMessage, const NetworkFailure().message);
  });

  test('réponse illisible (erreur hors Failure) : échec réessayable', () async {
    repo.error = TypeError();
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.gallery);
    final state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.failed);
    expect(state.isBusy, isFalse);
    expect(state.canRetry, isTrue);
    expect(state.errorMessage, const UnknownFailure().message);
  });

  test('erreur hors Exception du picker : photo non prise en charge', () async {
    picker.error = StateError('plugin');
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.camera);
    final state = c.read(imageSearchControllerProvider);
    expect(state.errorCode, ImageSearchController.invalidPhotoCode);
    expect(repo.searches, isEmpty);
  });

  test('message vide : message par défaut', () async {
    repo.error = const ServerFailure('');
    final c = makeContainer(repo);
    keep(c);
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.gallery);
    expect(
      c.read(imageSearchControllerProvider).errorMessage,
      ImageSearchController.defaultErrorMessage,
    );
  });

  test('retry sans photo : ne fait rien', () async {
    final c = makeContainer(repo);
    keep(c);
    await c.read(imageSearchControllerProvider.notifier).retry();
    expect(repo.searches, isEmpty);
    expect(c.read(imageSearchControllerProvider).phase, ImageSearchPhase.idle);
  });

  test('quota dépassé : quota effacé, config relue, pas de retry', () async {
    final c = makeContainer(repo);
    keep(c);
    final controller = c.read(imageSearchControllerProvider.notifier);
    await controller.pickAndSearch(PhotoSource.gallery); // quota 9
    // Config chargée et gardée en vie.
    c.listen(imageSearchConfigProvider, (_, _) {});
    await c.read(imageSearchConfigProvider.future);
    expect(repo.configCalls, 1);

    repo.error = const TooManyRequestsFailure(
      'Limite atteinte',
      'IMAGE_SEARCH_QUOTA_EXCEEDED',
    );
    await controller.pickAndSearch(PhotoSource.gallery);
    final state = c.read(imageSearchControllerProvider);
    expect(state.phase, ImageSearchPhase.failed);
    expect(state.errorCode, 'IMAGE_SEARCH_QUOTA_EXCEEDED');
    expect(state.quota, isNull);
    expect(state.canRetry, isFalse);

    await c.read(imageSearchConfigProvider.future);
    expect(repo.configCalls, 2);
  });

  test('fonction désactivée : imageSearchEnabledProvider invalidé', () async {
    final c = makeContainer(repo);
    keep(c);
    c.listen(imageSearchEnabledProvider, (_, _) {});
    expect(await c.read(imageSearchEnabledProvider.future), isTrue);
    expect(repo.configCalls, 1);

    repo.config = const ImageSearchConfig(enabled: false);
    repo.error = const ForbiddenFailure('Désactivée', 'IMAGE_SEARCH_DISABLED');
    await c
        .read(imageSearchControllerProvider.notifier)
        .pickAndSearch(PhotoSource.gallery);
    final state = c.read(imageSearchControllerProvider);
    expect(state.errorCode, 'IMAGE_SEARCH_DISABLED');
    expect(state.canRetry, isFalse);

    expect(await c.read(imageSearchEnabledProvider.future), isFalse);
    expect(repo.configCalls, 2);
  });

  test('IMAGE_SEARCH_REJECTED / BUDGET_EXHAUSTED : pas de retry', () async {
    final c = makeContainer(repo);
    keep(c);
    final controller = c.read(imageSearchControllerProvider.notifier);
    for (final code in [
      'IMAGE_SEARCH_REJECTED',
      'IMAGE_SEARCH_BUDGET_EXHAUSTED',
    ]) {
      repo.error = BusinessFailure('non', code: code);
      await controller.pickAndSearch(PhotoSource.gallery);
      expect(c.read(imageSearchControllerProvider).canRetry, isFalse);
    }
  });

  test('imageSearchEnabledProvider / config lisent le dépôt', () async {
    repo.config = const ImageSearchConfig(
      enabled: true,
      quota: ImageSearchQuota(limit: 5, used: 5, remaining: 0),
    );
    final c = makeContainer(repo);
    c.listen(imageSearchConfigProvider, (_, _) {});
    expect(
      (await c.read(imageSearchConfigProvider.future)).quota!.remaining,
      0,
    );
  });

  test('imageSearchEnabledProvider : erreur -> pas de valeur', () async {
    final c = makeContainer(_ThrowingConfigRepository());
    c.listen(imageSearchEnabledProvider, (_, _) {});
    await expectLater(
      c.read(imageSearchEnabledProvider.future),
      throwsA(isA<NetworkFailure>()),
    );
    expect(c.read(imageSearchEnabledProvider).valueOrNull, isNull);
  });

  group('concurrence', () {
    test('double appel pendant une recherche : ignoré', () async {
      final gated = _GatedRepository();
      final c = makeContainer(gated);
      keep(c);
      final controller = c.read(imageSearchControllerProvider.notifier);
      final first = controller.pickAndSearch(PhotoSource.camera);
      await pumpEventQueue();
      expect(c.read(imageSearchControllerProvider).isBusy, isTrue);

      await controller.pickAndSearch(PhotoSource.gallery);
      await controller.retry();
      expect(picker.sources, [PhotoSource.camera]);
      expect(gated.pending, hasLength(1));

      gated.pending.single.complete(_result());
      await first;
      expect(
        c.read(imageSearchControllerProvider).phase,
        ImageSearchPhase.done,
      );
    });

    test('réponse arrivée après dispose : ignorée sans exception', () async {
      final gated = _GatedRepository();
      final c = makeContainer(gated);
      final sub = keep(c);
      final future = c
          .read(imageSearchControllerProvider.notifier)
          .pickAndSearch(PhotoSource.camera);
      await pumpEventQueue();
      sub.close();
      await pumpEventQueue(); // autoDispose détruit le notifier
      gated.pending.single.completeError(
        const TooManyRequestsFailure('x', 'IMAGE_SEARCH_QUOTA_EXCEEDED'),
      );
      await future; // aucune exception (ni invalidate sur un ref détruit)
    });

    test('réponse positive après dispose : ignorée', () async {
      final gated = _GatedRepository();
      final c = makeContainer(gated);
      final sub = keep(c);
      final future = c
          .read(imageSearchControllerProvider.notifier)
          .pickAndSearch(PhotoSource.camera);
      await pumpEventQueue();
      sub.close();
      await pumpEventQueue();
      gated.pending.single.complete(_result());
      await future;
    });

    test('picker terminé après dispose : ignoré', () async {
      final gated = _GatedRepository();
      final completer = Completer<PickedPhoto?>();
      picker.onPick = (_) => completer.future;
      final c = makeContainer(gated);
      final sub = keep(c);
      final future = c
          .read(imageSearchControllerProvider.notifier)
          .pickAndSearch(PhotoSource.camera);
      await pumpEventQueue();
      sub.close();
      await pumpEventQueue();
      completer.complete(_photo());
      await future;
      expect(gated.pending, isEmpty);
    });

    test('réponse d\'une recherche périmée n\'écrase pas la récente', () async {
      final gated = _GatedRepository();
      final c = makeContainer(gated);
      keep(c);
      final controller = c.read(imageSearchControllerProvider.notifier);

      picker.photo = _photo('premiere.jpg');
      final first = controller.pickAndSearch(PhotoSource.camera);
      await pumpEventQueue();
      expect(gated.names, ['premiere.jpg']);

      // Échec de la 1re ... mais on simule une recherche plus récente en
      // lançant retry() une fois la 1re terminée en erreur réseau.
      gated.pending[0].completeError(const NetworkFailure());
      await first;
      expect(c.read(imageSearchControllerProvider).canRetry, isTrue);

      final second = controller.retry();
      await pumpEventQueue();
      expect(gated.pending, hasLength(2));
      expect(c.read(imageSearchControllerProvider).isBusy, isTrue);

      gated.pending[1].complete(_result());
      await second;
      final state = c.read(imageSearchControllerProvider);
      expect(state.phase, ImageSearchPhase.done);
      expect(state.result!.products, hasLength(1));
    });

    test(
      'recherche plus récente pendant le picker : ancienne ignorée',
      () async {
        final gated = _GatedRepository();
        final slow = Completer<PickedPhoto?>();
        var calls = 0;
        picker.onPick = (_) {
          calls++;
          return calls == 1 ? slow.future : Future.value(_photo('rapide.jpg'));
        };
        final c = makeContainer(gated);
        keep(c);
        final controller = c.read(imageSearchControllerProvider.notifier);

        final first = controller.pickAndSearch(
          PhotoSource.camera,
        ); // picker lent
        await pumpEventQueue();
        // Le picker n'a pas posé l'état busy : un second appel est accepté.
        final second = controller.pickAndSearch(PhotoSource.gallery);
        await pumpEventQueue();
        expect(gated.names, ['rapide.jpg']);

        slow.complete(_photo('lente.jpg')); // périmée : ignorée
        await first;
        expect(gated.names, ['rapide.jpg']);

        gated.pending.single.complete(_result());
        await second;
        final state = c.read(imageSearchControllerProvider);
        expect(state.phase, ImageSearchPhase.done);
        expect(state.photo!.name, 'rapide.jpg');
      },
    );
  });
}

class _ThrowingConfigRepository implements ImageSearchRepository {
  @override
  Future<ImageSearchConfig> getConfig() async => throw const NetworkFailure();

  @override
  Future<ImageSearchResult> search(
    List<int> bytes, {
    required String filename,
  }) async => throw const NetworkFailure();
}
