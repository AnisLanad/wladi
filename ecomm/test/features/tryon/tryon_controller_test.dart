import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/tryon/data/tryon_repository_impl.dart';
import 'package:ecomm/features/tryon/domain/tryon_entities.dart';
import 'package:ecomm/features/tryon/domain/tryon_repository.dart';
import 'package:ecomm/features/tryon/presentation/providers/tryon_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTryOnRepository extends Mock implements TryOnRepository {}

const _quota = TryOnQuota(limit: 5, used: 1, remaining: 4);

TryOnResult _result(
  String id,
  TryOnStatus status, {
  String? imageUrl,
  String? errorCode,
  String? errorMessage,
  TryOnQuota? quota,
}) => TryOnResult(
  id: id,
  status: status,
  imageUrl: imageUrl,
  mannequin: '6-9',
  errorCode: errorCode,
  errorMessage: errorMessage,
  quota: quota,
);

const _top = TryOnCandidate(productId: 'a', name: 'A', slot: TryOnSlot.top);
const _bottom = TryOnCandidate(
  productId: 'b',
  name: 'B',
  slot: TryOnSlot.bottom,
);

void main() {
  late MockTryOnRepository repo;
  late ProviderContainer container;
  late int configCalls;

  setUp(() {
    repo = MockTryOnRepository();
    configCalls = 0;
    when(() => repo.config()).thenAnswer((_) async {
      configCalls++;
      return const TryOnConfig(enabled: true);
    });
    container = ProviderContainer(
      overrides: [
        tryOnRepositoryProvider.overrideWithValue(repo),
        tryOnPollingProvider.overrideWithValue(
          const TryOnPolling(
            interval: Duration(milliseconds: 5),
            timeout: Duration(milliseconds: 40),
          ),
        ),
      ],
    );
    // Garde le notifier autoDispose en vie.
    container.listen(tryOnControllerProvider, (_, _) {});
    addTearDown(container.dispose);
  });

  TryOnController ctrl() => container.read(tryOnControllerProvider.notifier);
  TryOnState state() => container.read(tryOnControllerProvider);
  Future<void> generate({
    Map<String, TryOnSlot> selection = const {'a': TryOnSlot.top},
    String mannequin = '6-9',
  }) => ctrl().generate(selection: selection, mannequin: mannequin);

  test('état initial : idle, rien de choisi', () {
    expect(state().phase, TryOnPhase.idle);
    expect(state().selection, isNull);
    expect(state().isBusy, isFalse);
  });

  test('rendu déjà en cache (succeeded direct) -> done sans sondage', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer(
      (_) async => _result(
        'r1',
        TryOnStatus.succeeded,
        imageUrl: 'https://x.test/r1.webp',
        quota: _quota,
      ),
    );
    await generate();
    expect(state().phase, TryOnPhase.done);
    expect(state().result!.imageUrl, 'https://x.test/r1.webp');
    expect(state().quota, _quota);
    expect(state().errorMessage, isNull);
    verifyNever(() => repo.result(any()));
    verify(
      () => repo.create(productIds: ['a'], mannequin: '6-9'),
    ).called(1);
  });

  test('pending -> sondage -> done', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => _result('r1', TryOnStatus.pending, quota: _quota));
    var polls = 0;
    when(() => repo.result('r1')).thenAnswer((_) async {
      polls++;
      return polls < 3
          ? _result('r1', TryOnStatus.processing)
          : _result('r1', TryOnStatus.succeeded, imageUrl: 'https://x.test/a');
    });
    final phases = <TryOnPhase>[];
    container.listen(
      tryOnControllerProvider.select((s) => s.phase),
      (_, next) => phases.add(next),
    );
    await generate();
    expect(polls, 3);
    expect(phases, [
      TryOnPhase.submitting,
      TryOnPhase.waiting,
      TryOnPhase.done,
    ]);
    expect(state().result!.imageUrl, 'https://x.test/a');
  });

  test('pendant le sondage : isBusy et actions ignorées', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => _result('r1', TryOnStatus.pending));
    final gate = Completer<TryOnResult>();
    when(() => repo.result('r1')).thenAnswer((_) => gate.future);
    final running = generate();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(state().phase, TryOnPhase.waiting);
    expect(state().isBusy, isTrue);

    ctrl().selectMannequin('3-5', selection: const {'a': TryOnSlot.top});
    ctrl().toggle(
      _bottom,
      selection: const {'a': TryOnSlot.top},
      mannequin: '6-9',
    );
    await ctrl().generate(selection: const {'b': TryOnSlot.bottom}, mannequin: '6-9');
    expect(state().mannequin, '6-9');
    expect(state().selection, {'a': TryOnSlot.top});
    verify(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).called(1);

    gate.complete(
      _result('r1', TryOnStatus.succeeded, imageUrl: 'https://x.test/a'),
    );
    await running;
    expect(state().phase, TryOnPhase.done);
  });

  test('selection vide : generate ne fait rien', () async {
    await ctrl().generate(selection: const {}, mannequin: '6-9');
    expect(state().phase, TryOnPhase.idle);
    verifyNever(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    );
  });

  test('rendu failed -> message de l\'API et config invalidée', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => _result('r1', TryOnStatus.pending, quota: _quota));
    when(() => repo.result('r1')).thenAnswer(
      (_) async => _result(
        'r1',
        TryOnStatus.failed,
        errorCode: 'TRYON_REJECTED',
        errorMessage: 'Photos refusées',
      ),
    );
    await generate();
    expect(state().phase, TryOnPhase.failed);
    expect(state().errorMessage, 'Photos refusées');
    expect(state().errorCode, 'TRYON_REJECTED');
    // Un échec n'est pas décompté : quota local oublié (relu depuis les réglages).
    expect(state().quota, isNull);
  });

  test('rendu failed sans message -> message par défaut', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => _result('r1', TryOnStatus.failed));
    await generate();
    expect(state().phase, TryOnPhase.failed);
    expect(state().errorMessage, TryOnController.defaultErrorMessage);
  });

  test('succeeded sans image est traité comme un échec', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => _result('r1', TryOnStatus.succeeded));
    await generate();
    expect(state().phase, TryOnPhase.failed);
  });

  test('délai dépassé -> TRYON_TIMEOUT', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => _result('r1', TryOnStatus.pending));
    when(() => repo.result('r1')).thenAnswer(
      (_) async => _result('r1', TryOnStatus.processing),
    );
    await generate();
    expect(state().phase, TryOnPhase.failed);
    expect(state().errorCode, 'TRYON_TIMEOUT');
    expect(state().errorMessage, TryOnController.timeoutMessage);
    verify(() => repo.result('r1')).called(greaterThan(1));
  });

  test('quota dépassé (429) -> failed, code conservé, config relue', () async {
    // Charge la config pour détecter son invalidation.
    container.listen(tryOnConfigProvider, (_, _) {});
    await container.read(tryOnConfigProvider.future);
    expect(configCalls, 1);
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenThrow(
      const TooManyRequestsFailure('Plus d\'essais', 'TRYON_QUOTA_EXCEEDED'),
    );
    await generate();
    expect(state().phase, TryOnPhase.failed);
    expect(state().errorCode, 'TRYON_QUOTA_EXCEEDED');
    expect(state().errorMessage, 'Plus d\'essais');
    expect(state().quota, isNull);
    await container.read(tryOnConfigProvider.future);
    expect(configCalls, 2);
  });

  test('autre échec de création (503) : message de l\'API', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenThrow(const ServerFailure('Limite du jour', 'TRYON_BUDGET_EXHAUSTED'));
    await generate();
    expect(state().phase, TryOnPhase.failed);
    expect(state().errorCode, 'TRYON_BUDGET_EXHAUSTED');
  });

  test('erreurs réseau transitoires pendant le sondage tolérées', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => _result('r1', TryOnStatus.pending));
    final errors = <Failure>[
      const NetworkFailure(),
      const TimeoutFailure(),
      const ServerFailure(),
      const TooManyRequestsFailure(),
    ];
    var i = 0;
    when(() => repo.result('r1')).thenAnswer((_) async {
      if (i < errors.length) throw errors[i++];
      return _result('r1', TryOnStatus.succeeded, imageUrl: 'https://x.test/a');
    });
    final c = ProviderContainer(
      overrides: [
        tryOnRepositoryProvider.overrideWithValue(repo),
        tryOnPollingProvider.overrideWithValue(
          const TryOnPolling(
            interval: Duration(milliseconds: 2),
            timeout: Duration(seconds: 2),
          ),
        ),
      ],
    )..listen(tryOnControllerProvider, (_, _) {});
    addTearDown(c.dispose);
    await c
        .read(tryOnControllerProvider.notifier)
        .generate(selection: const {'a': TryOnSlot.top}, mannequin: '6-9');
    expect(c.read(tryOnControllerProvider).phase, TryOnPhase.done);
    expect(i, 4);
  });

  test('404 pendant le sondage : erreur définitive', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer((_) async => _result('r1', TryOnStatus.pending));
    when(() => repo.result('r1')).thenThrow(const NotFoundFailure());
    await generate();
    expect(state().phase, TryOnPhase.failed);
    expect(state().errorMessage, const NotFoundFailure().message);
    verify(() => repo.result('r1')).called(1);
  });

  test('changement de tenue : retour idle, puis rendu déjà vu', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer(
      (_) async =>
          _result('r1', TryOnStatus.succeeded, imageUrl: 'https://x.test/a'),
    );
    await generate();
    expect(state().phase, TryOnPhase.done);

    // Nouvelle tenue (ajout d'un bas) : plus de rendu affiché.
    ctrl().toggle(
      _bottom,
      selection: const {'a': TryOnSlot.top},
      mannequin: '6-9',
    );
    expect(state().phase, TryOnPhase.idle);
    expect(state().result, isNull);
    expect(state().selection, {'a': TryOnSlot.top, 'b': TryOnSlot.bottom});

    // Retour à la tenue précédente : rendu servi depuis la mémoire.
    ctrl().toggle(
      _bottom,
      selection: const {'a': TryOnSlot.top, 'b': TryOnSlot.bottom},
      mannequin: '6-9',
    );
    expect(state().phase, TryOnPhase.done);
    expect(state().result!.imageUrl, 'https://x.test/a');

    // Autre mannequin : idle ; retour au premier : rendu déjà vu.
    ctrl().selectMannequin('3-5', selection: const {'a': TryOnSlot.top});
    expect(state().phase, TryOnPhase.idle);
    expect(state().mannequin, '3-5');
    ctrl().selectMannequin('6-9', selection: const {'a': TryOnSlot.top});
    expect(state().phase, TryOnPhase.done);
    verify(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).called(1);
  });

  test('après un échec, retoucher la tenue efface l\'erreur', () async {
    when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenThrow(const NetworkFailure());
    await generate();
    expect(state().phase, TryOnPhase.failed);
    ctrl().toggle(
      _bottom,
      selection: const {'a': TryOnSlot.top},
      mannequin: '6-9',
    );
    expect(state().phase, TryOnPhase.idle);
    expect(state().errorMessage, isNull);
    expect(state().errorCode, isNull);
  });

  test('toggle remplace le même type et respecte maxItems', () {
    ctrl().toggle(
      _top,
      selection: const {'x': TryOnSlot.top},
      mannequin: '6-9',
    );
    expect(state().selection, {'a': TryOnSlot.top});
    ctrl().toggle(
      _bottom,
      selection: const {'a': TryOnSlot.top},
      mannequin: '6-9',
      maxItems: 1,
    );
    // Maximum atteint : sélection inchangée.
    expect(state().selection, {'a': TryOnSlot.top});
  });

  group('markReported', () {
    void stubSucceeded() => when(
      () => repo.create(
        productIds: any(named: 'productIds'),
        mannequin: any(named: 'mannequin'),
      ),
    ).thenAnswer(
      (_) async =>
          _result('r1', TryOnStatus.succeeded, imageUrl: 'https://x.test/a'),
    );

    test('le résultat affiché passe à reported: true', () async {
      stubSucceeded();
      await generate();
      expect(state().result!.reported, isFalse);
      ctrl().markReported('r1');
      expect(state().result!.reported, isTrue);
      expect(state().phase, TryOnPhase.done);
      expect(state().result!.imageUrl, 'https://x.test/a');
    });

    test('conservé après changement de tenue puis retour', () async {
      stubSucceeded();
      await generate();
      ctrl().markReported('r1');

      ctrl().toggle(
        _bottom,
        selection: const {'a': TryOnSlot.top},
        mannequin: '6-9',
      );
      expect(state().result, isNull);
      ctrl().toggle(
        _bottom,
        selection: const {'a': TryOnSlot.top, 'b': TryOnSlot.bottom},
        mannequin: '6-9',
      );
      expect(state().result!.reported, isTrue);

      ctrl().selectMannequin('3-5', selection: const {'a': TryOnSlot.top});
      expect(state().result, isNull);
      ctrl().selectMannequin('6-9', selection: const {'a': TryOnSlot.top});
      expect(state().result!.reported, isTrue);
    });

    test('marqué hors de l\'écran de la tenue : cache mis à jour', () async {
      stubSucceeded();
      await generate();
      // Autre tenue affichée au moment du signalement.
      ctrl().selectMannequin('3-5', selection: const {'a': TryOnSlot.top});
      expect(state().result, isNull);
      ctrl().markReported('r1');
      expect(state().result, isNull);
      ctrl().selectMannequin('6-9', selection: const {'a': TryOnSlot.top});
      expect(state().result!.reported, isTrue);
    });

    test('un autre identifiant ne change rien', () async {
      stubSucceeded();
      await generate();
      final before = state();
      ctrl().markReported('autre');
      expect(state(), before);
      expect(state().result!.reported, isFalse);
      ctrl().selectMannequin('3-5', selection: const {'a': TryOnSlot.top});
      ctrl().selectMannequin('6-9', selection: const {'a': TryOnSlot.top});
      expect(state().result!.reported, isFalse);
    });

    test('sans rendu : sans effet', () {
      final before = state();
      ctrl().markReported('r1');
      expect(state(), before);
    });
  });

  group('TryOnReportController', () {
    setUpAll(() => registerFallbackValue(TryOnReportReason.other));

    AsyncValue<void> reportState() =>
        container.read(tryOnReportControllerProvider);
    TryOnReportController reporter() =>
        container.read(tryOnReportControllerProvider.notifier);

    setUp(() {
      container.listen(tryOnReportControllerProvider, (_, _) {});
    });

    test('état initial : AsyncData(null)', () {
      expect(reportState(), const AsyncData<void>(null));
    });

    test('succès : true, AsyncData et appel du dépôt', () async {
      when(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).thenAnswer((_) async {});
      final ok = await reporter().submit(
        'r1',
        reason: TryOnReportReason.inaccurate,
        comment: 'Mauvaise couleur',
      );
      expect(ok, isTrue);
      expect(reportState().hasError, isFalse);
      expect(reportState().isLoading, isFalse);
      verify(
        () => repo.report(
          'r1',
          reason: TryOnReportReason.inaccurate,
          comment: 'Mauvaise couleur',
        ),
      ).called(1);
    });

    test('passe par loading pendant l\'envoi', () async {
      final gate = Completer<void>();
      when(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).thenAnswer((_) => gate.future);
      final states = <bool>[];
      container.listen(
        tryOnReportControllerProvider,
        (_, next) => states.add(next.isLoading),
      );
      final future = reporter().submit('r1', reason: TryOnReportReason.other);
      expect(reportState().isLoading, isTrue);
      gate.complete();
      expect(await future, isTrue);
      expect(states, [true, false]);
    });

    test('Failure : false et AsyncError(Failure)', () async {
      when(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).thenThrow(const ServerFailure('Service indisponible', 'X'));
      final ok = await reporter().submit(
        'r1',
        reason: TryOnReportReason.other,
      );
      expect(ok, isFalse);
      expect(reportState().hasError, isTrue);
      expect(reportState().error, isA<ServerFailure>());
      expect((reportState().error as Failure).message, 'Service indisponible');
    });

    test('nouvel essai après une erreur : l\'erreur disparaît', () async {
      var calls = 0;
      when(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).thenAnswer((_) async {
        if (++calls == 1) throw const NetworkFailure();
      });
      expect(
        await reporter().submit('r1', reason: TryOnReportReason.other),
        isFalse,
      );
      expect(reportState().hasError, isTrue);
      expect(
        await reporter().submit('r1', reason: TryOnReportReason.other),
        isTrue,
      );
      expect(reportState().hasError, isFalse);
    });

    test('second envoi pendant le chargement ignoré', () async {
      final gate = Completer<void>();
      when(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).thenAnswer((_) => gate.future);
      final first = reporter().submit('r1', reason: TryOnReportReason.other);
      final second = await reporter().submit(
        'r1',
        reason: TryOnReportReason.distorted,
      );
      expect(second, isFalse);
      gate.complete();
      expect(await first, isTrue);
      verify(
        () => repo.report(
          any(),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      ).called(1);
    });
  });
}
