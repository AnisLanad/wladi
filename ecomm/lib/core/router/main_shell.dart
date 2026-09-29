import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

/// Squelette avec la bottom nav des maquettes :
/// Home · Category · Search · Cart · Profile.
class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
    this.cartCount = 0,
  });

  final StatefulNavigationShell navigationShell;

  /// Nombre de lignes du panier (badge de l'onglet Panier, masqué à 0).
  final int cartCount;

  static const cartIndex = 3;

  static const destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Accueil',
    ),
    NavigationDestination(icon: Icon(Icons.menu), label: 'Catégories'),
    NavigationDestination(icon: Icon(Icons.search), label: 'Recherche'),
    NavigationDestination(
      icon: Icon(Icons.shopping_cart_outlined),
      selectedIcon: Icon(Icons.shopping_cart),
      label: 'Panier',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profil',
    ),
  ];

  NavigationDestination _cartDestination() {
    final base = destinations[cartIndex];
    if (cartCount <= 0) return base;
    Widget badged(Widget icon) => Badge(
      label: Text(cartCount > 99 ? '99+' : '$cartCount'),
      backgroundColor: AppColors.bgMain,
      textColor: AppColors.textInverse,
      child: icon,
    );
    return NavigationDestination(
      icon: badged(base.icon),
      selectedIcon: badged(base.selectedIcon ?? base.icon),
      label: base.label,
      tooltip: 'Panier, $cartCount article${cartCount > 1 ? 's' : ''}',
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Re-taper l'onglet actif revient à sa racine.
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          for (var i = 0; i < destinations.length; i++)
            i == cartIndex ? _cartDestination() : destinations[i],
        ],
      ),
    ),
  );
}
