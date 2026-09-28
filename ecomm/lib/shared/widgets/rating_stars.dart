import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Rangée de 5 étoiles (demi-étoiles comprises). Si [onChanged] est fourni,
/// les étoiles sont cliquables (filtre « note minimale »).
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 14,
    this.onChanged,
  });

  final double rating;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Note ${rating.toStringAsFixed(1)} sur 5',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (var i = 1; i <= 5; i++) _star(i)],
    ),
  );

  Widget _star(int index) {
    final icon = rating >= index
        ? Icons.star_rounded
        : rating >= index - 0.5
        ? Icons.star_half_rounded
        : Icons.star_outline_rounded;
    final color = rating >= index - 0.5
        ? AppColors.iconWarning
        : AppColors.iconTertiary;
    final star = Icon(icon, size: size, color: color);
    if (onChanged == null) return star;
    return InkResponse(
      onTap: () => onChanged!(index),
      radius: size,
      child: Padding(padding: const EdgeInsets.all(4), child: star),
    );
  }
}
