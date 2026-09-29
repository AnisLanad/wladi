import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';
import '../domain/cart_entities.dart';

/// Panier du mode invité (le plus récemment ajouté en premier).
class CartLocalStorage {
  CartLocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const key = 'cart.guest_items';

  /// Même plafond que `POST /api/cart/merge` côté serveur.
  static const maxEntries = 100;

  /// Copie modifiable ; une valeur corrompue donne un panier vide.
  List<GuestCartEntry> read() {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return [for (final item in decoded) ?GuestCartEntry.tryParse(item)];
    } on FormatException {
      return [];
    }
  }

  Future<void> write(List<GuestCartEntry> entries) => _prefs.setString(
    key,
    jsonEncode(entries.take(maxEntries).map((e) => e.toJson()).toList()),
  );

  Future<void> clear() => _prefs.remove(key);
}

final cartLocalStorageProvider = Provider<CartLocalStorage>(
  (ref) => CartLocalStorage(ref.watch(sharedPreferencesProvider)),
);
