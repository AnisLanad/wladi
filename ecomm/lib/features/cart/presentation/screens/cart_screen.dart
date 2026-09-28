import 'package:flutter/material.dart';

import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/guest_login_banner.dart';

/// Onglet « Panier » — contenu livré par le module cart.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.isGuest = false, this.onLogin});

  /// Invité : affiche l'incitation à se connecter (fournie par le routeur).
  final bool isGuest;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Panier')),
    body: Column(
      children: [
        if (isGuest && onLogin != null)
          GuestLoginBanner(
            message: 'Connectez-vous pour synchroniser votre panier',
            onLogin: onLogin!,
          ),
        const Expanded(
          child: EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Panier',
            message: 'Cet écran arrive bientôt.',
          ),
        ),
      ],
    ),
  );
}
