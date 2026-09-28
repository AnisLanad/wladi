import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Bloc gris statique des états de chargement (pas d'animation infinie :
/// n'empêche pas `pumpAndSettle` dans les tests).
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.radius = AppTheme.radiusSm,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double? height;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.bgSecondary,
      shape: shape,
      borderRadius: shape == BoxShape.circle
          ? null
          : BorderRadius.circular(radius),
    ),
  );
}

/// Squelette d'une `ProductCard`.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Chargement',
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: SkeletonBox(width: double.infinity)),
        SizedBox(height: 8),
        SkeletonBox(width: 60, height: 10),
        SizedBox(height: 6),
        SkeletonBox(width: 120, height: 14),
        SizedBox(height: 6),
        SkeletonBox(width: 90, height: 10),
        SizedBox(height: 6),
        SkeletonBox(width: 80, height: 16),
      ],
    ),
  );
}
