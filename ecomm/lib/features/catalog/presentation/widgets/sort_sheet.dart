import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/product_query.dart';

/// Ouvre la feuille « Trier par » ; renvoie le tri choisi (null si fermée).
Future<ProductSort?> showSortSheet(
  BuildContext context, {
  required ProductSort selected,
  bool includeRelevance = false,
}) => showModalBottomSheet<ProductSort>(
  context: context,
  showDragHandle: true,
  builder: (context) =>
      SortSheet(selected: selected, includeRelevance: includeRelevance),
);

class SortSheet extends StatelessWidget {
  const SortSheet({
    super.key,
    required this.selected,
    this.includeRelevance = false,
  });

  final ProductSort selected;

  /// « Pertinence » n'a de sens qu'avec une recherche texte.
  final bool includeRelevance;

  @override
  Widget build(BuildContext context) {
    final options = ProductSort.values.where(
      (s) => includeRelevance || s != ProductSort.relevance,
    );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('Trier par', style: AppTypography.header3),
          ),
          for (final sort in options)
            ListTile(
              title: Text(
                sort.label,
                style: AppTypography.body1.copyWith(
                  color: sort == selected
                      ? AppColors.textMain
                      : AppColors.textPrimary,
                ),
              ),
              trailing: sort == selected
                  ? const Icon(Icons.check, color: AppColors.iconMain)
                  : null,
              selected: sort == selected,
              onTap: () => Navigator.of(context).pop(sort),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
