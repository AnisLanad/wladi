import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../shared/widgets/app_snackbar.dart';
import 'providers/favorites_provider.dart';

/// Bascule le favori d'un produit (mise à jour optimiste côté notifier) et
/// signale l'échec à l'utilisateur. Utilisée par toutes les cartes produit.
Future<void> toggleFavorite(
  BuildContext context,
  WidgetRef ref,
  String productId,
) async {
  try {
    await ref.read(favoritesProvider.notifier).toggle(productId);
  } on Failure catch (failure) {
    if (context.mounted) showAppSnackBar(context, failure.message);
  }
}
