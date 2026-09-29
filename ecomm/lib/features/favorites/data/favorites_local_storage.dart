import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';

/// Favoris du mode invité (le plus récent en premier).
class FavoritesLocalStorage {
  FavoritesLocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const key = 'favorites.guest_ids';
  static const maxEntries = 200;

  /// Copie modifiable (la valeur par défaut ne doit pas être une liste `const`).
  List<String> read() => [...?_prefs.getStringList(key)];

  Future<void> add(String productId) {
    final ids = read()..remove(productId);
    return _write([productId, ...ids]);
  }

  Future<void> remove(String productId) => _write(read()..remove(productId));

  Future<void> clear() => _prefs.remove(key);

  Future<void> _write(List<String> ids) =>
      _prefs.setStringList(key, ids.take(maxEntries).toList());
}

final favoritesLocalStorageProvider = Provider<FavoritesLocalStorage>(
  (ref) => FavoritesLocalStorage(ref.watch(sharedPreferencesProvider)),
);
