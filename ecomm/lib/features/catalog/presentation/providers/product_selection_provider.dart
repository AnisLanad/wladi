import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Taille / couleur / quantité choisies sur le détail produit.
class ProductSelection {
  const ProductSelection({this.size, this.color, this.quantity = 1});

  final String? size;
  final String? color;
  final int quantity;

  @override
  bool operator ==(Object other) =>
      other is ProductSelection &&
      other.size == size &&
      other.color == color &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(size, color, quantity);
}

/// Sélection d'un produit (clé : slug).
class ProductSelectionNotifier
    extends AutoDisposeFamilyNotifier<ProductSelection, String> {
  @override
  ProductSelection build(String slug) => const ProductSelection();

  /// Re-taper l'option choisie la désélectionne.
  void selectSize(String size) => state = ProductSelection(
    size: state.size == size ? null : size,
    color: state.color,
    quantity: 1,
  );

  void selectColor(String color) => state = ProductSelection(
    size: state.size,
    color: state.color == color ? null : color,
    quantity: 1,
  );

  /// [max] : stock disponible (null = pas de plafond, précommande).
  void increment({int? max}) {
    if (max != null && state.quantity >= max) return;
    state = ProductSelection(
      size: state.size,
      color: state.color,
      quantity: state.quantity + 1,
    );
  }

  void decrement() {
    if (state.quantity <= 1) return;
    state = ProductSelection(
      size: state.size,
      color: state.color,
      quantity: state.quantity - 1,
    );
  }
}

final productSelectionProvider = NotifierProvider.autoDispose
    .family<ProductSelectionNotifier, ProductSelection, String>(
      ProductSelectionNotifier.new,
    );
