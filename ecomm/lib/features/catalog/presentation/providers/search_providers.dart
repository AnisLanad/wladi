import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_repository_impl.dart';
import '../../data/search_history_storage.dart';
import '../../domain/catalog_entities.dart';

/// Texte de recherche « débouncé » : la valeur n'est publiée qu'après
/// [delay] sans frappe, pour ne pas appeler `/api/search` à chaque touche.
class SearchQueryNotifier extends AutoDisposeNotifier<String> {
  static const delay = Duration(milliseconds: 300);

  Timer? _timer;

  @override
  String build() {
    ref.onDispose(() => _timer?.cancel());
    return '';
  }

  void onChanged(String value) {
    _timer?.cancel();
    final term = value.trim();
    if (term.isEmpty) {
      state = '';
      return;
    }
    _timer = Timer(delay, () => state = term);
  }

  void clear() {
    _timer?.cancel();
    state = '';
  }
}

final searchQueryProvider =
    NotifierProvider.autoDispose<SearchQueryNotifier, String>(
      SearchQueryNotifier.new,
    );

final searchSuggestionsProvider = FutureProvider.autoDispose
    .family<SearchSuggestions, String>(
      (ref, q) => ref.watch(catalogRepositoryProvider).search(q),
    );

/// Historique local des recherches validées.
class SearchHistoryNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ref.watch(searchHistoryStorageProvider).read();

  Future<void> add(String term) async {
    final value = term.trim();
    if (value.isEmpty) return;
    final next = [
      value,
      ...state.where((e) => e.toLowerCase() != value.toLowerCase()),
    ].take(SearchHistoryStorage.maxEntries).toList();
    state = next;
    await ref.read(searchHistoryStorageProvider).write(next);
  }

  Future<void> remove(String term) async {
    state = state.where((e) => e != term).toList();
    await ref.read(searchHistoryStorageProvider).write(state);
  }

  Future<void> clear() async {
    state = const [];
    await ref.read(searchHistoryStorageProvider).write(const []);
  }
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(
      SearchHistoryNotifier.new,
    );
