import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';

/// Historique local des recherches (le plus récent en premier).
class SearchHistoryStorage {
  SearchHistoryStorage(this._prefs);

  final SharedPreferences _prefs;

  static const key = 'catalog.search_history';
  static const maxEntries = 10;

  List<String> read() => _prefs.getStringList(key) ?? const [];

  Future<void> write(List<String> entries) =>
      _prefs.setStringList(key, entries.take(maxEntries).toList());
}

final searchHistoryStorageProvider = Provider<SearchHistoryStorage>(
  (ref) => SearchHistoryStorage(ref.watch(sharedPreferencesProvider)),
);
