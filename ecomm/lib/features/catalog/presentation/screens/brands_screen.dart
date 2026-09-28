import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../domain/product_query.dart';
import '../catalog_navigation.dart';
import '../providers/catalog_providers.dart';
import '../widgets/home_widgets.dart';

/// Liste des marques (entrée « Marques » de la sidebar Catégories).
class BrandsScreen extends ConsumerWidget {
  const BrandsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brands = ref.watch(brandsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Marques')),
      body: brands.when(
        loading: () => const Loader(),
        error: (error, _) => ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(brandsProvider),
        ),
        data: (brands) => brands.isEmpty
            ? const EmptyState(
                icon: Icons.storefront_outlined,
                title: 'Aucune marque',
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                itemCount: brands.length,
                itemBuilder: (context, index) {
                  final brand = brands[index];
                  return CategoryTile(
                    label: brand.name,
                    imageUrl: brand.logoUrl,
                    placeholderIcon: Icons.storefront_outlined,
                    onTap: () => context.openResults(
                      ProductQuery(brands: [brand.slug]),
                      title: brand.name,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
