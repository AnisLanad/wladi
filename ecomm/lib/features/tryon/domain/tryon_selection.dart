import 'tryon_entities.dart';

/// Règles de composition d'une tenue (sélection = produit → type de pièce).
///
/// Un article par type ; une tenue complète remplace le haut et le bas (et
/// inversement). Choisir une pièce retire donc celles qu'elle remplace : la
/// tenue envoyée à l'API est toujours valide.
abstract final class TryOnSelection {
  /// Nombre maximal d'articles par rendu (`max_items` de l'API).
  static const maxItems = 4;

  /// Ajoute [candidate] (en retirant les pièces incompatibles) ou le retire
  /// s'il est déjà choisi.
  static Map<String, TryOnSlot> toggle(
    Map<String, TryOnSlot> current,
    TryOnCandidate candidate, {
    int maxItems = TryOnSelection.maxItems,
  }) {
    if (current.containsKey(candidate.productId)) {
      return Map.of(current)..remove(candidate.productId);
    }
    final next = <String, TryOnSlot>{
      for (final entry in current.entries)
        if (!entry.value.conflictsWith(candidate.slot)) entry.key: entry.value,
    };
    if (next.length >= maxItems) return current;
    return next..[candidate.productId] = candidate.slot;
  }

  /// Sélection de départ : les articles cochés dans le panier, le premier
  /// l'emportant en cas d'incompatibilité.
  static Map<String, TryOnSlot> initial(
    Iterable<TryOnCandidate> preferred, {
    int maxItems = TryOnSelection.maxItems,
  }) {
    final selection = <String, TryOnSlot>{};
    for (final candidate in preferred) {
      if (selection.length >= maxItems) break;
      final compatible = selection.values.every(
        (slot) => !slot.conflictsWith(candidate.slot),
      );
      if (compatible) selection[candidate.productId] = candidate.slot;
    }
    return selection;
  }

  /// Clé d'une combinaison (mannequin + articles), indépendante de l'ordre.
  static String key(String mannequin, Iterable<String> productIds) {
    final ids = productIds.toList()..sort();
    return '$mannequin|${ids.join(',')}';
  }
}
