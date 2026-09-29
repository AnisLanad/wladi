import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/empty_state.dart';

/// Bottom-sheet de sélection avec recherche (wilaya, commune, stop-desk).
///
/// Retourne l'élément choisi, ou `null` si la feuille est fermée.
Future<T?> showSearchSelectSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) labelOf,
  String Function(T)? subtitleOf,
  T? selected,
  String searchHint = 'Rechercher',
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _SearchSelectSheet<T>(
    title: title,
    items: items,
    labelOf: labelOf,
    subtitleOf: subtitleOf,
    selected: selected,
    searchHint: searchHint,
  ),
);

/// Recherche insensible à la casse et aux accents courants.
String normalizeSearch(String value) => value
    .toLowerCase()
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[àâä]'), 'a')
    .replaceAll(RegExp('[îï]'), 'i')
    .replaceAll(RegExp('[ôö]'), 'o')
    .replaceAll(RegExp('[ûüù]'), 'u')
    .replaceAll("'", '')
    .trim();

class _SearchSelectSheet<T> extends StatefulWidget {
  const _SearchSelectSheet({
    required this.title,
    required this.items,
    required this.labelOf,
    required this.searchHint,
    this.subtitleOf,
    this.selected,
  });

  final String title;
  final List<T> items;
  final String Function(T) labelOf;
  final String Function(T)? subtitleOf;
  final T? selected;
  final String searchHint;

  @override
  State<_SearchSelectSheet<T>> createState() => _SearchSelectSheetState<T>();
}

class _SearchSelectSheetState<T> extends State<_SearchSelectSheet<T>> {
  // Filtre de recherche : état purement visuel.
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = normalizeSearch(_query);
    final items = query.isEmpty
        ? widget.items
        : widget.items
              .where((i) => normalizeSearch(widget.labelOf(i)).contains(query))
              .toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              widget.title,
              style: AppTypography.header3.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (widget.items.length > 8)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: AppTextField(
                hint: widget.searchHint,
                prefixIcon: Icons.search,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off,
                    title: 'Aucun résultat',
                  )
                : ListView.separated(
                    controller: controller,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final selected = item == widget.selected;
                      return ListTile(
                        title: Text(
                          widget.labelOf(item),
                          style: AppTypography.body1.copyWith(
                            color: selected
                                ? AppColors.textMain
                                : AppColors.textPrimary,
                          ),
                        ),
                        subtitle: widget.subtitleOf == null
                            ? null
                            : Text(
                                widget.subtitleOf!(item),
                                style: AppTypography.body2.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                        trailing: selected
                            ? const Icon(Icons.check, color: AppColors.iconMain)
                            : null,
                        onTap: () => Navigator.of(context).pop(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
