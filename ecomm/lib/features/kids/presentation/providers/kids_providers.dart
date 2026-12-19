import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/kids_repository_impl.dart';
import '../../domain/kids_entities.dart';

/// Référentiel des centres d'intérêt (public).
final interestsCatalogProvider = FutureProvider.autoDispose<List<Interest>>(
  (ref) => ref.watch(kidsRepositoryProvider).interests(),
);

/// Enfants déjà enregistrés (pré-remplissage des écrans).
final myChildrenProvider = FutureProvider.autoDispose<List<Child>>(
  (ref) => ref.watch(kidsRepositoryProvider).children(),
);

/// Centres d'intérêt déjà choisis (slugs).
final myInterestsProvider = FutureProvider.autoDispose<Set<String>>(
  (ref) => ref.watch(kidsRepositoryProvider).myInterests(),
);

/// Enregistrement des enfants / centres d'intérêt (état de chargement et
/// erreur pour les boutons des écrans).
class KidsSaveController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool> saveChildren(List<Child> children) => _run(() async {
    await ref.read(kidsRepositoryProvider).saveChildren(children);
    ref.invalidate(myChildrenProvider);
  });

  Future<bool> saveInterests(Set<String> slugs) => _run(() async {
    await ref.read(kidsRepositoryProvider).saveInterests(slugs);
    ref.invalidate(myInterestsProvider);
  });

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    return !state.hasError;
  }
}

final kidsSaveControllerProvider =
    NotifierProvider<KidsSaveController, AsyncValue<void>>(
      KidsSaveController.new,
    );
