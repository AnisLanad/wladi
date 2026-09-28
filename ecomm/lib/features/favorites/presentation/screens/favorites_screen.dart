import 'package:flutter/material.dart';

import '../../../../shared/widgets/empty_state.dart';

/// Écran « Favoris » — contenu livré par le Module 4.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Favoris')),
    body: const EmptyState(
      icon: Icons.favorite_border,
      title: 'Favoris',
      message: 'Cet écran arrive bientôt.',
    ),
  );
}
