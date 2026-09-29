import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/app_snackbar.dart';
import 'providers/cart_provider.dart';
import 'widgets/added_to_cart_sheet.dart';

/// Ajoute au panier puis ouvre la confirmation « Ajouté au panier » ; les
/// refus du serveur (stock, maximum par article...) sont affichés tels quels.
/// Utilisée par le « + » des cartes produit et par le détail produit.
Future<bool> addToCart(
  BuildContext context,
  WidgetRef ref, {
  required String productId,
  int? variantId,
  int quantity = 1,
}) async {
  try {
    final line = await ref
        .read(cartProvider.notifier)
        .add(productId: productId, variantId: variantId, quantity: quantity);
    if (context.mounted && line != null) {
      await AddedToCartSheet.show(
        context,
        line: line,
        onViewCart: () => context.goNamed(AppRoutes.cart),
      );
    }
    return true;
  } on Failure catch (failure) {
    if (context.mounted) showAppSnackBar(context, failure.message);
    return false;
  }
}
