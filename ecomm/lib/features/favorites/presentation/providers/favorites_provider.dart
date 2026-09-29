import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../../auth/domain/auth_status.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../data/favorites_repository_impl.dart';

/// Identifiants des produits favoris, synchronisés avec le serveur (compte)
/// ou avec `shared_preferences` (invité).
///
/// À la connexion, les favoris accumulés en invité sont fusionnés dans le
/// compte avant d'être exposés.
class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final status = ref.watch(authStatusProvider);
    // Session en cours de restauration : rien à afficher pour l'instant.
    if (status == AuthStatus.unknown) return const <String>{};
    final repository = ref.watch(favoritesRepositoryProvider);
    if (status != AuthStatus.authenticated) return repository.favoriteIds();
    final ids = await repository.mergeGuestFavorites();
    // La grille a pu être chargée avant la fusion : on la recharge.
    ref.invalidate(favoritesListProvider);
    return ids;
  }

  /// Bascule le favori avec mise à jour optimiste et rollback en cas d'échec.
  /// Retourne `true` si le produit est désormais en favori.
  Future<bool> toggle(String productId) async {
    final previous = state.valueOrNull ?? const <String>{};
    final wasFavorite = previous.contains(productId);
    final next = {...previous};
    wasFavorite ? next.remove(productId) : next.add(productId);
    state = AsyncData(next);

    final repository = ref.read(favoritesRepositoryProvider);
    try {
      if (wasFavorite) {
        await repository.remove(productId);
      } else {
        await repository.add(productId);
      }
    } catch (error) {
      state = AsyncData(previous);
      throw mapToFailure(error);
    }
    // La grille de l'écran Favoris doit refléter l'ajout / le retrait.
    ref.invalidate(favoritesListProvider);
    return !wasFavorite;
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // L'erreur est exposée par `state` (AsyncError).
    }
  }
}

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

/// Identifiants connus, ou `null` tant qu'ils ne sont pas chargés : les cartes
/// produit retombent alors sur le champ `is_favorite` renvoyé par l'API.
final favoriteIdsProvider = Provider<Set<String>?>(
  (ref) => ref.watch(favoritesProvider).valueOrNull,
);

/// État de la liste paginée de l'écran Favoris.
class FavoritesListState {
  const FavoritesListState({
    required this.items,
    required this.page,
    required this.total,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  factory FavoritesListState.fromPage(PageResult<Product> page) =>
      FavoritesListState(
        items: page.items,
        page: page.page,
        total: page.total,
        hasMore: page.hasMore,
      );

  final List<Product> items;
  final int page;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;
  final Failure? loadMoreError;

  FavoritesListState copyWith({
    List<Product>? items,
    int? page,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
    Failure? loadMoreError,
    bool clearError = false,
  }) => FavoritesListState(
    items: items ?? this.items,
    page: page ?? this.page,
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
  );
}

/// Grille de l'écran Favoris (scroll infini).
class FavoritesListNotifier extends AsyncNotifier<FavoritesListState> {
  static const pageSize = 20;

  @override
  Future<FavoritesListState> build() async => FavoritesListState.fromPage(
    // `favoritesRepositoryProvider` dépend de la session : la liste se
    // recharge donc à la connexion / déconnexion.
    await ref.watch(favoritesRepositoryProvider).favorites(limit: pageSize),
  );

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        state.isLoading) {
      return;
    }
    state = AsyncData(current.copyWith(isLoadingMore: true, clearError: true));
    try {
      final next = await ref
          .read(favoritesRepositoryProvider)
          .favorites(page: current.page + 1, limit: pageSize);
      final known = {for (final product in current.items) product.id};
      state = AsyncData(
        current.copyWith(
          items: [
            ...current.items,
            ...next.items.where((p) => !known.contains(p.id)),
          ],
          page: next.page,
          total: next.total,
          hasMore: next.hasMore && next.items.isNotEmpty,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: mapToFailure(error),
        ),
      );
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // L'erreur est exposée par `state` (AsyncError).
    }
  }
}

final favoritesListProvider =
    AsyncNotifierProvider<FavoritesListNotifier, FavoritesListState>(
      FavoritesListNotifier.new,
    );
